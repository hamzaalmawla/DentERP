"""Patients API bodies. They serialize the DTOs the query services and services return; none
carries clinical data except the medical alerts of a patient's record."""

from django.utils.translation import get_language
from drf_spectacular.utils import extend_schema_field
from rest_framework import serializers

from apps.core.api.serializers import UTCDateTimeField
from apps.patients.application.dtos import AssignmentPurpose, QueueStatus, Sex


class PatientSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    file_no = serializers.CharField()
    full_name = serializers.CharField()
    sex = serializers.ChoiceField(choices=[s.value for s in Sex])
    date_of_birth = serializers.DateField(allow_null=True)
    national_id = serializers.CharField(allow_null=True)
    phone = serializers.CharField()
    job = serializers.CharField()
    address = serializers.CharField()
    registered_at = UTCDateTimeField()


class MedicalAlertSerializer(serializers.Serializer):
    item_id = serializers.IntegerField()
    question = serializers.SerializerMethodField()
    details = serializers.CharField()

    def get_question(self, alert) -> str:
        arabic = (get_language() or "ar").startswith("ar")
        return alert.question_ar if arabic else alert.question_en


class PatientRowSerializer(PatientSerializer):
    """A patient of a list with their medical alerts, shown first (ST-03, US-12). The alerts
    come in the serializer's context (``alerts``: patient id → alerts)."""

    alerts = serializers.SerializerMethodField()

    @extend_schema_field(MedicalAlertSerializer(many=True))
    def get_alerts(self, patient) -> list:
        found = self.context.get("alerts", {}).get(patient.id, ())
        return MedicalAlertSerializer(found, many=True).data


class PatientPageSerializer(serializers.Serializer):
    count = serializers.IntegerField()
    next = serializers.URLField(allow_null=True)
    previous = serializers.URLField(allow_null=True)
    results = PatientRowSerializer(many=True)


class AssignmentSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    student_id = serializers.IntegerField()
    student_name_ar = serializers.CharField(
        help_text="P1.17: the student's Arabic name; empty when it cannot be read."
    )
    student_name_en = serializers.CharField(help_text="P1.17: the student's English name.")
    purpose = serializers.ChoiceField(choices=[p.value for p in AssignmentPurpose])
    case_id = serializers.IntegerField(allow_null=True)
    started_at = UTCDateTimeField()


class PatientRecordSerializer(serializers.Serializer):
    """The patient's details with the medical alerts first (the red banner, US-12)."""

    alerts = MedicalAlertSerializer(many=True)
    patient = PatientSerializer()
    assignments = AssignmentSerializer(many=True)


class PatientSummarySerializer(serializers.Serializer):
    id = serializers.IntegerField()
    file_no = serializers.CharField()
    full_name = serializers.CharField()
    sex = serializers.ChoiceField(choices=[s.value for s in Sex])
    date_of_birth = serializers.DateField(allow_null=True)


class QueueEntrySerializer(serializers.Serializer):
    id = serializers.IntegerField()
    patient = PatientSummarySerializer()
    clinic_id = serializers.IntegerField()
    status = serializers.ChoiceField(choices=[s.value for s in QueueStatus])
    sent_at = UTCDateTimeField()
    assigned_student_id = serializers.IntegerField(allow_null=True)
    assigned_at = UTCDateTimeField(allow_null=True)


class PatientListQuerySerializer(serializers.Serializer):
    search = serializers.CharField(required=False, allow_blank=True, max_length=150)
    page = serializers.IntegerField(required=False, min_value=1, default=1)
    page_size = serializers.IntegerField(required=False, min_value=1, max_value=100, default=20)


class QueueQuerySerializer(serializers.Serializer):
    clinic = serializers.IntegerField(required=False, min_value=1)


class AssignSerializer(serializers.Serializer):
    student_id = serializers.IntegerField(min_value=1)


class CancelQueueEntrySerializer(serializers.Serializer):
    reason = serializers.CharField(allow_blank=True, max_length=500)


class TransferRequestSerializer(serializers.Serializer):
    to_student_id = serializers.IntegerField(min_value=1)
    reason = serializers.CharField(allow_blank=True, max_length=500)
    from_student_id = serializers.IntegerField(min_value=1, required=False, allow_null=True)


class TransferSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    patient_id = serializers.IntegerField()
    from_student_id = serializers.IntegerField()
    to_student_id = serializers.IntegerField()
    reason = serializers.CharField()
    at = UTCDateTimeField()
    moved_case_ids = serializers.ListField(child=serializers.IntegerField())
