"""Maintenance query services: reads that depend on the user apply the scope (design section 8).

Who reads what:

- technicians, the system administrator and management: every clinic, chair, round and
  ticket (management read-only, on the dashboard);
- a supervisor: the clinics they work in (``AcademicsFacade.supervisor_clinic_ids``), their
  tickets, and the tickets they reported;
- nobody else. Outside the scope is 404.

Nothing here carries patient data.
"""

from collections.abc import Sequence

from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.maintenance.domain import roles

from .dtos import (
    UNRESOLVED,
    ChairHistoryDTO,
    ChairRowDTO,
    ClinicStatusDTO,
    RoundDTO,
    TicketDTO,
    TicketEventDTO,
    TicketStatus,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    RoundRepository,
    SetupFacade,
    TicketRepository,
)


class MaintenanceQueries:
    def __init__(
        self,
        rounds: RoundRepository,
        tickets: TicketRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
    ) -> None:
        self._rounds = rounds
        self._tickets = tickets
        self._setup = setup
        self._academics = academics

    def clinic_scope(self, actor: Actor) -> frozenset[int] | None:
        """The clinics whose chairs and tickets the actor reads; ``None`` for all."""
        if actor.role in roles.SEE_ALL:
            return None
        if actor.role == roles.SUPERVISOR:
            return self._academics.supervisor_clinic_ids(actor.user_id)
        raise AccessDeniedError()

    def _in_scope(self, actor: Actor, ticket: TicketDTO) -> bool:
        scope = self.clinic_scope(actor)
        return scope is None or ticket.clinic_id in scope or ticket.opened_by_id == actor.user_id

    # --- Clinics --------------------------------------------------------------------------

    def clinics(self, actor: Actor) -> Sequence[ClinicStatusDTO]:
        """MT-02, DB-14: each clinic with its chairs in and out of service and its open
        tickets (the oldest one's time), by clinic number."""
        scope = self.clinic_scope(actor)
        open_by_clinic: dict[int, list[TicketDTO]] = {}
        for ticket in self._tickets.open_tickets(None):
            open_by_clinic.setdefault(ticket.clinic_id, []).append(ticket)
        found = []
        for clinic in self._setup.list_clinics():
            if scope is not None and clinic.id not in scope:
                continue
            chairs = self._setup.list_chairs(clinic.id)
            in_service = sum(1 for chair in chairs if chair.in_service)
            tickets = open_by_clinic.get(clinic.id, [])
            found.append(
                ClinicStatusDTO(
                    id=clinic.id,
                    number=clinic.number,
                    name_ar=clinic.name_ar,
                    name_en=clinic.name_en,
                    in_service=in_service,
                    out_of_service=len(chairs) - in_service,
                    open_tickets=len(tickets),
                    oldest_open_at=min((t.opened_at for t in tickets), default=None),
                )
            )
        return found

    def chairs(self, actor: Actor, clinic_id: int) -> Sequence[ChairRowDTO]:
        """DB-14: the clinic's chairs by number, each with its status and open tickets. A
        clinic outside the scope is not found."""
        scope = self.clinic_scope(actor)
        if scope is not None and clinic_id not in scope:
            raise NotFoundError()
        tickets: dict[int, list[TicketDTO]] = {}
        for ticket in self._tickets.open_tickets(clinic_id):
            tickets.setdefault(ticket.chair_id, []).append(ticket)
        return [
            ChairRowDTO(
                id=chair.id,
                number=chair.number,
                display_name=chair.display_name,
                in_service=chair.in_service,
                status_reason="" if chair.in_service else chair.status_reason,
                status_since=None if chair.in_service else chair.status_since,
                open_tickets=tuple(tickets.get(chair.id, ())),
            )
            for chair in self._setup.list_chairs(clinic_id)
        ]

    # --- Tickets --------------------------------------------------------------------------

    def tickets(
        self,
        actor: Actor,
        *,
        status: TicketStatus | None = None,
        unresolved: bool = False,
        clinic_id: int | None = None,
        chair_id: int | None = None,
    ) -> Sequence[TicketDTO]:
        """Tickets in scope (MT-02, MT-05): the ones not resolved first, oldest first (by
        age), then the resolved ones, newest first."""
        scope = self.clinic_scope(actor)
        if status is not None:
            statuses = [TicketStatus(status)]
        elif unresolved:
            statuses = sorted(UNRESOLVED)
        else:
            statuses = None
        clinic_ids = None if scope is None else sorted(scope)
        opened_by = None if scope is None else actor.user_id
        found = self._tickets.find(
            clinic_ids=clinic_ids, statuses=statuses, chair_id=chair_id, opened_by_id=opened_by
        )
        if clinic_id is not None:
            found = [t for t in found if t.clinic_id == clinic_id]
        open_ = [t for t in found if t.is_open]
        closed = sorted(
            (t for t in found if not t.is_open),
            key=lambda t: (t.resolved_at or t.opened_at, t.id),
            reverse=True,
        )
        return [*open_, *closed]

    def ticket(self, actor: Actor, ticket_id: int) -> TicketDTO:
        ticket = self._tickets.get(ticket_id)
        if ticket is None or not self._in_scope(actor, ticket):
            raise NotFoundError()
        return ticket

    def events(self, actor: Actor, ticket_id: int) -> Sequence[TicketEventDTO]:
        return tuple(self._tickets.events(self.ticket(actor, ticket_id).id))

    def can_read_ticket(self, actor: Actor, ticket_id: int) -> bool:
        """Media asks before it signs a fault photo's link."""
        try:
            self.ticket(actor, ticket_id)
        except (NotFoundError, AccessDeniedError):
            return False
        return True

    # --- Rounds and chairs ----------------------------------------------------------------

    def round(self, actor: Actor, round_id: int) -> RoundDTO:
        scope = self.clinic_scope(actor)
        found = self._rounds.get(round_id)
        if found is None or (scope is not None and found.clinic_id not in scope):
            raise NotFoundError()
        return found

    def chair_history(self, actor: Actor, chair_id: int) -> ChairHistoryDTO:
        """MT-08: the chair's rounds and tickets, newest first. A chair outside the scope is
        not found."""
        scope = self.clinic_scope(actor)
        chair = self._setup.get_chair(chair_id)
        if scope is not None and chair.clinic_id not in scope:
            raise NotFoundError()
        tickets = sorted(
            self._tickets.find(chair_id=chair.id), key=lambda t: (t.opened_at, t.id), reverse=True
        )
        return ChairHistoryDTO(
            chair_id=chair.id,
            clinic_id=chair.clinic_id,
            checks=tuple(self._rounds.checks_of_chair(chair.id)),
            tickets=tuple((t, tuple(self._tickets.events(t.id))) for t in tickets),
            in_service=chair.in_service,
        )


