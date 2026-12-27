"""What the maintenance module gives other modules (P0.5 contract, P1.9). Frozen dataclasses
only.

Tickets and rounds hold no patient data (technicians see no patients, design section 8).
"""

from dataclasses import dataclass
from datetime import date, datetime

from apps.maintenance.domain.values import UNRESOLVED, RoundKind, TicketStatus

__all__ = [
    "UNRESOLVED",
    "ChairCheckDTO",
    "ChairHistoryDTO",
    "ChairRowDTO",
    "ClinicStatusDTO",
    "RoundDTO",
    "RoundKind",
    "TicketDTO",
    "TicketEventDTO",
    "TicketStatus",
]


@dataclass(frozen=True, slots=True)
class ChairCheckDTO:
    """One chair checked against one checklist item (``item_id`` is ``None`` when the
    checklist is empty). A failed check has a note and the ticket it opened."""

    id: int
    round_id: int
    chair_id: int
    item_id: int | None
    ok: bool
    note: str = ""
    ticket_id: int | None = None


@dataclass(frozen=True, slots=True)
class RoundDTO:
    id: int
    clinic_id: int
    day: date
    kind: RoundKind
    by_id: int
    submitted_at: datetime
    failed_checks: int = 0
    late: bool = False  # sent after the hours of its kind, as they were then
    # P1.9: every check of the round (with ``RoundRepository.get``) and the tickets it opened.
    checks: tuple[ChairCheckDTO, ...] = ()
    ticket_ids: tuple[int, ...] = ()


@dataclass(frozen=True, slots=True)
class TicketDTO:
    id: int
    clinic_id: int
    chair_id: int
    category_id: int
    status: TicketStatus
    is_external: bool
    opened_at: datetime
    opened_by_id: int | None = None
    resolved_by_id: int | None = None
    resolved_at: datetime | None = None
    # P1.9
    blocks_chair: bool = False
    description: str = ""
    resolution: str = ""
    chair_check_id: int | None = None
    round_id: int | None = None

    @property
    def is_open(self) -> bool:
        """Not resolved yet."""
        return self.status in UNRESOLVED

    def age_days(self, now: datetime) -> int:
        """Whole days since it was opened, until it was resolved (MT-02)."""
        end = self.resolved_at or now
        return max((end - self.opened_at).days, 0)


@dataclass(frozen=True, slots=True)
class TicketEventDTO:
    """One move of a ticket: opened (``from_status`` ``None``), started, sent outside,
    resolved; who did it, when, with their note."""

    id: int
    ticket_id: int
    from_status: TicketStatus | None
    to_status: TicketStatus
    by_id: int | None
    note: str
    at: datetime


@dataclass(frozen=True, slots=True)
class ClinicStatusDTO:
    """A clinic on the technician's home and the chair status board (MT-02, DB-14)."""

    id: int
    number: str
    name_ar: str
    name_en: str
    in_service: int
    out_of_service: int
    open_tickets: int
    oldest_open_at: datetime | None = None


@dataclass(frozen=True, slots=True)
class ChairRowDTO:
    """A chair on the chair status board (DB-14): its status, why, and its open tickets."""

    id: int
    number: int
    display_name: str
    in_service: bool
    status_reason: str = ""
    status_since: datetime | None = None
    open_tickets: tuple[TicketDTO, ...] = ()


@dataclass(frozen=True, slots=True)
class ChairHistoryDTO:
    """A chair's past (MT-08): the rounds it was checked in, newest first, and its tickets,
    newest first, with their moves."""

    chair_id: int
    clinic_id: int
    checks: tuple[tuple[RoundDTO, tuple[ChairCheckDTO, ...]], ...]
    tickets: tuple[tuple[TicketDTO, tuple[TicketEventDTO, ...]], ...]
    in_service: bool = True
