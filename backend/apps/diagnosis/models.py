"""Diagnosis persistence (design section 6), part of the persistence adapter: services never
import this file.

Patients, clinics, users and the F1 lists belong to other modules: the tables refer to them by
name only, and the repositories never read into them. Rows are never deleted: a section row
left out of a draft is deactivated, and activated again when it comes back. Every table keeps a
full history (simple-history).
"""

from django.conf import settings
from django.contrib.postgres.fields import ArrayField
from django.db import models
from django.db.models import Q
from django.utils.translation import gettext_lazy as _

from apps.core.infrastructure.history import track_history
from apps.core.models import BaseModel
from apps.diagnosis.domain.teeth import VALID_TEETH
from apps.diagnosis.domain.values import DiagnosisStatus, PlanItemStatus
from apps.diagnosis.domain.workflow import IN_PROGRESS

STATUS_CHOICES = [
    (DiagnosisStatus.DRAFT.value, _("Draft")),
    (DiagnosisStatus.SUBMITTED.value, _("Submitted")),
    (DiagnosisStatus.APPROVED.value, _("Approved")),
    (DiagnosisStatus.RETURNED.value, _("Returned")),
]
PLAN_STATUS_CHOICES = [
    (PlanItemStatus.PLANNED.value, _("Planned")),
    (PlanItemStatus.REFERRED.value, _("Referred")),
    (PlanItemStatus.DONE.value, _("Done")),
    (PlanItemStatus.CANCELLED.value, _("Cancelled")),
]
TEETH = sorted(VALID_TEETH)


def _user(verbose_name, *, null: bool = False):
    return models.ForeignKey(
        settings.AUTH_USER_MODEL,
        verbose_name=verbose_name,
        on_delete=models.PROTECT,
        null=null,
        blank=null,
        related_name="+",
    )


def _ref(model: str, verbose_name):
    return models.ForeignKey(
        model, verbose_name=verbose_name, on_delete=models.PROTECT, related_name="+"
    )


