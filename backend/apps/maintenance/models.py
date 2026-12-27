"""Maintenance persistence (design section 6), part of the persistence adapter: services never
import this file.

Clinics, chairs, checklist items, fault categories and users belong to other modules: the tables
refer to them by name only, and the repositories never read into them. A ticket keeps its
clinic and whether its category blocked the chair when it was opened, so lists and BR-12 need
no other module's table. Rows are never deleted; every table keeps a full history.
"""

from django.conf import settings
from django.db import models
from django.db.models import Q
from django.utils.translation import gettext_lazy as _

from apps.core.infrastructure.history import track_history
from apps.core.models import BaseModel
from apps.maintenance.domain.values import RoundKind, TicketStatus

KIND_CHOICES = [
    (RoundKind.MORNING.value, _("Morning")),
    (RoundKind.AFTERNOON.value, _("Afternoon")),
]

STATUS_CHOICES = [
    (TicketStatus.OPEN.value, _("Open")),
    (TicketStatus.IN_PROGRESS.value, _("In progress")),
    (TicketStatus.EXTERNAL_REPAIR.value, _("External repair")),
    (TicketStatus.RESOLVED.value, _("Resolved")),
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


def _ref(model: str, verbose_name, *, null: bool = False):
    return models.ForeignKey(
        model,
        verbose_name=verbose_name,
        on_delete=models.PROTECT,
        null=null,
        blank=null,
        related_name="+",
    )


class Round(BaseModel):
    """A technician's morning or afternoon round of one clinic (MT-03). One per clinic, kind
    and day (BR-11)."""

    clinic = _ref("setup.Clinic", _("clinic"))
    day = models.DateField(_("date"))
    kind = models.CharField(_("round"), max_length=10, choices=KIND_CHOICES)
    by = _user(_("technician"))
    submitted_at = models.DateTimeField(_("submitted at"))
    # Kept, not computed: the hours in the settings may change later.
    late = models.BooleanField(_("late"), default=False)

    history = track_history()

    class Meta:
        verbose_name = _("round")
        verbose_name_plural = _("rounds")
        ordering = ["-day", "kind", "clinic_id"]
        constraints = [
            models.UniqueConstraint(
                fields=["clinic", "day", "kind"],
                condition=Q(is_active=True),
                name="maintenance_one_round_per_kind_and_day",
            ),
        ]

    def __str__(self) -> str:
        return f"{self.day} {self.kind}"


class ChairCheck(BaseModel):
    """One chair checked against one checklist item in a round (no item when the checklist is
    empty). A failed check has a note and opens a ticket (MT-04)."""

    round = models.ForeignKey(
        Round, verbose_name=_("round"), on_delete=models.PROTECT, related_name="checks"
    )
    chair = _ref("setup.Chair", _("chair"))
    item = _ref("setup.ChecklistItem", _("checklist item"), null=True)
    ok = models.BooleanField(_("OK"), default=True)
    note = models.TextField(_("note"), blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("chair check")
        verbose_name_plural = _("chair checks")
        ordering = ["round_id", "chair_id", "item_id", "id"]
        constraints = [
            models.UniqueConstraint(
                fields=["round", "chair", "item"],
                condition=Q(is_active=True),
                name="maintenance_check_once",
                nulls_distinct=False,
            ),
        ]
        indexes = [models.Index(fields=["chair", "round"], name="maintenance_check_chair")]

    def __str__(self) -> str:
        return f"{self.round_id}: {self.chair_id} {'OK' if self.ok else '✗'}"


class Ticket(BaseModel):
    """A fault on a chair (MT-05): open → in progress → (external repair) → resolved."""

    clinic = _ref("setup.Clinic", _("clinic"))
    chair = _ref("setup.Chair", _("chair"))
    category = _ref("setup.FaultCategory", _("fault category"))
    blocks_chair = models.BooleanField(_("blocks the chair"), default=False)
    status = models.CharField(
        _("status"), max_length=20, choices=STATUS_CHOICES, default=TicketStatus.OPEN.value
    )
    is_external = models.BooleanField(_("external repair"), default=False)
    description = models.TextField(_("description"))
    opened_by = _user(_("reported by"), null=True)
    opened_at = models.DateTimeField(_("opened at"))
    chair_check = models.ForeignKey(
        ChairCheck,
        verbose_name=_("chair check"),
        on_delete=models.PROTECT,
        null=True,
        blank=True,
        related_name="tickets",
    )
    resolved_by = _user(_("fixed by"), null=True)
    resolution = models.TextField(_("repair note"), blank=True)
    resolved_at = models.DateTimeField(_("resolved at"), null=True, blank=True)

    history = track_history()

    class Meta:
        verbose_name = _("ticket")
        verbose_name_plural = _("tickets")
        ordering = ["opened_at", "id"]
        indexes = [
            models.Index(fields=["status", "chair"], name="maintenance_ticket_status"),
            models.Index(fields=["clinic", "status"], name="maintenance_ticket_clinic"),
        ]

    def __str__(self) -> str:
        return f"#{self.pk} ({self.status})"


class TicketEvent(BaseModel):
    """One move of a ticket, with who made it and their note. Written once, never changed."""

    ticket = models.ForeignKey(
        Ticket, verbose_name=_("ticket"), on_delete=models.PROTECT, related_name="events"
    )
    from_status = models.CharField(_("from"), max_length=20, choices=STATUS_CHOICES, blank=True)
    to_status = models.CharField(_("to"), max_length=20, choices=STATUS_CHOICES)
    by = _user(_("by"), null=True)
    note = models.TextField(_("note"), blank=True)
    at = models.DateTimeField(_("time"))

    class Meta:
        verbose_name = _("ticket event")
        verbose_name_plural = _("ticket events")
        ordering = ["at", "id"]

    def __str__(self) -> str:
        return f"#{self.ticket_id} {self.from_status or '-'} → {self.to_status}"
