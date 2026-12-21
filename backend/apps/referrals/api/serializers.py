"""Referrals API bodies (design section 7). Requests are turned into the services' commands;
responses serialize the module's DTOs."""

from rest_framework import serializers

from apps.core.api.serializers import UTCDateTimeField
from apps.referrals.application.dtos import ReferralStatus

PROCEDURE_MAX = 200
NOTE_MAX = 1000
REASON_MAX = 1000
REFERRAL_STATUS_CHOICES = [s.value for s in ReferralStatus]


class ReferralSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    patient_id = serializers.IntegerField()
    patient_name = serializers.CharField(
        help_text="P1.17: the patient's full name; empty when it cannot be read."
    )
    patient_file_no = serializers.CharField(help_text="P1.17: the patient's file number.")
    diagnosis_id = serializers.IntegerField(allow_null=True)
    from_clinic_id = serializers.IntegerField()
    to_clinic_id = serializers.IntegerField()
    referred_by_id = serializers.IntegerField()
    plan_item_ids = serializers.ListField(child=serializers.IntegerField())
    procedure = serializers.CharField()
    note = serializers.CharField()
    status = serializers.ChoiceField(choices=REFERRAL_STATUS_CHOICES)
    sent_at = UTCDateTimeField()
    accepted_by_id = serializers.IntegerField(allow_null=True)
    accepted_at = UTCDateTimeField(allow_null=True)
    assigned_student_id = serializers.IntegerField(allow_null=True)
    assigned_at = UTCDateTimeField(allow_null=True)
    reject_reason = serializers.CharField()
    rejected_at = UTCDateTimeField(allow_null=True)
    completed_at = UTCDateTimeField(allow_null=True)
    age_days = serializers.IntegerField(help_text="Whole days since it was sent, until it closed.")


class ReferralAssignedSerializer(ReferralSerializer):
    case_id = serializers.IntegerField(help_text="The case opened on the student's work card.")


class ReferralCreateSerializer(serializers.Serializer):
    diagnosis_id = serializers.IntegerField(min_value=1)
    plan_item_ids = serializers.ListField(child=serializers.IntegerField(min_value=1))
    to_clinic_id = serializers.IntegerField(min_value=1)
    procedure = serializers.CharField(
        required=False, allow_blank=True, max_length=PROCEDURE_MAX, default=""
    )
    note = serializers.CharField(required=False, allow_blank=True, max_length=NOTE_MAX, default="")


class ReferralRejectSerializer(serializers.Serializer):
    reason = serializers.CharField(allow_blank=True, max_length=REASON_MAX)


class ReferralAssignSerializer(serializers.Serializer):
    student_id = serializers.IntegerField(min_value=1)


class CandidateSerializer(serializers.Serializer):
    student_id = serializers.IntegerField()
    enrollment_id = serializers.IntegerField()
    course_id = serializers.IntegerField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField()
    university_id = serializers.CharField(allow_null=True)
    completed_count = serializers.IntegerField(help_text="Completed cases on the course's card.")
    required_count = serializers.IntegerField()
