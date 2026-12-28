"""Serializers of the scheduling endpoints: they read the DTOs the services return."""

from rest_framework import serializers

from apps.core.api.serializers import in_request_language
from apps.scheduling.application.dtos import ChairState, OccupancyEndReason
from apps.setup.application.dtos import ClinicType


class MyClinicSerializer(serializers.Serializer):
    """A clinic the supervisor works in."""

    id = serializers.IntegerField()
    number = serializers.CharField()
    name = serializers.SerializerMethodField()
    type = serializers.ChoiceField(choices=[value.value for value in ClinicType])

    def get_name(self, clinic) -> str:
        return in_request_language(clinic.name_ar, clinic.name_en)


class BoardStudentSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField()
    university_id = serializers.CharField(allow_null=True)


class ChairNowSerializer(serializers.Serializer):
    """A chair of the clinic now: its state, and on a busy chair who sits there and since
    when. No patient data."""

    id = serializers.IntegerField()
    number = serializers.IntegerField()
    label = serializers.CharField(allow_blank=True)
    display_name = serializers.CharField()
    state = serializers.ChoiceField(choices=[s.value for s in ChairState])
    layout_row = serializers.IntegerField(allow_null=True)
    layout_col = serializers.IntegerField(allow_null=True)
    students = BoardStudentSerializer(many=True)
    seated_at = serializers.DateTimeField(allow_null=True)
    seated_by_name_ar = serializers.CharField(allow_blank=True)
    seated_by_name_en = serializers.CharField(allow_blank=True)
    status_reason = serializers.CharField(allow_blank=True)
    status_since = serializers.DateTimeField(allow_null=True)
    ticket_id = serializers.IntegerField(
        allow_null=True, help_text="P1.9: the open blocking ticket of an out-of-service chair."
    )
    fault_name_ar = serializers.CharField(allow_blank=True)
    fault_name_en = serializers.CharField(allow_blank=True)


class ClinicNowSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    number = serializers.CharField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField()
    layout_rows = serializers.IntegerField()
    layout_cols = serializers.IntegerField()
    closed = serializers.BooleanField()
    session_id = serializers.IntegerField(allow_null=True)
    session_name_ar = serializers.CharField(allow_blank=True)
    session_name_en = serializers.CharField(allow_blank=True)
    counts = serializers.SerializerMethodField()
    chairs = ChairNowSerializer(many=True)

    def get_counts(self, clinic) -> dict[str, int]:
        return {state.value: clinic.count(state) for state in ChairState}


class SeatableStudentSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField()
    university_id = serializers.CharField(allow_null=True)
    in_clinic_course = serializers.BooleanField()
    students_per_chair = serializers.IntegerField(allow_null=True)
    chair_id = serializers.IntegerField(allow_null=True)
    planned_chair_id = serializers.IntegerField(allow_null=True)


class SeatSerializer(serializers.Serializer):
    student_ids = serializers.ListField(child=serializers.IntegerField(min_value=1), max_length=10)


class OccupancySerializer(serializers.Serializer):
    id = serializers.IntegerField()
    chair_id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    day = serializers.DateField()
    session_id = serializers.IntegerField()
    student_ids = serializers.ListField(child=serializers.IntegerField())
    seated_by_id = serializers.IntegerField()
    seated_at = serializers.DateTimeField()
    ends_at = serializers.DateTimeField()
    freed_by_id = serializers.IntegerField(allow_null=True)
    freed_at = serializers.DateTimeField(allow_null=True)
    end_reason = serializers.ChoiceField(
        choices=[r.value for r in OccupancyEndReason], allow_null=True
    )


# --- Distribution and attendance (P1.8) -----------------------------------------------------


class ChairAssignmentSerializer(serializers.Serializer):
    """A student on a chair for one session of one day; ``present`` is null until attendance
    is marked."""

    id = serializers.IntegerField()
    day = serializers.DateField()
    session_id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    chair_id = serializers.IntegerField()
    course_id = serializers.IntegerField()
    student_id = serializers.IntegerField()
    present = serializers.BooleanField(allow_null=True)