class DisplayNames:
    """Names the dashboard shows next to ids: clinics, chairs, checklist items and fault
    categories (setup facade), users (accounts facade). One per page: it remembers what it
    read."""

    def __init__(self, setup: SetupFacade, accounts: AccountsFacade) -> None:
        self._setup = setup
        self._accounts = accounts
        self._cache: dict[tuple, object] = {}

    def _remember(self, key: tuple, read):
        if key not in self._cache:
            try:
                self._cache[key] = read()
            except NotFoundError:
                self._cache[key] = str(key[-1])
        return self._cache[key]

    @staticmethod
    def _pick(arabic: bool, ar: str, en: str) -> str:
        return ar if arabic or not en else en

    def clinic(self, clinic_id: int, *, arabic: bool) -> str:
        def read():
            clinic = self._setup.get_clinic(clinic_id)
            return f"{clinic.number} — {self._pick(arabic, clinic.name_ar, clinic.name_en)}"

        return self._remember(("clinic", arabic, clinic_id), read)

    def chair(self, chair_id: int) -> str:
        return self._remember(
            ("chair", chair_id), lambda: self._setup.get_chair(chair_id).display_name
        )

    def category(self, category_id: int, *, arabic: bool) -> str:
        def read():
            category = self._setup.get_fault_category(category_id)
            return self._pick(arabic, category.name_ar, category.name_en)

        return self._remember(("category", arabic, category_id), read)

    def item(self, item_id: int | None, *, arabic: bool) -> str:
        if item_id is None:
            return "-"
        items = self._remember(
            ("items",), lambda: {i.id: i for i in self._setup.list_checklist_items()}
        )
        item = items.get(item_id)
        return self._pick(arabic, item.name_ar, item.name_en) if item else str(item_id)

    def user(self, user_id: int | None, *, arabic: bool) -> str:
        if user_id is None:
            return ""

        def read():
            user = self._accounts.get_user(user_id)
            return self._pick(arabic, user.full_name_ar, user.full_name_en)

        return self._remember(("user", arabic, user_id), read)

    def clinics(self, *, arabic: bool) -> list[tuple[int, str]]:
        return [
            (c.id, f"{c.number} — {self._pick(arabic, c.name_ar, c.name_en)}")
            for c in self._setup.list_clinics()
        ]

    def categories(self, *, arabic: bool) -> list[tuple[int, str, bool]]:
        """(id, name, blocks the chair) of every fault category, in order."""
        return [
            (c.id, self._pick(arabic, c.name_ar, c.name_en), c.blocks_chair)
            for c in self._setup.list_fault_categories()
        ]

    def chairs_of(self, clinic_ids, *, arabic: bool) -> list[tuple[int, str]]:
        """(chair id, "clinic — chair") of the clinics' chairs, for the fault report form."""
        found = []
        for clinic_id in clinic_ids:
            clinic = self.clinic(clinic_id, arabic=arabic)
            found += [
                (chair.id, f"{clinic} — {chair.display_name}")
                for chair in self._setup.list_chairs(clinic_id)
            ]
        return found
