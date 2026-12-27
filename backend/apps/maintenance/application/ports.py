"""Ports of the maintenance module. Adapters: ``infrastructure/``; fakes: ``testing/stores.py``.

Repository ports return DTOs. Other modules are reached through their facades only.
"""

from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from datetime import date, datetime
from typing import Any, Protocol, runtime_checkable

from apps.academics.application.facade import AcademicsFacade
from apps.accounts.application.facade import AccountsFacade
from apps.core.application.ports import AuditLogger, Clock, Notifier, UnitOfWork
from apps.media.application.facade import MediaFacade
from apps.setup.application.facade import SetupFacade

from .dtos import ChairCheckDTO, RoundDTO, RoundKind, TicketDTO, TicketEventDTO, TicketStatus

__all__ = [
    "TICKET_FIELDS",
    "AcademicsFacade",  # supervisor scope (a supervisor reports faults in their clinics)
    "AccountsFacade",  # the technicians to notify
    "AuditLogger",
    "Clock",
    "MediaFacade",  # fault and repair photos
    "NewCheck",
    "Notifier",
    "RoundRepository",
    "SetupFacade",  # chairs, checklist, fault categories, chair status
    "TicketRepository",
    "UnitOfWork",
]

# The values ``TicketRepository.create`` / ``update`` store.
TICKET_FIELDS = (
    "clinic_id",
    "chair_id",
    "category_id",
    "blocks_chair",
    "status",
    "is_external",
    "description",
    "opened_by_id",
    "opened_at",
    "chair_check_id",
    "resolved_by_id",
    "resolution",
    "resolved_at",
)


@dataclass(frozen=True, slots=True)
class NewCheck:
    """A check to store with its round."""

    chair_id: int
    item_id: int | None
    ok: bool
    note: str = ""


@runtime_checkable
class RoundRepository(Protocol):
    """Rounds with their checks. Only active rows are read."""

    def find(self, clinic_id: int, day: date, kind: RoundKind) -> RoundDTO | None:
        """BR-11: one round per clinic, kind and day."""
        ...

    def get(self, round_id: int) -> RoundDTO | None:
        """The round with its checks (``checks``) and the tickets they opened."""
        ...

    def on_day(self, clinic_id: int, day: date) -> Sequence[RoundDTO]:
        """The clinic's rounds of the day, morning first, with their checks (P1.11: the
        chair status report F6/F18 reads each chair's result)."""
        ...

    def create(
        self,
        *,
        clinic_id: int,
        day: date,
        kind: RoundKind,
        by_id: int,
        submitted_at: datetime,
        late: bool,
        checks: Sequence[NewCheck],
    ) -> RoundDTO:
        """The round and its checks in one go, returned with them. ``round_exists`` (409) when
        the clinic already has this round of the day (the database checks it too)."""
        ...

    def get_check(self, check_id: int, *, for_update: bool = False) -> ChairCheckDTO | None: ...

    def update_check(self, check_id: int, *, ok: bool, note: str) -> ChairCheckDTO: ...

    def checks_of_chair(
        self, chair_id: int
    ) -> Sequence[tuple[RoundDTO, tuple[ChairCheckDTO, ...]]]:
        """The rounds the chair was checked in, newest first, with its checks in each."""
        ...


@runtime_checkable
class TicketRepository(Protocol):
    """Tickets with their events. Only active rows are read."""

    def get(self, ticket_id: int, *, for_update: bool = False) -> TicketDTO | None: ...

    def create(self, values: Mapping[str, Any]) -> TicketDTO:
        """``TICKET_FIELDS``."""
        ...

    def update(self, ticket_id: int, values: Mapping[str, Any]) -> TicketDTO:
        """``TICKET_FIELDS``."""
        ...

    def add_event(
        self,
        ticket_id: int,
        *,
        from_status: TicketStatus | None,
        to_status: TicketStatus,
        by_id: int | None,
        note: str,
        at: datetime,
    ) -> TicketEventDTO: ...

    def events(self, ticket_id: int) -> Sequence[TicketEventDTO]:
        """Oldest first."""
        ...

    def find(
        self,
        *,
        clinic_ids: Sequence[int] | None = None,
        statuses: Sequence[TicketStatus] | None = None,
        chair_id: int | None = None,
        opened_by_id: int | None = None,
    ) -> Sequence[TicketDTO]:
        """Tickets matching the filters given, oldest first. With both ``clinic_ids`` and
        ``opened_by_id``, a ticket of one of the clinics or opened by the user."""
        ...

    def open_tickets(self, clinic_id: int | None) -> Sequence[TicketDTO]:
        """Tickets not resolved, oldest first, in one clinic or in all."""
        ...

    def open_blocking(self, chair_ids: Sequence[int]) -> Sequence[TicketDTO]:
        """BR-12: tickets not resolved, in a blocking category, on these chairs, oldest
        first. A chair goes back into service only when none is left."""
        ...

    def opened_on(self, clinic_id: int, day: date) -> Sequence[TicketDTO]:
        """P1.11: tickets of the clinic opened on the day (the current time zone), oldest
        first."""
        ...
