"""Media persistence (design section 6), part of the persistence adapter: services never
import this file.

The record a file belongs to is kept as ``owner_kind`` + ``owner_id`` rather than one foreign
key per table: diagnoses, steps, cases and tickets belong to other modules, some not built yet,
and media never reads into them (P1.5, docs/decisions.md). The file itself is in the private
bucket under a random name (``file``, ``thumbnail``); nothing about the patient is in the name.
"""

from django.conf import settings
from django.db import models
from django.db.models import Q
from django.utils.translation import gettext_lazy as _

from apps.core.models import BaseModel
from apps.media.domain.values import MediaKind, OwnerKind

KIND_CHOICES = [(MediaKind.PHOTO.value, _("Photo")), (MediaKind.XRAY.value, _("X-ray"))]
OWNER_CHOICES = [
    (OwnerKind.DIAGNOSIS.value, _("Diagnosis")),
    (OwnerKind.CASE.value, _("Case")),
    (OwnerKind.STEP.value, _("Step")),
    (OwnerKind.TICKET.value, _("Maintenance ticket")),
]


class MediaFile(BaseModel):
    """A photo or X-ray (ST-11, SYS-06)."""

    kind = models.CharField(_("kind"), max_length=10, choices=KIND_CHOICES)
    uploaded_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        verbose_name=_("uploaded by"),
        on_delete=models.PROTECT,
        related_name="+",
    )
    patient = models.ForeignKey(
        "patients.Patient",
        verbose_name=_("patient"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
    )
    owner_kind = models.CharField(
        _("attached to"), max_length=10, choices=OWNER_CHOICES, blank=True
    )
    owner_id = models.PositiveBigIntegerField(_("record id"), null=True, blank=True)
    taken_at = models.DateTimeField(_("taken at"), null=True, blank=True)
    file = models.CharField(_("file"), max_length=255)
    thumbnail = models.CharField(_("thumbnail"), max_length=255, blank=True)
    content_type = models.CharField(_("content type"), max_length=20)
    size = models.PositiveIntegerField(_("size (bytes)"))
    width = models.PositiveIntegerField(_("width"))
    height = models.PositiveIntegerField(_("height"))
    idempotency_key = models.CharField(_("idempotency key"), max_length=100)
    # Marked for teaching collections; not used in Release 1 (design section 6).
    is_teaching = models.BooleanField(_("for teaching"), default=False)

    class Meta:
        verbose_name = _("photo or X-ray")
        verbose_name_plural = _("photos and X-rays")
        ordering = ["created_at", "id"]
        constraints = [
            # A retry of the same upload by the same user is the same file (ST-11).
            models.UniqueConstraint(
                fields=["uploaded_by", "idempotency_key"], name="media_one_file_per_key"
            ),
            models.CheckConstraint(
                condition=(Q(owner_kind="") & Q(owner_id__isnull=True))
                | (~Q(owner_kind="") & Q(owner_id__isnull=False)),
                name="media_owner_kind_and_id_together",
            ),
        ]
        indexes = [
            models.Index(fields=["owner_kind", "owner_id"], name="media_owner_idx"),
        ]

    def __str__(self) -> str:
        return f"{self.get_kind_display()} {self.pk}"