class Diagnosis(BaseModel):
    """One diagnosis (form F1) of a patient. ``version`` counts the patient's diagnoses; a
    change after approval is the next version, linked by ``previous`` (SYS-05)."""

    patient = _ref("patients.Patient", _("patient"))
    student = _user(_("student"))
    supervisor = _user(_("supervisor"), null=True)
    clinic = _ref("setup.Clinic", _("clinic"))
    status = models.CharField(
        _("status"), max_length=10, choices=STATUS_CHOICES, default=DiagnosisStatus.DRAFT.value
    )
    version = models.PositiveIntegerField(_("version"), default=1)
    previous = models.ForeignKey(
        "self",
        verbose_name=_("previous version"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
    )
    chief_complaint = models.TextField(_("chief complaint"), blank=True)
    soft_tissue_notes = models.TextField(_("soft tissue notes"), blank=True)
    xray_findings = models.TextField(_("X-ray findings"), blank=True)
    # The X-ray images (media module, P1.5), in the order the student gave them.
    xray_media_ids = ArrayField(
        models.PositiveIntegerField(), verbose_name=_("X-ray images"), default=list, blank=True
    )
    diagnosis_text = models.TextField(_("diagnosis"), blank=True)
    return_comment = models.TextField(_("supervisor's comment"), blank=True)
    submitted_at = models.DateTimeField(_("submitted at"), null=True, blank=True)
    approved_at = models.DateTimeField(_("approved at"), null=True, blank=True)
    returned_at = models.DateTimeField(_("returned at"), null=True, blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("diagnosis")
        verbose_name_plural = _("diagnoses")
        ordering = ["-created_at", "-id"]
        constraints = [
            # BR-02: one diagnosis in progress per patient.
            models.UniqueConstraint(
                fields=["patient"],
                condition=Q(status__in=sorted(s.value for s in IN_PROGRESS), is_active=True),
                name="diagnosis_one_in_progress",
            ),
            models.UniqueConstraint(fields=["patient", "version"], name="diagnosis_version_unique"),
        ]
        indexes = [
            models.Index(fields=["clinic", "status"], name="diagnosis_clinic_status"),
            models.Index(fields=["student", "status"], name="diagnosis_student_status"),
        ]

    def __str__(self) -> str:
        return f"{self.patient_id} v{self.version} ({self.status})"


class SubmittedDiagnosis(Diagnosis):
    """The approvals screen of the dashboard: diagnoses waiting for a supervisor."""

    class Meta:
        proxy = True
        verbose_name = _("diagnosis to approve")
        verbose_name_plural = _("diagnoses to approve")


class MedicalHistoryAnswer(BaseModel):
    diagnosis = models.ForeignKey(
        Diagnosis, on_delete=models.PROTECT, related_name="history_answers"
    )
    item = _ref("setup.MedicalHistoryItem", _("question"))
    answer = models.CharField(_("answer"), max_length=500, blank=True)
    details = models.CharField(_("details"), max_length=500, blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("medical history answer")
        verbose_name_plural = _("medical history answers")
        constraints = [
            models.UniqueConstraint(fields=["diagnosis", "item"], name="diagnosis_answer_unique")
        ]


class ToothFinding(BaseModel):
    diagnosis = models.ForeignKey(
        Diagnosis, on_delete=models.PROTECT, related_name="tooth_findings"
    )
    tooth = models.PositiveSmallIntegerField(_("tooth (FDI)"))
    code = _ref("setup.ToothCode", _("code"))

    history = track_history()

    class Meta:
        verbose_name = _("tooth finding")
        verbose_name_plural = _("tooth findings")
        constraints = [
            models.UniqueConstraint(
                fields=["diagnosis", "tooth", "code"], name="diagnosis_tooth_code_unique"
            ),
            models.CheckConstraint(condition=Q(tooth__in=TEETH), name="diagnosis_tooth_fdi"),
        ]


class SoftTissueFinding(BaseModel):
    diagnosis = models.ForeignKey(
        Diagnosis, on_delete=models.PROTECT, related_name="soft_tissue_findings"
    )
    site = _ref("setup.SoftTissueSite", _("site"))
    is_normal = models.BooleanField(_("normal"), default=True)
    note = models.CharField(_("note"), max_length=500, blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("soft tissue finding")
        verbose_name_plural = _("soft tissue findings")
        constraints = [
            models.UniqueConstraint(fields=["diagnosis", "site"], name="diagnosis_site_unique")
        ]


class IndexScore(BaseModel):
    """A calculus or plaque score; within the definition's range (checked by the domain)."""

    diagnosis = models.ForeignKey(Diagnosis, on_delete=models.PROTECT, related_name="index_scores")
    index_definition = _ref("setup.IndexDefinition", _("index surface"))
    score = models.PositiveSmallIntegerField(_("score"))

    history = track_history()

    class Meta:
        verbose_name = _("index score")
        verbose_name_plural = _("index scores")
        constraints = [
            models.UniqueConstraint(
                fields=["diagnosis", "index_definition"], name="diagnosis_index_unique"
            )
        ]


class PlanItem(BaseModel):
    """A treatment of the plan, referred to ``department`` (from the treatment type)."""

    diagnosis = models.ForeignKey(Diagnosis, on_delete=models.PROTECT, related_name="plan_items")
    treatment_type = _ref("setup.TreatmentType", _("treatment type"))
    department = _ref("setup.Department", _("department"))
    teeth = ArrayField(
        models.PositiveSmallIntegerField(), verbose_name=_("teeth"), default=list, blank=True
    )
    status = models.CharField(
        _("status"),
        max_length=10,
        choices=PLAN_STATUS_CHOICES,
        default=PlanItemStatus.PLANNED.value,
    )
    note = models.CharField(_("note"), max_length=500, blank=True)
    # The item of the earlier version this one copies (a revision, SYS-05).
    copied_from = models.ForeignKey(
        "self", on_delete=models.PROTECT, null=True, blank=True, related_name="+"
    )

    history = track_history()

    class Meta:
        verbose_name = _("plan item")
        verbose_name_plural = _("plan items")
        ordering = ["id"]
        indexes = [
            models.Index(fields=["status", "treatment_type"], name="diagnosis_plan_status_type")
        ]

    def __str__(self) -> str:
        return f"{self.treatment_type_id} {self.teeth}"
