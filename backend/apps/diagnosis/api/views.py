"""Diagnosis endpoints (design section 7). Each view checks the role, calls one service or the
query service with the actor, and serializes the ``DiagnosisDTO`` it returns. A diagnosis
outside the actor's scope is 404 (design section 8)."""

from drf_spectacular.utils import extend_schema
from rest_framework import status
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsStudent, IsSupervisor, RoleCode
from apps.core.api.serializers import ErrorSerializer
from apps.diagnosis import container
from apps.diagnosis.application.services import (
    AddDiagnosisXraysCommand,
    CreateDiagnosisCommand,
    ReviewCommand,
    SubmitDiagnosisCommand,
    UpdateDraftCommand,
)

from .serializers import (
    AddXraysSerializer,
    CreateSerializer,
    DiagnosisSerializer,
    DiagnosisSupervisorSerializer,
    DiagnosisToReferSerializer,
    DraftUpdateSerializer,
    ReturnSerializer,
    SubmitSerializer,
)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer, 404: ErrorSerializer}
REFUSED = {400: ErrorSerializer, 409: ErrorSerializer}
TAGS = ["diagnoses"]


def _diagnosis(dto, status_code=status.HTTP_200_OK) -> Response:
    return Response(DiagnosisSerializer(dto).data, status=status_code)


