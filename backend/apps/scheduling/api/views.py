"""Scheduling endpoints (design section 7).

P1.5b: the supervisor's chair table, seating students and freeing chairs (SV-15, BR-15).
P1.8: my schedule (ST-12), the clinic's day with attendance (SV-11), marking attendance and
moving a student to another chair for a session.
Each view checks the role, calls one service or query with the actor and serializes the DTO
it returns; a clinic, chair or assignment outside the supervisor's scope is 404.
"""

from datetime import date

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.exceptions import ValidationError
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.api.context import request_actor
from apps.accounts.api.permissions import HasAnyRole, IsSupervisor, RoleCode
from apps.core.api.serializers import ErrorSerializer
from apps.scheduling import container
from apps.scheduling.application.dtos import AttendanceMark
from apps.scheduling.application.services import MoveStudentCommand, SeatStudentCommand

from .serializers import (
    AttendanceSerializer,
    ChairAssignmentSerializer,
    ClinicDaySerializer,
    ClinicNowSerializer,
    MoveSerializer,
    MyClinicSerializer,
    OccupancySerializer,
    ScheduleEntrySerializer,
    SeatableStudentSerializer,
    SeatSerializer,
    SensorBridgeSerializer,
)

ERRORS = {401: ErrorSerializer, 403: ErrorSerializer, 404: ErrorSerializer}
REFUSED = {400: ErrorSerializer, 409: ErrorSerializer}
DATE = OpenApiParameter("date", OpenApiTypes.DATE, description="Default: today (Damascus).")


def _date_param(request) -> date | None:
    raw = request.query_params.get("date")
    if not raw:
        return None
    try:
        return date.fromisoformat(raw)
    except ValueError:
        raise ValidationError({"date": ["Use the format YYYY-MM-DD."]}) from None


class ScheduleView(APIView):
    permission_classes = [HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR)]

    @extend_schema(
        tags=["chairs"],
        operation_id="schedule",
        summary="My chairs and sessions for the coming days",
        description="ST-12: a student's own chairs and sessions from ?date= (today by "
        "default) for 14 days, by day and session; a supervisor's clinics for that one day.",
        parameters=[DATE],
        responses={200: ScheduleEntrySerializer(many=True), 400: ErrorSerializer, **ERRORS},
    )
    def get(self, request):
        entries = container.schedule_query().schedule(request_actor(request), _date_param(request))
        return Response(ScheduleEntrySerializer(entries, many=True).data)


class MyClinicsView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="clinics_mine",
        summary="The clinics I work in",
        description="SV-11, SV-15: the active clinics in the supervisor's scope, by number: the "
        "ones whose /today/ and /chairs/now/ they may open.",
        responses={200: MyClinicSerializer(many=True), 401: ErrorSerializer, 403: ErrorSerializer},
    )
    def get(self, request):
        clinics = container.distribution_query().clinics(request_actor(request))
        return Response(MyClinicSerializer(clinics, many=True).data)


class ClinicTodayView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="clinic_today",
        summary="The clinic's chair by session grid with students and attendance",
        description="SV-11, US-21: the distribution of a clinic in my scope for a day (?date=, "
        "today by default): one cell per session, chair and course, with each student's "
        "assignment_id and attendance (present is null until marked).",
        parameters=[DATE],
        responses={200: ClinicDaySerializer, 400: ErrorSerializer, **ERRORS},
    )
    def get(self, request, pk: int):
        day = _date_param(request) or container.clinic_today()
        grid = container.clinic_day_query().day(request_actor(request), pk, day)
        return Response(ClinicDaySerializer(grid).data)


class AttendanceView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="attendance_mark",
        summary="Mark attendance in bulk",
        description="SV-11, US-21: each mark sets one assignment present or absent, in clinics "
        "of my scope (an assignment outside it is 404), on the day of the session or after it "
        "(attendance_in_future). A mark can be changed.",
        request=AttendanceSerializer,
        responses={200: ChairAssignmentSerializer(many=True), **REFUSED, **ERRORS},
    )
    def post(self, request):
        body = AttendanceSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        marks = [
            AttendanceMark(item["assignment_id"], item["present"])
            for item in body.validated_data["marks"]
        ]
        saved = container.mark_attendance().execute(request_actor(request), marks)
        return Response(ChairAssignmentSerializer(saved, many=True).data)


class AssignmentMoveView(APIView):
    permission_classes = [IsSupervisor]

    @extend_schema(
        tags=["chairs"],
        operation_id="assignment_move",
        summary="Move a student to another chair for this session",
        description="SV-11: another chair of the same clinic, for that session only; refused "
        "with day_in_past, chair_not_in_clinic, chair_out_of_service (BR-12), chair_taken "
        "(another course holds it) or chair_full (students per chair).",
        request=MoveSerializer,
        responses={200: ChairAssignmentSerializer, **REFUSED, **ERRORS},
    )
    def post(self, request, pk: int):
        body = MoveSerializer(data=request.data)
        body.is_valid(raise_exception=True)
        moved = container.move_student().execute(
            request_actor(request), MoveStudentCommand(pk, body.validated_data["chair_id"])
        )
        return Response(ChairAssignmentSerializer(moved).data)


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
        description="SV-15: students planned for the session running now first "
        "(planned_chair_id), then students of courses run in the clinic this term, then, with "
        "?q=, other students by name or university ID. At most 20; chair_id is the chair a "
        "student sits at now. students_per_chair is how many students the student's course here "
        "allows at one chair (null without a course here); seating more is allowed, up to three.",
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


class SensorBridgesView(APIView):
    permission_classes = [HasAnyRole(RoleCode.STUDENT, RoleCode.SUPERVISOR)]

    @extend_schema(
        tags=["chairs"],
        operation_id="sensor_bridges",
        summary="The X-ray sensor bridges I may connect to, with their pairing codes",
        description="ST-16, SV-16: a student gets the bridge of the clinic they are seated in "
        "now (empty when not seated or the clinic has no sensor); a supervisor gets the "
        "bridges of the clinics in their scope. Call it again when the app opens and when "
        "the student is seated or freed; drop a bridge that is no longer listed.",
        responses={200: SensorBridgeSerializer(many=True), **ERRORS},
    )
    def get(self, request):
        bridges = container.sensor_bridge_query().my_bridges(request_actor(request))
        response = Response(SensorBridgeSerializer(bridges, many=True).data)
        response["Cache-Control"] = "no-store"  # pairing codes
        return response
