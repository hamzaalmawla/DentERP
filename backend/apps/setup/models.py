"""Setup persistence (design section 6), part of the persistence adapter: services never
import this file.

Every row is soft-deleted (``is_active``), so a deactivated clinic, chair or list item stays
on the records that used it. Unique values are unique across all rows, deactivated ones
included.
"""

from django.conf import settings
from django.core.serializers.json import DjangoJSONEncoder
from django.db import models
from django.db.models import Q
from django.db.models.functions import Length
from django.utils import timezone
from django.utils.translation import gettext_lazy as _

from apps.core.models import BaseModel
from apps.core.names import in_language
from apps.setup.domain.values import (
    AnswerType,
    CaseKind,
    ChairStatus,
    ClinicType,
    IndexKind,
    SoftTissueArea,
    Surface,
)

CLINIC_TYPE_CHOICES = [
    (ClinicType.DIAGNOSIS.value, _("Diagnosis")),
    (ClinicType.TREATMENT.value, _("Treatment")),
    (ClinicType.LAB.value, _("Lab")),
]
CHAIR_STATUS_CHOICES = [
    (ChairStatus.IN_SERVICE.value, _("In service")),
    (ChairStatus.OUT_OF_SERVICE.value, _("Out of service")),
]
CASE_KIND_CHOICES = [
    (CaseKind.CLINICAL.value, _("Clinical")),
    (CaseKind.LAB.value, _("Lab")),
]
ANSWER_TYPE_CHOICES = [
    (AnswerType.YES_NO.value, _("Yes / no")),
    (AnswerType.YES_NO_DETAILS.value, _("Yes / no with details")),
    (AnswerType.TEXT.value, _("Text")),
]
INDEX_KIND_CHOICES = [
    (IndexKind.CALCULUS.value, _("Calculus")),
    (IndexKind.PLAQUE.value, _("Plaque")),
]
SURFACE_CHOICES = [
    (Surface.BUCCAL.value, _("Buccal")),
    (Surface.LINGUAL.value, _("Lingual")),
]
SOFT_TISSUE_AREA_CHOICES = [
    (SoftTissueArea.LIPS.value, _("Lips")),
    (SoftTissueArea.CHEEKS.value, _("Cheeks")),
    (SoftTissueArea.GUMS.value, _("Gums")),
    (SoftTissueArea.TONGUE.value, _("Tongue")),
    (SoftTissueArea.FLOOR.value, _("Floor of the mouth")),
    (SoftTissueArea.HARD_PALATE.value, _("Hard palate")),
    (SoftTissueArea.SOFT_PALATE.value, _("Soft palate")),
    (SoftTissueArea.THROAT.value, _("Throat and tonsils")),
    (SoftTissueArea.OTHER.value, _("Not on the model")),
]


def _name_ar():
    return models.CharField(_("name (Arabic)"), max_length=150)


def _name_en():
    return models.CharField(_("name (English)"), max_length=150)


def _order():
    return models.PositiveSmallIntegerField(_("order"), default=0, db_index=True)


class Term(BaseModel):
    name = models.CharField(_("name"), max_length=100)
    start_date = models.DateField(_("start date"))
    end_date = models.DateField(_("end date"))
    is_current = models.BooleanField(_("current term"), default=False)

    class Meta:
        verbose_name = _("term")
        verbose_name_plural = _("terms")
        ordering = ["-start_date", "-id"]
        constraints = [
            models.UniqueConstraint(
                fields=["is_current"],
                condition=Q(is_current=True),
                name="setup_term_one_current",
            ),
            models.CheckConstraint(
                condition=Q(end_date__gt=models.F("start_date")),
                name="setup_term_ends_after_start",
            ),
        ]

    def __str__(self) -> str:
        return self.name


