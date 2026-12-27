"""Work card, case, step and approvals endpoints (design section 7). Each view checks the role,
calls one service or the query service with the actor, and serializes the DTO it returns. A
record outside the actor's scope is 404 (design section 8). Lab cases (``POST /cases/``) are
deferred and not planned here."""

from dataclasses import replace

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsStudent, IsSupervisor, RoleCode
from apps.core.api.serializers import ErrorSerializer
from apps.workcards import container
from apps.workcards.application.services import (
    AddStepXraysCommand,
    ApproveStepCommand,
    CompleteCaseCommand,
    ReturnStepCommand,
    SubmitStepCommand,
)

from .serializers import (
    ApprovalItemSerializer,
    CaseDetailSerializer,
    CaseToCompleteSerializer,
    StepApproveSerializer,
    StepReturnSerializer,
    StepSerializer,
    StepSubmitSerializer,
    StepXraysSerializer,
    WorkCardDetailSerializer,
    WorkCardListItemSerializer,
)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer, 404: ErrorSerializer}
REFUSED = {400: ErrorSerializer, 409: ErrorSerializer}
StudentOrSupervisor = HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR)


def _int_param(request, name: str) -> int | None:
    value = request.query_params.get(name)
    return int(value) if value and value.isdigit() else None


def _step(step) -> dict:
    """The step a service answers, with its supervisor's names (P1.18)."""
    [named] = container.queries().with_supervisor_names([step])
    return StepSerializer(named).data


def _case_detail(detail) -> dict:
    return CaseDetailSerializer(
        {"case": detail.case, "steps": detail.steps, "ready_to_complete": detail.ready_to_complete}
    ).data


def _progress(progress) -> dict:
    return {
        "items": progress.items,
        "completed": progress.completed,
        "required": progress.required,
    }


