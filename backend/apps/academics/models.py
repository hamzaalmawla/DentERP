"""Academics persistence (design section 6), part of the persistence adapter: services never
import this file.

Every row is soft-deleted (``is_active``). Unique values are unique across all rows, deactivated
ones included, so a deactivated row can always be activated again. Terms, departments, clinics
and case types belong to setup and users to accounts: the tables refer to them by name only.
"""

from django.conf import settings
from django.core.serializers.json import DjangoJSONEncoder
from django.db import models
from django.db.models import Q
from django.utils.translation import gettext_lazy as _

from apps.academics.domain.values import CourseType, GradingType
from apps.core.models import BaseModel
from apps.core.names import in_language

COURSE_TYPE_CHOICES = [
    (CourseType.CLINICAL.value, _("Clinical")),
    (CourseType.LAB.value, _("Lab")),
]
GRADING_TYPE_CHOICES = [
    (GradingType.NUMERIC.value, _("Numeric score")),
    (GradingType.CODE.value, _("Code list")),
    (GradingType.PASS_FAIL.value, _("Pass / fail")),
]


def _name_ar():
    return models.CharField(_("name (Arabic)"), max_length=150)


def _name_en():
    return models.CharField(_("name (English)"), max_length=150)


def _course(related_name: str):
    return models.ForeignKey(
        "Course", verbose_name=_("course"), on_delete=models.PROTECT, related_name=related_name
    )


def _outside(to: str, verbose_name, *, null: bool = False):
    """A reference to another module's table, by name."""
    return models.ForeignKey(
        to,
        verbose_name=verbose_name,
        on_delete=models.PROTECT,
        null=null,
        blank=null,
        related_name="+",
    )


class GradingScheme(BaseModel):
    name_ar = _name_ar()
    name_en = _name_en()
    type = models.CharField(_("type"), max_length=20, choices=GRADING_TYPE_CHOICES)
    min_value = models.DecimalField(
        _("lowest score"), max_digits=8, decimal_places=2, null=True, blank=True
    )
    max_value = models.DecimalField(
        _("highest score"), max_digits=8, decimal_places=2, null=True, blank=True
    )
    codes = models.JSONField(_("codes"), default=list, blank=True, encoder=DjangoJSONEncoder)

    class Meta:
        verbose_name = _("grading scheme")
        verbose_name_plural = _("grading schemes")
        ordering = ["name_ar", "id"]
        constraints = [
            models.CheckConstraint(
                condition=Q(min_value__isnull=True)
                | Q(max_value__isnull=True)
                | Q(max_value__gt=models.F("min_value")),
                name="academics_grading_scheme_range",
            ),
        ]

    def __str__(self) -> str:
        return in_language(self.name_ar, self.name_en)


