"""Patients endpoints (design section 7). Each view checks the role, calls one query service or
service with the actor, and serializes the DTO it returns. Rows outside the actor's scope are
404 (design section 8)."""

from dataclasses import asdict

from drf_spectacular.utils import extend_schema
from rest_framework.response import Response
from rest_framework.utils.urls import remove_query_param, replace_query_param
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsSupervisor, RoleCode
from apps.core.api.serializers import ErrorSerializer
from apps.patients import container
from apps.patients.application.services import (
    AssignFromQueueCommand,
    CancelQueueEntryCommand,
    TransferPatientCommand,
)

from .serializers import (
    AssignSerializer,
    CancelQueueEntrySerializer,
    PatientListQuerySerializer,
    PatientPageSerializer,
    PatientRecordSerializer,
    QueueEntrySerializer,
    QueueQuerySerializer,
    TransferRequestSerializer,
    TransferSerializer,
)

StudentOrSupervisor = HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer}
NOT_BUILT = {501: ErrorSerializer}  # a module this endpoint calls is not built yet


def _page_links(request, page: int, page_size: int, total: int) -> tuple[str | None, str | None]:
    url = request.build_absolute_uri()
    following = replace_query_param(url, "page", page + 1) if page * page_size < total else None
    if page <= 1:
        previous = None
    elif page == 2:
        previous = remove_query_param(url, "page")
    else:
        previous = replace_query_param(url, "page", page - 1)
    return following, previous


class PatientListView(APIView):
    permission_classes = [StudentOrSupervisor]

    @extend_schema(
        tags=["patients"],
        operation_id="patients_list",
        summary="My patients (student) or the patients in my scope (supervisor)",
        description="A student sees the patients assigned to them (ST-03, BR-03); a supervisor "
        "the patients of their diagnosis clinics' queues and of their students. search matches "
        "the file number, national ID, name or phone, or part of one (DB-10). Newest first. "
        "Each row carries its medical alerts, for the app to show first (US-12).",
        parameters=[PatientListQuerySerializer],
        responses={200: PatientPageSerializer, 400: ErrorSerializer, **ERRORS},
    )
    def get(self, request):
        query = PatientListQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        page, page_size = query.validated_data["page"], query.validated_data["page_size"]
        result = container.patient_queries().search(
            request_actor(request),
            query.validated_data.get("search", ""),
            page=page,
            page_size=page_size,
        )
        following, previous = _page_links(request, page, page_size, result.total)
        return Response(
            PatientPageSerializer(
                {
                    "count": result.total,
                    "next": following,
                    "previous": previous,
                    "results": result.items,
                },
                context={"alerts": result.alerts},
            ).data
        )


class PatientDetailView(APIView):
    permission_classes = [StudentOrSupervisor]

    @extend_schema(
        tags=["patients"],
        summary="A patient's full record with alerts",
        description="The details, the medical alerts (from the approved diagnoses, US-12) and "
        "the active assignments. 404 outside the caller's scope.",
        responses={200: PatientRecordSerializer, 404: ErrorSerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        record = container.patient_queries().record(request_actor(request), pk)
        return Response(PatientRecordSerializer(record).data)


class PatientTransferView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["patients"],
        summary="Move a patient and their open cases to another student",
        description="SV-09: ends the old student's assignments, moves the open cases "
        "(approved steps stay credited to the old student, BR-09) and records the reason. "
        "from_student_id is needed only when several students have the patient.",
        request=TransferRequestSerializer,
        responses={
            200: TransferSerializer,
            400: ErrorSerializer,
            404: ErrorSerializer,
            409: ErrorSerializer,
            **ERRORS,
            **NOT_BUILT,
        },
    )
    def post(self, request, pk: int):
        body = TransferRequestSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        transfer = container.transfer_patient().execute(
            request_actor(request),
            TransferPatientCommand(
                patient_id=pk,
                to_student_id=body.validated_data["to_student_id"],
                reason=body.validated_data["reason"],
                from_student_id=body.validated_data.get("from_student_id"),
            ),
        )
        return Response(TransferSerializer(asdict(transfer)).data)


class DiagnosisQueueView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["diagnosis-queue"],
        summary="Patients waiting in my diagnosis clinics",
        description="US-10: the waiting entries of the supervisor's diagnosis clinics, oldest "
        "first; clinic narrows it to one clinic.",
        parameters=[QueueQuerySerializer],
        responses={200: QueueEntrySerializer(many=True), 400: ErrorSerializer, **ERRORS},
    )
    def get(self, request):
        query = QueueQuerySerializer(data=request.query_params)
        query.is_valid(raise_exception=True)
        entries = container.queue_queries().waiting(
            request_actor(request), clinic_id=query.validated_data.get("clinic")
        )
        return Response(QueueEntrySerializer(entries, many=True).data)


class DiagnosisQueueAssignView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["diagnosis-queue"],
        summary="Assign a waiting patient to a student for diagnosis",
        description="SV-03: the student must be enrolled this term in a course run in that "
        "clinic. The patient then appears in the student's patients.",
        request=AssignSerializer,
        responses={
            200: QueueEntrySerializer,
            400: ErrorSerializer,
            404: ErrorSerializer,
            409: ErrorSerializer,
            **ERRORS,
        },
    )
    def post(self, request, pk: int):
        body = AssignSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        entry = container.assign_from_queue().execute(
            request_actor(request),
            AssignFromQueueCommand(entry_id=pk, student_id=body.validated_data["student_id"]),
        )
        return Response(QueueEntrySerializer(entry).data)


class DiagnosisQueueCancelView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["diagnosis-queue"],
        summary="Take a waiting patient who left out of the queue",
        description="DB-20: for a patient who left before being given to a student, with the "
        "reason. Reception can then send the patient again. Reception cancels from the dashboard.",
        request=CancelQueueEntrySerializer,
        responses={
            200: QueueEntrySerializer,
            400: ErrorSerializer,
            404: ErrorSerializer,
            409: ErrorSerializer,
            **ERRORS,
        },
    )
    def post(self, request, pk: int):
        body = CancelQueueEntrySerializer(data=request.data)
        body.is_valid(raise_exception=True)
        entry = container.cancel_queue_entry().execute(
            request_actor(request),
            CancelQueueEntryCommand(entry_id=pk, reason=body.validated_data["reason"]),
        )
        return Response(QueueEntrySerializer(entry).data)
