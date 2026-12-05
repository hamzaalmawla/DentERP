"""The maintenance module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never maintenance's models or repositories. Every function takes
and returns ids and DTOs.
"""

from collections.abc import Mapping, Sequence
from datetime import date
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.application.dtos import Actor

from .dtos import RoundDTO, TicketDTO

if TYPE_CHECKING:  # the ports and queries import other modules' facades
    from .ports import RoundRepository, TicketRepository
    from .queries import MaintenanceQueries


@runtime_checkable
class MaintenanceFacade(Protocol):
    def rounds_on(self, clinic_id: int, day: date) -> Sequence[RoundDTO]:
        """The clinic's morning and afternoon rounds of the day (F6/F18 report)."""
        ...

    def open_tickets(self, *, clinic_id: int | None = None) -> Sequence[TicketDTO]:
        """Tickets not yet resolved, oldest first; in one clinic or in all."""
        ...

    def can_read_ticket(self, actor: Actor, ticket_id: int) -> bool:
        """The ticket is in the actor's scope. Used by media for fault photos."""
        ...

    def blocking_tickets_of(self, chair_ids: Sequence[int]) -> Mapping[int, TicketDTO]:
        """P1.9: for each of the chairs that has one, its oldest open ticket in a blocking
        category (BR-12): why the chair is out of service, and since when. The live chair
        board shows it."""
        ...

    def tickets_opened_on(self, clinic_id: int, day: date) -> Sequence[TicketDTO]:
        """P1.11: the faults reported in the clinic on this day (clinic time zone), whatever
        their status now, oldest first (F6/F18 report)."""
        ...


class MaintenanceFacadeService:
    """The maintenance facade the container hands out (P1.9)."""

    def __init__(
        self,
        *,
        rounds: "RoundRepository",
        tickets: "TicketRepository",
        queries: "MaintenanceQueries",
    ) -> None:
        self._rounds = rounds
        self._tickets = tickets
        self._queries = queries

    def rounds_on(self, clinic_id: int, day: date) -> Sequence[RoundDTO]:
        return tuple(self._rounds.on_day(clinic_id, day))

    def open_tickets(self, *, clinic_id: int | None = None) -> Sequence[TicketDTO]:
        return tuple(self._tickets.open_tickets(clinic_id))

    def can_read_ticket(self, actor: Actor, ticket_id: int) -> bool:
        return self._queries.can_read_ticket(actor, ticket_id)

    def blocking_tickets_of(self, chair_ids: Sequence[int]) -> Mapping[int, TicketDTO]:
        found: dict[int, TicketDTO] = {}
        for ticket in self._tickets.open_blocking(list(chair_ids)):
            found.setdefault(ticket.chair_id, ticket)
        return found

    def tickets_opened_on(self, clinic_id: int, day: date) -> Sequence[TicketDTO]:
        return tuple(self._tickets.opened_on(clinic_id, day))
