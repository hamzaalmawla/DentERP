"""Work cards persistence (design section 6), part of the persistence adapter: services never
import this file.

Enrollments, courses, step templates, patients, clinics, case types and users belong to other
modules: the tables refer to them by name only, and the repositories never read into them. The
referral is kept as its id until the referrals module has its table (P1.7). Rows are never
deleted, and every table keeps a full history (simple-history).
"""

from django.conf import settings
from django.db import models
from django.db.models import Q
from django.utils.translation import gettext_lazy as _

from apps.core.infrastructure.history import track_history
from apps.core.models import BaseModel
from apps.core.names import in_language
from apps.workcards.domain.values import CaseStatus, StepStatus

CASE_STATUS_CHOICES = [
    (CaseStatus.OPEN.value, _("Open")),
    (CaseStatus.COMPLETED.value, _("Completed")),
    (CaseStatus.CANCELLED.value, _("Cancelled")),
]
STEP_STATUS_CHOICES = [
    (StepStatus.PENDING.value, _("Pending")),
    (StepStatus.SUBMITTED.value, _("Submitted")),
    (StepStatus.APPROVED.value, _("Approved")),
    (StepStatus.RETURNED.value, _("Returned")),
]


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


class WorkCard(BaseModel):
    """A student's card for one enrollment (one course in one term). ``card_no`` numbers the
    cards of a term: 1, 2, …"""

    enrollment = models.OneToOneField(
        "academics.Enrollment",
        verbose_name=_("enrollment"),
        on_delete=models.PROTECT,
        related_name="+",
    )
    student = _user(_("student"))
    course = _ref("academics.Course", _("course"))
    term = _ref("setup.Term", _("term"))
    card_no = models.CharField(_("card number"), max_length=12)

    history = track_history()

    class Meta:
        verbose_name = _("work card")
        verbose_name_plural = _("work cards")
        ordering = ["course_id", "id"]
        constraints = [
            models.UniqueConstraint(fields=["term", "card_no"], name="workcards_card_no_term"),
        ]
        indexes = [models.Index(fields=["student", "term"], name="workcards_card_student_term")]

    def __str__(self) -> str:
        return self.card_no


class Case(BaseModel):
    """A patient treated on a work card: one per referral (US-16). ``exercise_no`` counts the
    card's cases of the same type."""

    work_card = models.ForeignKey(
        WorkCard, verbose_name=_("work card"), on_delete=models.PROTECT, related_name="cases"
    )
    case_type = _ref("setup.CaseType", _("case type"))
    patient = _ref("patients.Patient", _("patient"))
    clinic = _ref("setup.Clinic", _("clinic"))
    tooth = models.PositiveSmallIntegerField(_("tooth (FDI)"), null=True, blank=True)
    referral_id = models.PositiveIntegerField(_("referral"), null=True, blank=True)
    exercise_no = models.PositiveSmallIntegerField(_("exercise number"), default=1)
    status = models.CharField(
        _("status"), max_length=10, choices=CASE_STATUS_CHOICES, default=CaseStatus.OPEN.value
    )
    completed_by = _user(_("completed by"), null=True)
    completed_at = models.DateTimeField(_("completed at"), null=True, blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("case")
        verbose_name_plural = _("cases")
        ordering = ["-created_at", "-id"]
        constraints = [
            models.UniqueConstraint(
                fields=["referral_id"],
                condition=Q(referral_id__isnull=False),
                name="workcards_case_referral_unique",
            ),
        ]
        indexes = [
            models.Index(fields=["patient", "status"], name="workcards_case_patient_status"),
            models.Index(fields=["work_card", "status"], name="workcards_case_card_status"),
        ]

    def __str__(self) -> str:
        return f"{self.patient_id} #{self.exercise_no} ({self.status})"


class CaseToComplete(Case):
    """The approvals screen of the dashboard: open cases whose steps are all approved."""

    class Meta:
        proxy = True
        verbose_name = _("case to complete")
        verbose_name_plural = _("cases to complete")


class StepRecord(BaseModel):
    """One step of a case, copied from its step template when the case opened. ``student`` is
    the student who submitted it: it stays theirs after a transfer (BR-09)."""

    case = models.ForeignKey(
        Case, verbose_name=_("case"), on_delete=models.PROTECT, related_name="steps"
    )
    template = _ref("academics.StepTemplate", _("step template"))
    order = models.PositiveSmallIntegerField(_("step number"))
    name_ar = models.CharField(_("name (Arabic)"), max_length=200)
    name_en = models.CharField(_("name (English)"), max_length=200, blank=True)
    grading_scheme = _ref("academics.GradingScheme", _("grading scheme"))
    photo_required = models.BooleanField(_("photo required"), default=False)
    xray_required = models.BooleanField(_("X-ray required"), default=False)
    status = models.CharField(
        _("status"), max_length=10, choices=STEP_STATUS_CHOICES, default=StepStatus.PENDING.value
    )
    student = _user(_("student"), null=True)
    note = models.TextField(_("note"), blank=True)
    submitted_at = models.DateTimeField(_("submitted at"), null=True, blank=True)
    supervisor = _user(_("supervisor"), null=True)
    grade_value = models.DecimalField(
        _("grade"), max_digits=6, decimal_places=2, null=True, blank=True
    )
    grade_code = models.CharField(_("grade code"), max_length=20, blank=True)
    comment = models.TextField(_("supervisor's comment"), blank=True)
    approved_at = models.DateTimeField(_("approved at"), null=True, blank=True)
    returned_at = models.DateTimeField(_("returned at"), null=True, blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("step")
        verbose_name_plural = _("steps")
        ordering = ["case_id", "order"]
        constraints = [
            models.UniqueConstraint(fields=["case", "order"], name="workcards_step_order_unique"),
        ]
        indexes = [models.Index(fields=["status", "case"], name="workcards_step_status_case")]

    def __str__(self) -> str:
        return f"{self.order}. {in_language(self.name_ar, self.name_en)}"


class SubmittedStep(StepRecord):
    """The approvals screen of the dashboard: steps waiting for a supervisor."""

    class Meta:
        proxy = True
        verbose_name = _("step to approve")
        verbose_name_plural = _("steps to approve")