class Department(BaseModel):
    name_ar = _name_ar()
    name_en = _name_en()
    head = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        verbose_name=_("head of department"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
    )

    class Meta:
        verbose_name = _("department")
        verbose_name_plural = _("departments")
        ordering = ["name_ar", "id"]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class Clinic(BaseModel):
    number = models.CharField(_("number"), max_length=10, unique=True)
    name_ar = _name_ar()
    name_en = _name_en()
    building = models.CharField(_("building"), max_length=100, blank=True)
    floor = models.CharField(_("floor"), max_length=30, blank=True)
    type = models.CharField(_("type"), max_length=20, choices=CLINIC_TYPE_CHOICES)
    department = models.ForeignKey(
        Department,
        verbose_name=_("department"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="clinics",
    )
    # The floor plan (P1.5b, DB-23): a grid of rows x columns, one chair per cell.
    layout_rows = models.PositiveSmallIntegerField(_("floor plan rows"), default=2)
    layout_cols = models.PositiveSmallIntegerField(_("floor plan columns"), default=6)
    # The X-ray sensor bridge on the clinic's PC (Nanopix Bridge): the clinic number typed in
    # its installer and its pairing code. Both empty when the clinic has no sensor.
    sensor_number = models.CharField(_("sensor bridge number"), max_length=40, blank=True)
    sensor_pairing_code = models.CharField(
        _("sensor bridge pairing code"), max_length=40, blank=True
    )
    # The hash of the key the clinic's PC uploads its images with (domain/sensor_keys.py).
    sensor_upload_key_hash = models.CharField(
        _("sensor upload key (hash)"), max_length=64, blank=True, editable=False
    )

    class Meta:
        verbose_name = _("clinic")
        verbose_name_plural = _("clinics")
        ordering = [Length("number"), "number"]
        constraints = [
            models.UniqueConstraint(
                fields=["sensor_number"],
                condition=~Q(sensor_number=""),
                name="setup_clinic_sensor_number_unique",
            ),
            models.UniqueConstraint(
                fields=["sensor_upload_key_hash"],
                condition=~Q(sensor_upload_key_hash=""),
                name="setup_clinic_sensor_upload_key_unique",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.number} — {in_language(self.name_ar, self.name_en)}"


class Chair(BaseModel):
    clinic = models.ForeignKey(
        Clinic, verbose_name=_("clinic"), on_delete=models.PROTECT, related_name="chairs"
    )
    number = models.PositiveSmallIntegerField(_("number"))
    status = models.CharField(
        _("status"),
        max_length=20,
        choices=CHAIR_STATUS_CHOICES,
        default=ChairStatus.IN_SERVICE.value,
        db_index=True,
    )
    # P1.5b (DB-23): an optional name ("A3", "Endo 1") and the chair's cell on the floor plan
    # (1-based); a chair with no cell is shown in the first free cells.
    label = models.CharField(_("label"), max_length=20, blank=True, default="")
    layout_row = models.PositiveSmallIntegerField(_("floor plan row"), null=True, blank=True)
    layout_col = models.PositiveSmallIntegerField(_("floor plan column"), null=True, blank=True)

    class Meta:
        verbose_name = _("chair")
        verbose_name_plural = _("chairs")
        ordering = ["clinic_id", "number"]
        constraints = [
            models.UniqueConstraint(fields=["clinic", "number"], name="setup_chair_number_unique"),
            models.UniqueConstraint(
                fields=["clinic", "label"],
                condition=~Q(label=""),
                name="setup_chair_label_unique",
            ),
            models.UniqueConstraint(
                fields=["clinic", "layout_row", "layout_col"],
                condition=Q(layout_row__isnull=False, layout_col__isnull=False, is_active=True),
                name="setup_chair_cell_unique",
            ),
        ]

    def __str__(self) -> str:
        return _("Chair %(number)s") % {"number": self.number}


class ChairStatusChange(BaseModel):
    """One change of a chair's status, with the reason (MT-07). Written once, never changed."""

    chair = models.ForeignKey(
        Chair, verbose_name=_("chair"), on_delete=models.PROTECT, related_name="status_changes"
    )
    from_status = models.CharField(_("from"), max_length=20, choices=CHAIR_STATUS_CHOICES)
    to_status = models.CharField(_("to"), max_length=20, choices=CHAIR_STATUS_CHOICES)
    reason = models.TextField(_("reason"))
    by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        verbose_name=_("by"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="+",
    )
    at = models.DateTimeField(_("time"), default=timezone.now)

    class Meta:
        verbose_name = _("chair status change")
        verbose_name_plural = _("chair status history")
        ordering = ["at", "id"]
        indexes = [models.Index(fields=["chair", "at"], name="setup_chair_history_idx")]

    def __str__(self) -> str:
        return f"{self.chair} {self.from_status} → {self.to_status}"


class Session(BaseModel):
    """A session of the clinic day, for one clinic or for every clinic of a type."""

    clinic = models.ForeignKey(
        Clinic,
        verbose_name=_("clinic"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="sessions",
    )
    clinic_type = models.CharField(  # noqa: DJ001 (NULL when the session is a clinic's own)
        _("clinic type"), max_length=20, choices=CLINIC_TYPE_CHOICES, null=True, blank=True
    )
    name_ar = _name_ar()
    name_en = _name_en()
    start_time = models.TimeField(_("starts"))
    end_time = models.TimeField(_("ends"))
    order = _order()

    class Meta:
        verbose_name = _("session")
        verbose_name_plural = _("sessions")
        ordering = ["clinic_type", "clinic_id", "order", "id"]
        constraints = [
            models.CheckConstraint(
                condition=Q(clinic__isnull=True, clinic_type__isnull=False)
                | Q(clinic__isnull=False, clinic_type__isnull=True),
                name="setup_session_clinic_or_type",
            ),
            models.CheckConstraint(
                condition=Q(end_time__gt=models.F("start_time")),
                name="setup_session_ends_after_start",
            ),
        ]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class CaseType(BaseModel):
    name_ar = _name_ar()
    name_en = _name_en()
    kind = models.CharField(_("kind"), max_length=20, choices=CASE_KIND_CHOICES)
    order = _order()

    class Meta:
        verbose_name = _("case type")
        verbose_name_plural = _("case types")
        ordering = ["order", "id"]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class ToothCode(BaseModel):
    letter = models.CharField(_("letter"), max_length=1, unique=True)
    meaning_ar = models.CharField(_("meaning (Arabic)"), max_length=150)
    meaning_en = models.CharField(_("meaning (English)"), max_length=150)
    color = models.CharField(_("colour"), max_length=7)
    order = _order()

    class Meta:
        verbose_name = _("tooth code")
        verbose_name_plural = _("tooth codes")
        ordering = ["order", "id"]

    def __str__(self) -> str:
        return f"{self.letter} — {in_language(self.meaning_ar, self.meaning_en)}"


class MedicalHistoryItem(BaseModel):
    question_ar = models.CharField(_("question (Arabic)"), max_length=255)
    question_en = models.CharField(_("question (English)"), max_length=255)
    answer_type = models.CharField(_("answer type"), max_length=20, choices=ANSWER_TYPE_CHOICES)
    is_alert = models.BooleanField(
        _("alert"),
        default=False,
        help_text=_("A yes answer shows a red alert on every screen of the patient."),
    )
    order = _order()

    class Meta:
        verbose_name = _("medical history item")
        verbose_name_plural = _("medical history items")
        ordering = ["order", "id"]

    def __str__(self) -> str:
        return in_language(self.question_ar, self.question_en)


class SoftTissueSite(BaseModel):
    name_ar = _name_ar()
    name_en = _name_en()
    area = models.CharField(
        _("place on the 3D mouth"),
        max_length=20,
        choices=SOFT_TISSUE_AREA_CHOICES,
        default=SoftTissueArea.OTHER.value,
        help_text=_("The app turns the 3D mouth to this place."),
    )
    order = _order()

    class Meta:
        verbose_name = _("soft tissue site")
        verbose_name_plural = _("soft tissue sites")
        ordering = ["order", "id"]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class IndexDefinition(BaseModel):
    """One tooth surface scored for the calculus or plaque index on F1."""

    kind = models.CharField(_("index"), max_length=20, choices=INDEX_KIND_CHOICES)
    tooth = models.PositiveSmallIntegerField(_("tooth (FDI)"))
    surface = models.CharField(_("surface"), max_length=20, choices=SURFACE_CHOICES)
    min_score = models.PositiveSmallIntegerField(_("lowest score"), default=0)
    max_score = models.PositiveSmallIntegerField(_("highest score"), default=3)
    order = _order()

    class Meta:
        verbose_name = _("index definition")
        verbose_name_plural = _("index definitions")
        ordering = ["order", "id"]
        constraints = [
            models.UniqueConstraint(
                fields=["kind", "tooth", "surface"], name="setup_index_definition_unique"
            ),
            models.CheckConstraint(
                condition=Q(max_score__gt=models.F("min_score")),
                name="setup_index_score_range",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.get_kind_display()} {self.tooth} {self.get_surface_display()}"


class TreatmentType(BaseModel):
    """A treatment in a plan: referred to ``department``, it becomes a case of ``case_type``."""

    name_ar = _name_ar()
    name_en = _name_en()
    department = models.ForeignKey(
        Department,
        verbose_name=_("referred to department"),
        on_delete=models.PROTECT,
        related_name="treatment_types",
    )
    case_type = models.ForeignKey(
        CaseType,
        verbose_name=_("becomes case type"),
        on_delete=models.PROTECT,
        related_name="treatment_types",
    )
    order = _order()

    class Meta:
        verbose_name = _("treatment type")
        verbose_name_plural = _("treatment types")
        ordering = ["order", "id"]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class ChecklistItem(BaseModel):
    """An item of the chair round checklist (F6/F18)."""

    name_ar = _name_ar()
    name_en = _name_en()
    order = _order()

    class Meta:
        verbose_name = _("checklist item")
        verbose_name_plural = _("checklist items")
        ordering = ["order", "id"]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class FaultCategory(BaseModel):
    name_ar = _name_ar()
    name_en = _name_en()
    blocks_chair = models.BooleanField(
        _("takes the chair out of service"),
        default=False,
        help_text=_("A ticket in this category takes the chair out of service (BR-12)."),
    )
    order = _order()

    class Meta:
        verbose_name = _("fault category")
        verbose_name_plural = _("fault categories")
        ordering = ["order", "id"]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class SystemSetting(BaseModel):
    """One system setting (``domain.settings``), stored as JSON under its key."""

    key = models.CharField(_("key"), max_length=100, unique=True)
    value = models.JSONField(_("value"), null=True, blank=True, encoder=DjangoJSONEncoder)

    class Meta:
        verbose_name = _("system settings")
        verbose_name_plural = _("system settings")
        ordering = ["key"]

    def __str__(self) -> str:
        return self.key
