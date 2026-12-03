"""Serializers of the scheduling endpoints: they read the DTOs the services return."""

from rest_framework import serializers

from apps.scheduling.application.dtos import ChairState, OccupancyEndReason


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
    chair_id = serializers.IntegerField(allow_null=True)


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
