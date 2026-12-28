"""Diagnosis API bodies (design section 7): the F1 sections in one nested body. Requests are
turned into the services' commands; responses serialize ``DiagnosisDTO``."""

from rest_framework import serializers

from apps.core.api.serializers import UTCDateTimeField
from apps.diagnosis.application.dtos import (
    DiagnosisStatus,
    F1Changes,
    HistoryAnswer,
    IndexScore,
    PlanEntry,
    PlanItemStatus,
    SoftTissueFinding,
    ToothFinding,
)

TEXT_MAX = 2000


class HistoryAnswerSerializer(serializers.Serializer):
    item_id = serializers.IntegerField(min_value=1)
    answer = serializers.CharField(
        allow_blank=True, max_length=500, help_text="yes / no, or the text of a text question."
    )
    details = serializers.CharField(required=False, allow_blank=True, max_length=500, default="")


class ToothFindingSerializer(serializers.Serializer):
    tooth = serializers.IntegerField(help_text="FDI number: 11-48, primary teeth 51-85.")
    code_id = serializers.IntegerField(min_value=1, help_text="A tooth code from /lookups/.")


class SoftTissueFindingSerializer(serializers.Serializer):
    site_id = serializers.IntegerField(min_value=1)
    is_normal = serializers.BooleanField()
    note = serializers.CharField(required=False, allow_blank=True, max_length=500, default="")


class IndexScoreSerializer(serializers.Serializer):
    definition_id = serializers.IntegerField(min_value=1)
    score = serializers.IntegerField(min_value=0)


class PlanEntrySerializer(serializers.Serializer):
    id = serializers.IntegerField(
        required=False, allow_null=True, help_text="A saved plan item to keep; omit for new."
    )
    treatment_type_id = serializers.IntegerField(min_value=1)
    teeth = serializers.ListField(child=serializers.IntegerField(), required=False, default=list)
    note = serializers.CharField(required=False, allow_blank=True, max_length=500, default="")


class DraftUpdateSerializer(serializers.Serializer):
    """PATCH: every key is optional; a section sent replaces the saved one as a whole."""

    chief_complaint = serializers.CharField(required=False, allow_blank=True, max_length=TEXT_MAX)
    medical_history = HistoryAnswerSerializer(many=True, required=False)
    tooth_findings = ToothFindingSerializer(many=True, required=False)
    soft_tissue_findings = SoftTissueFindingSerializer(many=True, required=False)
    soft_tissue_notes = serializers.CharField(required=False, allow_blank=True, max_length=TEXT_MAX)
    index_scores = IndexScoreSerializer(many=True, required=False)
    xray_findings = serializers.CharField(required=False, allow_blank=True, max_length=TEXT_MAX)
    xray_media_ids = serializers.ListField(
        child=serializers.IntegerField(min_value=1),
        required=False,
        help_text="Uploaded X-ray images (POST /media/).",
    )
    diagnosis_text = serializers.CharField(required=False, allow_blank=True, max_length=TEXT_MAX)
    plan_items = PlanEntrySerializer(many=True, required=False)

    def changes(self) -> F1Changes:
        data = self.validated_data

        def many(name, build):
            return None if name not in data else tuple(build(row) for row in data[name])

        return F1Changes(
            chief_complaint=data.get("chief_complaint"),
            medical_history=many(
                "medical_history",
                lambda r: HistoryAnswer(r["item_id"], r["answer"], r.get("details", "")),
            ),
            tooth_findings=many("tooth_findings", lambda r: ToothFinding(r["tooth"], r["code_id"])),
            soft_tissue_findings=many(
                "soft_tissue_findings",
                lambda r: SoftTissueFinding(r["site_id"], r["is_normal"], r.get("note", "")),
            ),
            soft_tissue_notes=data.get("soft_tissue_notes"),
            index_scores=many("index_scores", lambda r: IndexScore(r["definition_id"], r["score"])),
            xray_findings=data.get("xray_findings"),
            xray_media_ids=(tuple(data["xray_media_ids"]) if "xray_media_ids" in data else None),
            diagnosis_text=data.get("diagnosis_text"),
            plan_items=many(
                "plan_items",
                lambda r: PlanEntry(
                    r["treatment_type_id"],
                    tuple(r.get("teeth", ())),
                    r.get("note", ""),
                    r.get("id"),
                ),
            ),
        )


class CreateSerializer(serializers.Serializer):
    patient_id = serializers.IntegerField(min_value=1)
    revise = serializers.BooleanField(
        required=False,
        default=False,
        help_text="Change the patient's approved diagnosis: a new version with every section "
        "copied (SYS-05).",
    )


class SubmitSerializer(serializers.Serializer):
    supervisor_id = serializers.IntegerField(
        min_value=1, help_text="A supervisor of the diagnosis' clinic."
    )


class DiagnosisSupervisorSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    name_ar = serializers.CharField()
    name_en = serializers.CharField()


class DiagnosisToReferSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    patient_id = serializers.IntegerField()
    patient_name = serializers.CharField()
    patient_file_no = serializers.CharField()
    clinic_id = serializers.IntegerField()
    approved_at = UTCDateTimeField(allow_null=True)
    items_to_refer = serializers.IntegerField(help_text="Plan items not referred yet.")


class AddXraysSerializer(serializers.Serializer):
    media_ids = serializers.ListField(
        child=serializers.IntegerField(min_value=1),
        allow_empty=False,
        help_text="X-rays from POST /sensor-images/{id}/attach/ or POST /media/ for this patient.",
    )


class ReturnSerializer(serializers.Serializer):
    comment = serializers.CharField(allow_blank=True, max_length=1000)


class PlanItemSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    treatment_type_id = serializers.IntegerField()
    department_id = serializers.IntegerField()
    teeth = serializers.ListField(child=serializers.IntegerField())
    note = serializers.CharField()
    status = serializers.ChoiceField(choices=[s.value for s in PlanItemStatus])


class DiagnosisSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    patient_id = serializers.IntegerField()
    student_id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    status = serializers.ChoiceField(choices=[s.value for s in DiagnosisStatus])
    version = serializers.IntegerField()
    previous_id = serializers.IntegerField(allow_null=True)
    supervisor_id = serializers.IntegerField(allow_null=True)
    chief_complaint = serializers.CharField()
    medical_history = HistoryAnswerSerializer(many=True)
    tooth_findings = ToothFindingSerializer(many=True)
    soft_tissue_findings = SoftTissueFindingSerializer(many=True)
    soft_tissue_notes = serializers.CharField()
    index_scores = IndexScoreSerializer(many=True)
    xray_findings = serializers.CharField()
    xray_media_ids = serializers.ListField(child=serializers.IntegerField())
    diagnosis_text = serializers.CharField()
    plan_items = PlanItemSerializer(many=True)
    return_comment = serializers.CharField()
    created_at = UTCDateTimeField()
    submitted_at = UTCDateTimeField(allow_null=True)
    returned_at = UTCDateTimeField(allow_null=True)
    approved_at = UTCDateTimeField(allow_null=True)