class Course(BaseModel):
    code = models.CharField(_("code"), max_length=30)
    name_ar = _name_ar()
    name_en = _name_en()
    type = models.CharField(_("type"), max_length=20, choices=COURSE_TYPE_CHOICES)
    department = _outside("setup.Department", _("department"))
    term = _outside("setup.Term", _("term"))
    students_per_chair = models.PositiveSmallIntegerField(_("students per chair"), default=1)
    any_step_order = models.BooleanField(_("steps in any order"), default=False)

    class Meta:
        verbose_name = _("course")
        verbose_name_plural = _("courses")
        ordering = ["code", "id"]
        constraints = [
            models.UniqueConstraint(fields=["term", "code"], name="academics_course_code_unique"),
            models.CheckConstraint(
                condition=Q(students_per_chair__gte=1, students_per_chair__lte=3),
                name="academics_course_students_per_chair",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.code} — {in_language(self.name_ar, self.name_en)}"


class CourseClinic(BaseModel):
    """A clinic the course runs in (BR-05: students are assigned there)."""

    course = _course("course_clinics")
    clinic = _outside("setup.Clinic", _("clinic"))

    class Meta:
        verbose_name = _("course clinic")
        verbose_name_plural = _("clinics")
        ordering = ["course_id", "clinic_id"]
        constraints = [
            models.UniqueConstraint(
                fields=["course", "clinic"], name="academics_course_clinic_unique"
            ),
        ]

    def __str__(self) -> str:
        return str(self.clinic)


class CaseRequirement(BaseModel):
    course = _course("case_requirements")
    case_type = _outside("setup.CaseType", _("case type"))
    required_count = models.PositiveSmallIntegerField(_("number required"))

    class Meta:
        verbose_name = _("case requirement")
        verbose_name_plural = _("case requirements")
        ordering = ["course_id", "case_type_id"]
        constraints = [
            models.UniqueConstraint(
                fields=["course", "case_type"], name="academics_case_requirement_unique"
            ),
        ]

    def __str__(self) -> str:
        return f"{self.case_type}: {self.required_count}"


class StepTemplate(BaseModel):
    """A step every new case of the course gets (``case_type`` empty) or only the cases of one
    case type, in ``order``."""

    course = _course("step_templates")
    case_type = _outside("setup.CaseType", _("case type"), null=True)
    order = models.PositiveSmallIntegerField(_("step number"))
    name_ar = _name_ar()
    name_en = _name_en()
    grading_scheme = models.ForeignKey(
        GradingScheme,
        verbose_name=_("grading scheme"),
        on_delete=models.PROTECT,
        related_name="step_templates",
    )
    photo_required = models.BooleanField(_("photo required"), default=False)
    xray_required = models.BooleanField(_("X-ray required"), default=False)

    class Meta:
        verbose_name = _("step template")
        verbose_name_plural = _("step templates")
        ordering = ["course_id", "order", "case_type_id"]
        constraints = [
            models.UniqueConstraint(
                fields=["course", "case_type", "order"],
                name="academics_step_template_order_unique",
                nulls_distinct=False,
            ),
        ]

    def __str__(self) -> str:
        return f"{self.order}. {in_language(self.name_ar, self.name_en)}"


class Enrollment(BaseModel):
    """A student taking a course in a term (usually imported from Excel)."""

    student = _outside(settings.AUTH_USER_MODEL, _("student"))
    course = _course("enrollments")
    term = _outside("setup.Term", _("term"))

    class Meta:
        verbose_name = _("enrollment")
        verbose_name_plural = _("enrollments")
        ordering = ["course_id", "student_id"]
        indexes = [models.Index(fields=["term", "course"], name="academics_enrol_term_course")]
        constraints = [
            models.UniqueConstraint(
                fields=["student", "course", "term"], name="academics_enrollment_unique"
            ),
        ]

    def __str__(self) -> str:
        return f"{self.student} — {self.course.code}"


class SupervisorScope(BaseModel):
    """A supervisor's course, clinic, or both (design section 8, BR-07)."""

    supervisor = _outside(settings.AUTH_USER_MODEL, _("supervisor"))
    course = models.ForeignKey(
        Course,
        verbose_name=_("course"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="supervisor_scopes",
    )
    clinic = _outside("setup.Clinic", _("clinic"), null=True)

    class Meta:
        verbose_name = _("supervisor scope")
        verbose_name_plural = _("supervisors")
        ordering = ["supervisor_id", "id"]
        constraints = [
            models.CheckConstraint(
                condition=Q(course__isnull=False) | Q(clinic__isnull=False),
                name="academics_scope_course_or_clinic",
            ),
            models.UniqueConstraint(
                fields=["supervisor", "course", "clinic"],
                name="academics_supervisor_scope_unique",
                nulls_distinct=False,
            ),
        ]

    def __str__(self) -> str:
        return str(self.supervisor)


class StudentImport(BaseModel):
    """One student import running in the worker (US-03). ``waiting`` holds the sheet rows still
    to import and is emptied as they are; ``results`` has one entry per row done. Passwords are
    never stored: ``password_key`` and the server's secret derive them, until the key is
    emptied (docs/decisions.md, 2026-12-27)."""

    RUNNING = "running"
    STATUS_CHOICES = [
        (RUNNING, _("Running")),
        ("done", _("Done")),
        ("failed", _("Stopped by an error")),
    ]

    status = models.CharField(_("status"), max_length=20, choices=STATUS_CHOICES, default=RUNNING)
    total = models.PositiveIntegerField(_("rows"))
    waiting = models.JSONField(_("rows waiting"), default=list, encoder=DjangoJSONEncoder)
    results = models.JSONField(_("results"), default=list, encoder=DjangoJSONEncoder)
    password_key = models.CharField(_("password key"), max_length=64, blank=True, editable=False)

    class Meta:
        verbose_name = _("student import")
        verbose_name_plural = _("student imports")
        ordering = ["-id"]
        constraints = [
            models.UniqueConstraint(
                fields=["status"],
                condition=Q(status="running", is_active=True),
                name="academics_one_running_student_import",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.pk} ({self.status})"