class DiagnosisListView(APIView):
    permission_classes = [IsStudent]

    @extend_schema(
        tags=TAGS,
        summary="Start the diagnosis of a patient assigned to me",
        description="ST-05, BR-02: one diagnosis in progress per patient "
        "(diagnosis_in_progress). The medical history of the last approved diagnosis is copied "
        "forward to be checked. revise=true starts a new version of the approved diagnosis "
        "with every section copied (SYS-05). The clinic is the one of the patient's diagnosis "
        "queue entry.",
        request=CreateSerializer,
        responses={201: DiagnosisSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request):
        body = CreateSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        diagnosis = container.create_diagnosis().execute(
            request_actor(request),
            CreateDiagnosisCommand(
                patient_id=body.validated_data["patient_id"],
                revise=body.validated_data["revise"],
            ),
        )
        return _diagnosis(diagnosis, status.HTTP_201_CREATED)


class DiagnosisDetailView(APIView):
    permission_classes = [HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR)]

    def get_permissions(self):
        if self.request.method == "PATCH":  # only the student edits a draft
            return [IsStudent()]
        return super().get_permissions()

    @extend_schema(
        tags=TAGS,
        summary="A diagnosis with all F1 sections",
        description="The student who wrote it; a supervisor of its clinic (to review it); a "
        "student treating the patient reads the approved ones.",
        responses={200: DiagnosisSerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        return _diagnosis(container.diagnosis_queries().get(request_actor(request), pk))

    @extend_schema(
        tags=TAGS,
        summary="Save a draft (all F1 sections in one nested body)",
        description="Student, own draft or returned diagnosis only. A section sent replaces "
        "the saved one; one left out stays. An approved diagnosis is locked "
        "(diagnosis_locked): start a new version with POST /diagnoses/ and revise=true. "
        "X-ray images are linked by the ids POST /media/ gave (the student's own uploads of "
        "this patient; media_wrong_patient, media_already_attached).",
        request=DraftUpdateSerializer,
        responses={200: DiagnosisSerializer, **REFUSED, **ERRORS},
    )
    def patch(self, request, pk: int):
        body = DraftUpdateSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        diagnosis = container.update_draft().execute(
            request_actor(request), UpdateDraftCommand(pk, body.changes())
        )
        return _diagnosis(diagnosis)


class PatientDiagnosesView(APIView):
    permission_classes = [IsStudent]

    @extend_schema(
        tags=TAGS,
        operation_id="patients_diagnoses_list",
        summary="The diagnoses in my record of a patient",
        description="ST-04: a patient assigned to me now (BR-03), else 404. Newest version "
        "first, each with its plan items and their status: the ones I wrote, in any status, "
        "and the approved ones. Another student's diagnosis in progress is left out.",
        responses={200: DiagnosisSerializer(many=True), **ERRORS},
    )
    def get(self, request, pk: int):
        found = container.diagnosis_queries().of_patient(request_actor(request), pk)
        return Response(DiagnosisSerializer(found, many=True).data)


class DiagnosisSupervisorsView(APIView):
    permission_classes = [IsStudent]

    @extend_schema(
        tags=TAGS,
        summary="The supervisors I can send the diagnosis to",
        description="ST-06: exactly the supervisors POST /diagnoses/{id}/submit/ accepts, by "
        "Arabic name: those of the diagnosis' clinic, never the student. Only the student who "
        "wrote the diagnosis; another student's is 404. Empty when the clinic has none.",
        responses={200: DiagnosisSupervisorSerializer(many=True), **ERRORS},
    )
    def get(self, request, pk: int):
        found = container.reviewer_queries().supervisors_for(request_actor(request), pk)
        return Response(DiagnosisSupervisorSerializer(found, many=True).data)


class DiagnosesToReferView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=TAGS,
        operation_id="diagnoses_to_refer_list",
        summary="The approved diagnoses I still have to refer",
        description="SV-05: the approved diagnoses of my clinics with plan items that are not "
        "referred yet and that a treatment clinic can receive, oldest approval first. A "
        "rejected referral brings its diagnosis back.",
        responses={200: DiagnosisToReferSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        found = container.to_refer_queries().to_refer(request_actor(request))
        return Response(DiagnosisToReferSerializer(found, many=True).data)


class DiagnosisSubmitView(APIView):
    permission_classes = [IsStudent]

    @extend_schema(
        tags=TAGS,
        summary="Send the diagnosis to a supervisor",
        description="ST-06: a draft or a returned diagnosis; the patient still assigned to me "
        "(patient_not_assigned); every required section filled (sections_missing, with the "
        "sections in details); a supervisor of the clinic (supervisor_not_in_scope).",
        request=SubmitSerializer,
        responses={200: DiagnosisSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = SubmitSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        diagnosis = container.submit_diagnosis().execute(
            request_actor(request),
            SubmitDiagnosisCommand(pk, body.validated_data["supervisor_id"]),
        )
        return _diagnosis(diagnosis)


class DiagnosisApproveView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=TAGS,
        summary="Approve a submitted diagnosis",
        description="SV-04, US-13: a supervisor of its clinic, never on their own work "
        "(own_work, BR-07). The diagnosis is locked; its plan items can be referred.",
        request=None,
        responses={200: DiagnosisSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        diagnosis = container.approve_diagnosis().execute(request_actor(request), ReviewCommand(pk))
        return _diagnosis(diagnosis)


class DiagnosisReturnView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=TAGS,
        summary="Return a submitted diagnosis with a comment",
        description="SV-04, US-13: the comment is required (comment_required); the student "
        "can edit the diagnosis again and submit it.",
        request=ReturnSerializer,
        responses={200: DiagnosisSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = ReturnSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        diagnosis = container.return_diagnosis().execute(
            request_actor(request), ReviewCommand(pk, body.validated_data["comment"])
        )
        return _diagnosis(diagnosis)


class DiagnosisXraysView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=TAGS,
        operation_id="diagnoses_xrays_create",
        summary="Add X-rays to a diagnosis I review",
        description="SV-16: a supervisor of its clinic, never on their own work (own_work), while "
        "it is submitted (diagnosis_status). The student's X-rays stay; adding one again changes "
        "nothing. Only X-rays the supervisor took or uploaded (xray_only).",
        request=AddXraysSerializer,
        responses={200: DiagnosisSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = AddXraysSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        diagnosis = container.add_diagnosis_xrays().execute(
            request_actor(request),
            AddDiagnosisXraysCommand(pk, tuple(body.validated_data["media_ids"])),
        )
        return _diagnosis(diagnosis)
