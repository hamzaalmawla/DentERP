"""The ticket state machine and the rules of rounds and tickets (design section 9).

::

    open ──start──▶ in_progress ──external──▶ external_repair
                         │                          │
                         └──────────resolve─────────┴──▶ resolved

BR-11: one round per clinic, kind and day; after submission only the super admin changes it.
BR-12: a failed check opens a ticket; a ticket in a blocking category takes the chair out of
service until no blocking ticket is left on it.
"""

from collections.abc import Iterable
from datetime import datetime, time
from enum import StrEnum
from zoneinfo import ZoneInfo

from apps.core.domain.errors import ConflictError, DomainError
from apps.core.domain.i18n import _

from .values import TicketStatus

NOTE_MAX = 2000

# The hours in the settings are Damascus time.
CLINIC_TIME_ZONE = ZoneInfo("Asia/Damascus")


class Action(StrEnum):
    START = "start"
    EXTERNAL = "external"
    RESOLVE = "resolve"


TRANSITIONS: dict[Action, tuple[frozenset[TicketStatus], TicketStatus]] = {
    Action.START: (frozenset({TicketStatus.OPEN}), TicketStatus.IN_PROGRESS),
    Action.EXTERNAL: (frozenset({TicketStatus.IN_PROGRESS}), TicketStatus.EXTERNAL_REPAIR),
    Action.RESOLVE: (
        frozenset({TicketStatus.IN_PROGRESS, TicketStatus.EXTERNAL_REPAIR}),
        TicketStatus.RESOLVED,
    ),
}

_REFUSED = {
    Action.START: _("Only an open ticket can be started."),
    Action.EXTERNAL: _("Only a ticket in progress can be sent for external repair."),
    Action.RESOLVE: _("Start work on the ticket before resolving it."),
}


def transition(action: Action, current: TicketStatus) -> TicketStatus:
    """The ticket's status after ``action``; a move its status does not allow is a 409
    ``ticket_status``."""
    status = TicketStatus(current)
    allowed_from, target = TRANSITIONS[action]
    if status not in allowed_from:
        raise ConflictError(
            "ticket_status", _REFUSED[action], {"status": status.value, "action": action.value}
        )
    return target


def clean_note(text: str | None, *, field: str, required: bool, message: str = "") -> str:
    """The note without outer spaces; ``note_required`` when it is required and empty,
    ``text_too_long`` past ``NOTE_MAX``."""
    note = (text or "").strip()
    if required and not note:
        raise DomainError("note_required", message or _("Write a note."), {"field": field})
    if len(note) > NOTE_MAX:
        raise DomainError(
            "text_too_long", _("The text is too long."), {"field": field, "limit": NOTE_MAX}
        )
    return note


def check_round_free(existing_round_id: int | None) -> None:
    """BR-11: a second round for the same clinic, kind and day is refused."""
    if existing_round_id is not None:
        raise ConflictError(
            "round_exists",
            _("This round was already submitted for the clinic today."),
            {"round_id": existing_round_id},
        )


def round_is_late(submitted_at: datetime, end: time | None) -> bool:
    """MT-03: the round was sent after the last minute of its hours (clinic time). It is
    accepted all the same."""
    if end is None:
        return False
    moment = submitted_at.astimezone(CLINIC_TIME_ZONE).time()
    return moment.replace(second=0, microsecond=0) > end


def check_unique_checks(keys: Iterable[tuple[int, int | None]]) -> None:
    """A chair is checked against each checklist item once in a round."""
    seen: set[tuple[int, int | None]] = set()
    for key in keys:
        if key in seen:
            raise DomainError(
                "check_twice",
                _("A chair was checked twice against the same item."),
                {"field": "checks", "chair_id": key[0], "item_id": key[1]},
            )
        seen.add(key)


def chair_may_return(blocking_ticket_ids: Iterable[int]) -> None:
    """BR-12: a chair with an open blocking ticket stays out of service."""
    ids = sorted(blocking_ticket_ids)
    if ids:
        raise ConflictError(
            "chair_has_blocking_ticket",
            _("The chair has an open fault that keeps it out of service."),
            {"ticket_ids": ids},
        )
