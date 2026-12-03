"""Scheduling endpoints (design section 7).

P1.5b: the supervisor's chair table, seating students and freeing chairs (SV-15, BR-15).
Each view checks the role, calls one service or query with the actor and serializes the DTO
it returns; a clinic or chair outside the supervisor's scope is 404. The distribution and
attendance stay placeholders until P1.8 (501).
"""

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsSupervisor, RoleCode
from apps.core.api.placeholders import Planned, planned_view
from apps.core.api.serializers import ErrorSerializer
from apps.scheduling import container
from apps.scheduling.application.services import SeatStudentCommand

from .serializers import (
    ClinicNowSerializer,
    OccupancySerializer,
    SeatableStudentSerializer,
    SeatSerializer,
)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer, 404: ErrorSerializer}
REFUSED = {400: ErrorSerializer, 409: ErrorSerializer}

ScheduleView = planned_view(
    "scheduling",
    prompt="P1.8",
    get=Planned(
        HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR),
        "My chairs and sessions for the coming days",
        parameters=[OpenApiParameter("date", OpenApiTypes.DATE)],
    ),
)

ClinicTodayView = planned_view(
    "scheduling",
    prompt="P1.8",
    get=Planned(IsSupervisor, "The clinic's chair by session grid with students and attendance"),
)

AttendanceView = planned_view(
    "scheduling", prompt="P1.8", post=Planned(IsSupervisor, "Mark attendance in bulk")
)


class ChairsNowView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="clinic_chairs_now",
        summary="The clinic's chairs now, with their state",
        description="SV-15, US-26: every active chair of a clinic in my scope with its state "
        "(out_of_service > busy > reserved > available), the students seated and since when. "
        "closed is true when no session is running now.",
        responses={200: ClinicNowSerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        clinic = container.chairs_now_query().chairs_now(request_actor(request), pk)
        return Response(ClinicNowSerializer(clinic).data)


class SeatableStudentsView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="clinic_seatable_students",
        summary="Students I can seat in the clinic",
        description="SV-15: students of courses run in the clinic this term first, then, with "
        "?q=, other students by name or university ID. At most 20; chair_id is the chair a "
        "student sits at now.",
        parameters=[OpenApiParameter("q", OpenApiTypes.STR)],
        responses={200: SeatableStudentSerializer(many=True), **ERRORS},
    )
    def get(self, request, pk: int):
        found = container.seatable_students_query().seatable(
            request_actor(request), pk, request.query_params.get("q", "")
        )
        return Response(SeatableStudentSerializer(found, many=True).data)


class SeatView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="chair_seat",
        summary="Give the chair to one to three students",
        description="SV-15, BR-15, US-26: during a session of the chair's clinic; refused "
        "with no_session_now, chair_out_of_service, chair_busy, students_count, not_a_student "
        "or student_already_seated.",
        request=SeatSerializer,
        responses={201: OccupancySerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = SeatSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        occupancy = container.seat_student().execute(
            request_actor(request), SeatStudentCommand(pk, body.validated_data["student_ids"])
        )
        return Response(OccupancySerializer(occupancy).data, status=201)


class FreeView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="chair_free",
        summary="Free the chair",
        description="SV-15, US-26: the students finished; chair_not_busy when nobody sits "
        "there. The end of the session frees the chair too.",
        request=None,
        responses={200: OccupancySerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        occupancy = container.free_chair().execute(request_actor(request), pk)
        return Response(OccupancySerializer(occupancy).data)
