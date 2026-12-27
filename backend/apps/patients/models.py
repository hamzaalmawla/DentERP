"""Patients persistence (design section 6), part of the persistence adapter: services never
import this file.

Clinics belong to setup and users to accounts: the tables refer to them by name only. Rows are
never deleted (``is_active``). A patient's details keep a full history (DB-11).

Search (DB-10) reads the normalized name and phone (``domain.patient``) through trigram GIN
indexes (``pg_trgm``), so a part of a name, a phone or a file number is found quickly; the
national ID uses its unique index.
"""

from django.conf import settings
from django.contrib.postgres.indexes import GinIndex
from django.db import models
from django.db.models import Q
from django.utils import timezone
from django.utils.translation import gettext_lazy as _

from apps.core.infrastructure.history import track_history
from apps.core.models import BaseModel
from apps.patients.domain.values import AssignmentPurpose, QueueStatus, Sex

SEX_CHOICES = [(Sex.MALE.value, _("Male")), (Sex.FEMALE.value, _("Female"))]
PURPOSE_CHOICES = [
    (AssignmentPurpose.DIAGNOSIS.value, _("Diagnosis")),
    (AssignmentPurpose.TREATMENT.value, _("Treatment")),
]
QUEUE_STATUS_CHOICES = [
    (QueueStatus.WAITING.value, _("Waiting")),
    (QueueStatus.ASSIGNED.value, _("Assigned")),
    (QueueStatus.DONE.value, _("Done")),
    (QueueStatus.CANCELLED.value, _("Cancelled")),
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


class FileNumberCounter(BaseModel):
    """The last file number given in a year. Locked (``select_for_update``) while a patient is
    registered, so numbers have no gaps and no duplicates."""

    year = models.PositiveIntegerField(_("year"), unique=True)
    last_number = models.PositiveIntegerField(_("last number"), default=0)

    class Meta:
        verbose_name = _("file number counter")
        verbose_name_plural = _("file number counters")

    def __str__(self) -> str:
        return f"{self.year}: {self.last_number}"


class Patient(BaseModel):
    file_no = models.CharField(_("file number"), max_length=16, unique=True, editable=False)
    full_name = models.CharField(_("full name"), max_length=150)
    # NULL when not given, so the partial unique index ignores it.
    national_id = models.CharField(_("national ID"), max_length=20, null=True, blank=True)  # noqa: DJ001
    date_of_birth = models.DateField(_("date of birth"), null=True, blank=True)
    sex = models.CharField(_("sex"), max_length=10, choices=SEX_CHOICES)
    job = models.CharField(_("job"), max_length=100, blank=True)
    phone = models.CharField(_("phone"), max_length=30, blank=True)
    address = models.CharField(_("address"), max_length=255, blank=True)
    name_normalized = models.CharField(max_length=150, editable=False, default="")
    phone_normalized = models.CharField(max_length=30, editable=False, default="")

    history = track_history(excluded_fields=["name_normalized", "phone_normalized"])

    class Meta:
        verbose_name = _("patient")
        verbose_name_plural = _("patients")
        ordering = ["-created_at", "-id"]
        constraints = [
            models.UniqueConstraint(
                fields=["national_id"],
                condition=Q(national_id__isnull=False),
                name="patients_patient_national_id_unique",
            ),
        ]
        indexes = [
            GinIndex(
                fields=["name_normalized"],
                opclasses=["gin_trgm_ops"],
                name="patients_name_trgm",
            ),
            GinIndex(
                fields=["phone_normalized"],
                opclasses=["gin_trgm_ops"],
                name="patients_phone_trgm",
            ),
            GinIndex(fields=["file_no"], opclasses=["gin_trgm_ops"], name="patients_file_no_trgm"),
            models.Index(
                fields=["name_normalized", "phone_normalized"], name="patients_name_phone"
            ),
            models.Index(fields=["created_at"], name="patients_created_at"),
        ]

    def __str__(self) -> str:
        return f"{self.file_no} — {self.full_name}"


class DiagnosisQueueEntry(BaseModel):
    patient = models.ForeignKey(
        Patient, verbose_name=_("patient"), on_delete=models.PROTECT, related_name="queue_entries"
    )
    clinic = models.ForeignKey(
        "setup.Clinic", verbose_name=_("clinic"), on_delete=models.PROTECT, related_name="+"
    )
    status = models.CharField(
        _("status"), max_length=10, choices=QUEUE_STATUS_CHOICES, default=QueueStatus.WAITING.value
    )
    sent_at = models.DateTimeField(_("sent at"), default=timezone.now)
    assigned_student = _user(_("student"), null=True)
    assigned_by = _user(_("assigned by"), null=True)
    assigned_at = models.DateTimeField(_("assigned at"), null=True, blank=True)
    # A patient who left before being seen (DB-20).
    cancel_reason = models.CharField(_("cancellation reason"), max_length=500, blank=True)
    cancelled_by = _user(_("cancelled by"), null=True)
    cancelled_at = models.DateTimeField(_("cancelled at"), null=True, blank=True)

    class Meta:
        verbose_name = _("diagnosis queue entry")
        verbose_name_plural = _("diagnosis queue")
        ordering = ["sent_at", "id"]
        constraints = [
            models.UniqueConstraint(
                fields=["patient"],
                condition=Q(status=QueueStatus.WAITING.value, is_active=True),
                name="patients_one_waiting_entry",
            ),
        ]
        indexes = [models.Index(fields=["clinic", "status", "sent_at"], name="patients_queue_idx")]

    def __str__(self) -> str:
        return f"{self.patient} @ {self.clinic_id}"


class PatientAssignment(BaseModel):
    """A student's access to a patient (BR-03). ``active`` ends with a transfer or when the
    work is done; ``is_active`` is the soft delete every table has."""

    patient = models.ForeignKey(
        Patient, verbose_name=_("patient"), on_delete=models.PROTECT, related_name="assignments"
    )
    student = _user(_("student"))
    purpose = models.CharField(_("purpose"), max_length=10, choices=PURPOSE_CHOICES)
    case_id = models.PositiveIntegerField(_("case"), null=True, blank=True)  # workcards.Case
    active = models.BooleanField(_("current"), default=True)
    started_at = models.DateTimeField(_("started at"), default=timezone.now)
    ended_at = models.DateTimeField(_("ended at"), null=True, blank=True)

    class Meta:
        verbose_name = _("patient assignment")
        verbose_name_plural = _("patient assignments")
        ordering = ["-started_at", "-id"]
        constraints = [
            models.UniqueConstraint(
                fields=["patient", "student", "purpose", "case_id"],
                condition=Q(active=True, is_active=True),
                nulls_distinct=False,
                name="patients_one_active_assignment",
            ),
        ]
        indexes = [models.Index(fields=["student", "active"], name="patients_assign_student")]

    def __str__(self) -> str:
        return f"{self.patient_id} → {self.student_id} ({self.purpose})"


class PatientTransfer(BaseModel):
    patient = models.ForeignKey(
        Patient, verbose_name=_("patient"), on_delete=models.PROTECT, related_name="transfers"
    )
    from_student = _user(_("from student"))
    to_student = _user(_("to student"))
    reason = models.CharField(_("reason"), max_length=500)
    by = _user(_("by"))
    at = models.DateTimeField(_("time"), default=timezone.now)
    moved_case_ids = models.JSONField(_("moved cases"), default=list, blank=True)

    class Meta:
        verbose_name = _("patient transfer")
        verbose_name_plural = _("patient transfers")
        ordering = ["-at", "-id"]

    def __str__(self) -> str:
        return f"{self.patient_id}: {self.from_student_id} → {self.to_student_id}"
