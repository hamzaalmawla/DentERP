"""Scheduling persistence (design section 6), part of the persistence adapter:
services never import this file.

P1.5b: chair occupancies and live chair board grants. P1.8: the distribution (chair
assignments) and attendance, in migration 0002.
"""

from django.conf import settings
from django.db import models
from django.db.models import Q
from django.utils import timezone
from django.utils.translation import gettext_lazy as _

from apps.core.models import BaseModel
from apps.scheduling.domain.values import OccupancyEndReason

END_REASON_CHOICES = [
    (OccupancyEndReason.FREED.value, _("Freed by the supervisor")),
    (OccupancyEndReason.SESSION_END.value, _("Session ended")),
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


class ChairOccupancy(BaseModel):
    """Students seated at a chair by a supervisor during a session (SV-15, BR-15). Open while
    ``freed_at`` is empty; one open occupancy per chair."""

    chair = _ref("setup.Chair", _("chair"))
    clinic = _ref("setup.Clinic", _("clinic"))
    date = models.DateField(_("date"))
    session = _ref("setup.Session", _("session"))
    ends_at = models.DateTimeField(_("session ends at"))
    seated_by = _user(_("seated by"))
    seated_at = models.DateTimeField(_("seated at"), default=timezone.now)
    freed_by = _user(_("freed by"), null=True)
    freed_at = models.DateTimeField(_("freed at"), null=True, blank=True)
    end_reason = models.CharField(
        _("end reason"), max_length=20, choices=END_REASON_CHOICES, blank=True
    )

    class Meta:
        verbose_name = _("chair occupancy")
        verbose_name_plural = _("chair occupancies")
        ordering = ["-seated_at", "-id"]
        constraints = [
            models.UniqueConstraint(
                fields=["chair"],
                condition=Q(freed_at__isnull=True),
                name="scheduling_one_open_occupancy_per_chair",
            ),
        ]
        indexes = [
            models.Index(fields=["clinic", "date"], name="scheduling_occupancy_day_idx"),
            models.Index(
                fields=["ends_at"],
                condition=Q(freed_at__isnull=True),
                name="scheduling_occupancy_open_idx",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.chair} {self.date}"


class OccupancyStudent(BaseModel):
    occupancy = models.ForeignKey(
        ChairOccupancy,
        verbose_name=_("occupancy"),
        on_delete=models.PROTECT,
        related_name="students",
    )
    student = _user(_("student"))

    class Meta:
        verbose_name = _("seated student")
        verbose_name_plural = _("seated students")
        constraints = [
            models.UniqueConstraint(
                fields=["occupancy", "student"], name="scheduling_occupancy_student_unique"
            ),
        ]

    def __str__(self) -> str:
        return str(self.student_id)


class ChairBoardAccess(BaseModel):
    """The dean's grant of the live chair board to a user (DB-24); removed by deactivating
    the row."""

    user = _user(_("user"))
    granted_by = _user(_("granted by"))
    granted_at = models.DateTimeField(_("granted at"), default=timezone.now)

    class Meta:
        verbose_name = _("board access")
        verbose_name_plural = _("board access")
        ordering = ["-granted_at", "-id"]
        constraints = [
            models.UniqueConstraint(
                fields=["user"],
                condition=Q(is_active=True),
                name="scheduling_one_active_board_access",
            ),
        ]

    def __str__(self) -> str:
        return str(self.user)


class ChairAssignment(BaseModel):
    """A student planned on a chair for one session of one day, for a course (DB-12, F7).
    Removed from the plan by deactivating the row; one active row per student, date and
    session. ``clinic`` is the chair's clinic, kept so a clinic's day is one indexed read."""

    clinic = _ref("setup.Clinic", _("clinic"))
    chair = _ref("setup.Chair", _("chair"))
    date = models.DateField(_("date"))
    session = _ref("setup.Session", _("session"))
    course = _ref("academics.Course", _("course"))
    student = _user(_("student"))

    class Meta:
        verbose_name = _("chair assignment")
        verbose_name_plural = _("chair assignments")
        ordering = ["date", "session__order", "chair__number", "pk"]
        constraints = [
            models.UniqueConstraint(
                fields=["date", "session", "student"],
                condition=Q(is_active=True),
                name="scheduling_student_once_per_session",
            ),
        ]
        indexes = [
            models.Index(fields=["clinic", "date"], name="scheduling_plan_day_idx"),
            models.Index(fields=["chair", "date"], name="scheduling_plan_chair_idx"),
            models.Index(fields=["student", "date"], name="scheduling_plan_student_idx"),
        ]

    def __str__(self) -> str:
        return f"{self.date} {self.chair} {self.student_id}"


class Attendance(BaseModel):
    """Whether the student of an assignment came (SV-11, US-21): marked by the supervisor, or
    present when the supervisor seats a planned student (BR-15)."""

    chair_assignment = models.OneToOneField(
        ChairAssignment,
        verbose_name=_("chair assignment"),
        on_delete=models.PROTECT,
        related_name="attendance",
    )
    present = models.BooleanField(_("present"))
    marked_by = _user(_("marked by"))
    marked_at = models.DateTimeField(_("marked at"), default=timezone.now)

    class Meta:
        verbose_name = _("attendance")
        verbose_name_plural = _("attendance")

    def __str__(self) -> str:
        return f"{self.chair_assignment_id}: {self.present}"
