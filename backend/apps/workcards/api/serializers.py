"""Work cards API bodies (design section 7). Requests are turned into the services'
commands; responses serialize the module's DTOs."""

from rest_framework import serializers

from apps.core.api.serializers import UTCDateTimeField
from apps.workcards.application.dtos import CaseStatus, StepStatus

NOTE_MAX = 2000
COMMENT_MAX = 1000


class StepSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    case_id = serializers.IntegerField()
    order = serializers.IntegerField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField()
    status = serializers.ChoiceField(choices=[s.value for s in StepStatus])
    photo_required = serializers.BooleanField()
    xray_required = serializers.BooleanField()
    grading_scheme_id = serializers.IntegerField(allow_null=True)
    student_id = serializers.IntegerField(
        allow_null=True, help_text="The student who submitted it; stays after a transfer."
    )
    note = serializers.CharField()
    submitted_at = UTCDateTimeField(allow_null=True)
    supervisor_id = serializers.IntegerField(allow_null=True)
    supervisor_name_ar = serializers.CharField(
        help_text="P1.18: the Arabic name of the supervisor who approved or returned it; empty "
        "while nobody did, or when it cannot be read."
    )
    supervisor_name_en = serializers.CharField(help_text="P1.18: the supervisor's English name.")
    grade_value = serializers.DecimalField(max_digits=6, decimal_places=2, allow_null=True)
    grade_code = serializers.CharField(allow_null=True)
    comment = serializers.CharField(help_text="The supervisor's comment (return or approval).")
    approved_at = UTCDateTimeField(allow_null=True)
    returned_at = UTCDateTimeField(allow_null=True)
    media_ids = serializers.ListField(child=serializers.IntegerField())


class CaseSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    work_card_id = serializers.IntegerField()
    student_id = serializers.IntegerField()
    course_id = serializers.IntegerField(allow_null=True)
    patient_id = serializers.IntegerField()
    case_type_id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    tooth = serializers.IntegerField(allow_null=True)
    referral_id = serializers.IntegerField(allow_null=True)
    exercise_no = serializers.IntegerField()
    status = serializers.ChoiceField(choices=[s.value for s in CaseStatus])
    completed_by_id = serializers.IntegerField(allow_null=True)
    completed_at = UTCDateTimeField(allow_null=True)
    created_at = UTCDateTimeField(allow_null=True)


class CaseDetailSerializer(serializers.Serializer):
    """A case with its steps in order. ``ready_to_complete``: every step is approved."""

    case = CaseSerializer()
    steps = StepSerializer(many=True)
    ready_to_complete = serializers.BooleanField()


class ProgressSerializer(serializers.Serializer):
    case_type_id = serializers.IntegerField()
    completed = serializers.IntegerField()
    required = serializers.IntegerField()


class WorkCardProgressSerializer(serializers.Serializer):
    items = ProgressSerializer(many=True)
    completed = serializers.IntegerField()
    required = serializers.IntegerField()


class WorkCardSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    enrollment_id = serializers.IntegerField()
    student_id = serializers.IntegerField()
    course_id = serializers.IntegerField()
    term_id = serializers.IntegerField(allow_null=True)
    card_no = serializers.CharField()
    course_name_ar = serializers.CharField(
        help_text="P1.14: the course's Arabic name; empty when it cannot be read."
    )
    course_name_en = serializers.CharField(help_text="P1.14: the course's English name.")
    term_name = serializers.CharField(
        help_text="P1.14: the term's name (it has one); empty when it cannot be read."
    )


class WorkCardListItemSerializer(serializers.Serializer):
    card = WorkCardSerializer()
    progress = WorkCardProgressSerializer()


class WorkCardDetailSerializer(WorkCardListItemSerializer):
    cases = CaseDetailSerializer(many=True)


class StepSubmitSerializer(serializers.Serializer):
    note = serializers.CharField(required=False, allow_blank=True, max_length=NOTE_MAX, default="")
    media_ids = serializers.ListField(
        child=serializers.IntegerField(min_value=1),
        required=False,
        default=list,
        help_text="Photos and X-rays uploaded with POST /media/ for this patient.",
    )


class StepApproveSerializer(serializers.Serializer):
    grade_value = serializers.DecimalField(
        max_digits=6,
        decimal_places=2,
        required=False,
        allow_null=True,
        default=None,
        help_text="For a numeric grading scheme.",
    )
    grade_code = serializers.CharField(
        required=False,
        allow_blank=True,
        max_length=20,
        default="",
        help_text="For a code scheme (A, B, …) or pass / fail.",
    )
    comment = serializers.CharField(
        required=False, allow_blank=True, max_length=COMMENT_MAX, default=""
    )


class StepXraysSerializer(serializers.Serializer):
    media_ids = serializers.ListField(
        child=serializers.IntegerField(min_value=1),
        allow_empty=False,
        help_text="X-rays from POST /sensor-images/{id}/attach/ or POST /media/ for this patient.",
    )


class StepReturnSerializer(serializers.Serializer):
    comment = serializers.CharField(allow_blank=True, max_length=COMMENT_MAX)


class CaseToCompleteSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    patient_id = serializers.IntegerField()
    patient_name = serializers.CharField(help_text="Empty when the patient is not found.")
    patient_file_no = serializers.CharField(help_text="Empty when the patient is not found.")
    student_id = serializers.IntegerField()
    student_name_ar = serializers.CharField(help_text="Empty when the student is not found.")
    student_name_en = serializers.CharField(help_text="Empty when the student is not found.")
    tooth = serializers.IntegerField(allow_null=True)
    last_step_id = serializers.IntegerField()
    approved_at = UTCDateTimeField(
        allow_null=True, help_text="When the last of its steps was approved."
    )


class ApprovalItemSerializer(serializers.Serializer):
    type = serializers.ChoiceField(choices=["diagnosis", "step"])
    id = serializers.IntegerField(help_text="The diagnosis id or the step id.")
    patient_id = serializers.IntegerField()
    student_id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    submitted_at = UTCDateTimeField(allow_null=True)
    case_id = serializers.IntegerField(allow_null=True)
    step_order = serializers.IntegerField(allow_null=True)
    step_name_ar = serializers.CharField()
    step_name_en = serializers.CharField()
    patient_name = serializers.CharField(help_text="Empty when the patient is not found.")
    patient_file_no = serializers.CharField(help_text="Empty when the patient is not found.")
    student_name_ar = serializers.CharField(help_text="Empty when the student is not found.")
    student_name_en = serializers.CharField(help_text="Empty when the student is not found.")