class WorkCardListView(APIView):
    permission_classes = [StudentOrSupervisor]

    @extend_schema(
        tags=["workcards"],
        operation_id="workcards_list",
        summary="Work cards with progress (mine, or in my scope)",
        description="ST-07, US-08: the cards of the current term. A student gets their own; a "
        "supervisor the cards of the courses in their scope or run in their clinics, "
        "filtered by ?student= and ?course=. Progress counts completed cases only (BR-09).",
        parameters=[
            OpenApiParameter("student", OpenApiTypes.INT),
            OpenApiParameter("course", OpenApiTypes.INT),
        ],
        responses={200: WorkCardListItemSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        found = container.queries().cards(
            request_actor(request),
            student_id=_int_param(request, "student"),
            course_id=_int_param(request, "course"),
        )
        return Response(
            [
                WorkCardListItemSerializer(
                    {"card": item.card, "progress": _progress(item.progress)}
                ).data
                for item in found
            ]
        )


class WorkCardDetailView(APIView):
    permission_classes = [StudentOrSupervisor]

    @extend_schema(
        tags=["workcards"],
        summary="A work card with its cases and progress per case type",
        description="ST-07, US-08: progress per case type (done / required) and every case "
        "with its steps and grades.",
        responses={200: WorkCardDetailSerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        detail = container.queries().card(request_actor(request), pk)
        return Response(
            WorkCardDetailSerializer(
                {
                    "card": detail.card,
                    "progress": _progress(detail.progress),
                    "cases": [
                        {"case": c.case, "steps": c.steps, "ready_to_complete": c.ready_to_complete}
                        for c in detail.cases
                    ],
                }
            ).data
        )


class CaseDetailView(APIView):
    permission_classes = [StudentOrSupervisor]

    @extend_schema(
        tags=["cases"],
        summary="A case with its steps",
        description="ST-08: patient, tooth, case type and the steps with status, grade, "
        "supervisor and the ids of their photos and X-rays (GET /media/{id}/).",
        responses={200: CaseDetailSerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        return Response(_case_detail(container.queries().case(request_actor(request), pk)))


class CasesToCompleteView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["cases"],
        operation_id="cases_to_complete_list",
        summary="The cases waiting for my confirmation",
        description="SV-08, US-16: the open cases of my clinics and courses whose steps are all "
        "approved, the one waiting longest first; never my own work. POST "
        "/cases/{id}/complete/ takes a case off the list.",
        responses={200: CaseToCompleteSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        cases = container.queries().cases_to_complete(request_actor(request))
        return Response(CaseToCompleteSerializer(cases, many=True).data)


class CaseCompleteView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["cases"],
        summary="Confirm the case is complete (closes the referral)",
        description="SV-08, US-16, BR-08: every step approved (steps_not_approved); the case "
        "is completed and counts on the work card, its referral is completed, its plan items "
        "done, and the referring clinic is told. A supervisor of the case's clinic or course, "
        "never on their own work (own_work).",
        request=None,
        responses={200: CaseDetailSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        detail = container.complete_case().execute(request_actor(request), CompleteCaseCommand(pk))
        steps = container.queries().with_supervisor_names(detail.steps)
        return Response(_case_detail(replace(detail, steps=steps)))


class StepSubmitView(APIView):
    permission_classes = [IsStudent]

    @extend_schema(
        tags=["steps"],
        summary="Mark a step done with a note and photo ids",
        description="ST-09, US-06: a pending or returned step of my case. The earlier steps "
        "are approved first unless the course allows any order (step_out_of_order, BR-06); a "
        "step whose template asks for a photo or an X-ray is sent with one "
        "(step_media_required). The supervisors in scope are told.",
        request=StepSubmitSerializer,
        responses={200: StepSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = StepSubmitSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        step = container.submit_step().execute(
            request_actor(request),
            SubmitStepCommand(
                pk, body.validated_data["note"], tuple(body.validated_data["media_ids"])
            ),
        )
        return Response(_step(step))


class StepApproveView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["steps"],
        summary="Grade and approve a submitted step",
        description="SV-07, US-07, BR-07: a supervisor of the case's clinic or course, never "
        "on their own work (own_work). The grade fits the step's grading scheme "
        "(invalid_grade): grade_value for a numeric scheme, grade_code for codes or "
        "pass / fail. The step is locked (step_locked).",
        request=StepApproveSerializer,
        responses={200: StepSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = StepApproveSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        data = body.validated_data
        step = container.approve_step().execute(
            request_actor(request),
            ApproveStepCommand(pk, data["grade_value"], data["grade_code"], data["comment"]),
        )
        return Response(_step(step))


class StepReturnView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["steps"],
        summary="Return a submitted step with a comment",
        description="SV-07, US-07: the comment is required (comment_required); the student "
        "fixes the step and submits it again.",
        request=StepReturnSerializer,
        responses={200: StepSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = StepReturnSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        step = container.return_step().execute(
            request_actor(request), ReturnStepCommand(pk, body.validated_data["comment"])
        )
        return Response(_step(step))


class StepXraysView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["steps"],
        operation_id="steps_xrays_create",
        summary="Add X-rays to a step I review",
        description="SV-16: a supervisor of the case's clinic or course, never on their own work "
        "(own_work), while the step is submitted (step_status, step_locked). The student's files "
        "stay; adding one again changes nothing. Only X-rays the supervisor took or uploaded "
        "(xray_only).",
        request=StepXraysSerializer,
        responses={200: StepSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = StepXraysSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        step = container.add_step_xrays().execute(
            request_actor(request), AddStepXraysCommand(pk, tuple(body.validated_data["media_ids"]))
        )
        return Response(_step(step))


class ApprovalsView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["approvals"],
        summary="One queue of the diagnoses and steps waiting for me",
        description="SV-04, SV-07: submitted diagnoses of my clinics and submitted steps of "
        "my clinics and courses, oldest first; never my own work.",
        parameters=[
            OpenApiParameter("clinic", OpenApiTypes.INT),
            OpenApiParameter("type", OpenApiTypes.STR, enum=["diagnosis", "step"]),
        ],
        responses={200: ApprovalItemSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        kind = request.query_params.get("type")
        items = container.queries().approvals(
            request_actor(request),
            clinic_id=_int_param(request, "clinic"),
            type=kind if kind in ("diagnosis", "step") else None,
        )
        return Response(ApprovalItemSerializer(items, many=True).data)
