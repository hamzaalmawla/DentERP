"""Referrals persistence (design section 6), part of the persistence adapter: services never
import this file.

Patients, diagnoses, plan items, clinics and users belong to other modules: the tables refer to
them by name only, and the repository never reads into them. ``ReferralItem.is_open`` copies
whether its referral is open, so the database keeps BR-04 (a plan item in one open referral)
with a partial unique index. Rows are never deleted; every table keeps a full history.
"""

from django.conf import settings
from django.db import models
from django.db.models import Q
from django.utils.translation import gettext_lazy as _

from apps.core.infrastructure.history import track_history
from apps.core.models import BaseModel
from apps.referrals.domain.values import ReferralStatus

STATUS_CHOICES = [
    (ReferralStatus.SENT.value, _("Sent")),
    (ReferralStatus.ACCEPTED.value, _("Accepted")),
    (ReferralStatus.REJECTED.value, _("Rejected")),
    (ReferralStatus.ASSIGNED.value, _("Assigned")),
    (ReferralStatus.IN_TREATMENT.value, _("In treatment")),
    (ReferralStatus.COMPLETED.value, _("Completed")),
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


class Referral(BaseModel):
    """Plan items of one approved diagnosis sent to a treatment clinic (SV-05)."""

    patient = _ref("patients.Patient", _("patient"))
    diagnosis = _ref("diagnosis.Diagnosis", _("diagnosis"))
    from_clinic = _ref("setup.Clinic", _("from clinic"))
    to_clinic = _ref("setup.Clinic", _("to clinic"))
    referred_by = _user(_("referred by"))
    procedure = models.CharField(_("procedure"), max_length=200, blank=True)
    note = models.TextField(_("note"), blank=True)
    status = models.CharField(
        _("status"), max_length=12, choices=STATUS_CHOICES, default=ReferralStatus.SENT.value
    )
    sent_at = models.DateTimeField(_("sent at"))
    accepted_by = _user(_("accepted by"), null=True)
    accepted_at = models.DateTimeField(_("accepted at"), null=True, blank=True)
    assigned_student = _user(_("assigned student"), null=True)
    assigned_at = models.DateTimeField(_("assigned at"), null=True, blank=True)
    reject_reason = models.TextField(_("reason for rejection"), blank=True)
    rejected_at = models.DateTimeField(_("rejected at"), null=True, blank=True)
    completed_at = models.DateTimeField(_("completed at"), null=True, blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("referral")
        verbose_name_plural = _("referrals")
        ordering = ["-sent_at", "-id"]
        indexes = [
            models.Index(fields=["to_clinic", "status"], name="referrals_to_clinic_status"),
            models.Index(fields=["from_clinic", "status"], name="referrals_from_clinic_status"),
        ]

    def __str__(self) -> str:
        return f"{self.pk} ({self.status})"


class ReferralItem(BaseModel):
    """A plan item in a referral. ``is_open``: the referral is open (BR-04)."""

    referral = models.ForeignKey(
        Referral, verbose_name=_("referral"), on_delete=models.PROTECT, related_name="items"
    )
    plan_item = _ref("diagnosis.PlanItem", _("plan item"))
    is_open = models.BooleanField(_("open"), default=True)

    history = track_history()

    class Meta:
        verbose_name = _("referred plan item")
        verbose_name_plural = _("referred plan items")
        ordering = ["referral_id", "id"]
        constraints = [
            models.UniqueConstraint(
                fields=["plan_item"],
                condition=Q(is_open=True, is_active=True),
                name="referrals_item_one_open",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.referral_id}: {self.plan_item_id}"