class ScheduleEntrySerializer(serializers.Serializer):
    assignment_id = serializers.IntegerField()
    day = serializers.DateField()
    session_id = serializers.IntegerField()
    session_name_ar = serializers.CharField(allow_blank=True)
    session_name_en = serializers.CharField(allow_blank=True)
    start_time = serializers.TimeField(allow_null=True)
    end_time = serializers.TimeField(allow_null=True)
    clinic_id = serializers.IntegerField()
    clinic_number = serializers.CharField()
    clinic_name_ar = serializers.CharField()
    clinic_name_en = serializers.CharField(allow_blank=True)
    chair_id = serializers.IntegerField()
    chair_display_name = serializers.CharField()
    course_id = serializers.IntegerField()
    course_code = serializers.CharField()
    course_name_ar = serializers.CharField()
    course_name_en = serializers.CharField(allow_blank=True)
    student_id = serializers.IntegerField()
    present = serializers.BooleanField(allow_null=True)


class PlanSessionSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField(allow_blank=True)
    start_time = serializers.TimeField()
    end_time = serializers.TimeField()


class PlanChairSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    number = serializers.IntegerField()
    display_name = serializers.CharField()
    in_service = serializers.BooleanField()


class PlanCourseSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    code = serializers.CharField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField(allow_blank=True)
    students_per_chair = serializers.IntegerField()


class DayStudentSerializer(serializers.Serializer):
    assignment_id = serializers.IntegerField()
    student_id = serializers.IntegerField()
    name_ar = serializers.CharField(allow_blank=True)
    name_en = serializers.CharField(allow_blank=True)
    university_id = serializers.CharField(allow_null=True)
    present = serializers.BooleanField(allow_null=True)


class DayCellSerializer(serializers.Serializer):
    session_id = serializers.IntegerField()
    chair_id = serializers.IntegerField()
    course_id = serializers.IntegerField()
    students = DayStudentSerializer(many=True)


class ClinicDaySerializer(serializers.Serializer):
    """The clinic's chair-by-session grid of a day: one cell per session, chair and course
    with its students and their attendance. Chairs out of service keep their cells, so the
    supervisor sees who to move (BR-12)."""

    clinic_id = serializers.IntegerField()
    clinic_number = serializers.CharField()
    clinic_name_ar = serializers.CharField()
    clinic_name_en = serializers.CharField(allow_blank=True)
    day = serializers.DateField()
    sessions = PlanSessionSerializer(many=True)
    chairs = PlanChairSerializer(many=True)
    courses = PlanCourseSerializer(many=True)
    cells = DayCellSerializer(many=True)


class AttendanceMarkSerializer(serializers.Serializer):
    assignment_id = serializers.IntegerField(min_value=1)
    present = serializers.BooleanField()


class AttendanceSerializer(serializers.Serializer):
    marks = AttendanceMarkSerializer(many=True, allow_empty=False, max_length=500)


class MoveSerializer(serializers.Serializer):
    chair_id = serializers.IntegerField(min_value=1)


class SensorBridgeSerializer(serializers.Serializer):
    """An X-ray sensor bridge (Nanopix Bridge) the user may connect to (ST-16, SV-16). The app
    finds it on the clinic Wi-Fi by ``sensor_number`` (the bridge's ``clinic_id``) and pairs
    with ``pairing_code`` (``POST /api/handshake`` on the bridge)."""

    clinic_id = serializers.IntegerField()
    clinic_number = serializers.CharField()
    clinic_name_ar = serializers.CharField()
    clinic_name_en = serializers.CharField(allow_blank=True)
    sensor_number = serializers.CharField(
        help_text="The clinic number typed in the bridge: its discovery reply's clinic_id."
    )
    pairing_code = serializers.CharField(help_text="Secret: keep it in secure storage.")
