"""In-memory adapters of the maintenance repository ports, for this module's service tests, with
the same rules as the ORM adapters (``infrastructure.repositories``): one round per clinic,
kind and day; a failed check's ticket is found from the check.

    rounds, tickets = InMemoryRoundStore(), InMemoryTicketStore()
    rounds.tickets = tickets
"""

import itertools
from collections.abc import Mapping, Sequence
from dataclasses import replace
from datetime import date, datetime
from typing import Any

from django.utils.timezone import localdate

from apps.core.domain.errors import ConflictError
from apps.core.domain.i18n import _
from apps.maintenance.application.dtos import (
    UNRESOLVED,
    ChairCheckDTO,
    RoundDTO,
    RoundKind,
    TicketDTO,
    TicketEventDTO,
    TicketStatus,
)
from apps.maintenance.application.ports import TICKET_FIELDS, NewCheck


class InMemoryTicketStore:
    def __init__(self) -> None:
        self.rows: dict[int, TicketDTO] = {}
        self.event_rows: list[TicketEventDTO] = []
        self.check_rounds: dict[int, int] = {}  # check id → round id, set by the round store
        self._ids = itertools.count(1)
        self._event_ids = itertools.count(1)

    def _with_round(self, ticket: TicketDTO) -> TicketDTO:
        return replace(ticket, round_id=self.check_rounds.get(ticket.chair_check_id))

    def get(self, ticket_id: int, *, for_update: bool = False) -> TicketDTO | None:
        return self.rows.get(ticket_id)

    def create(self, values: Mapping[str, Any]) -> TicketDTO:
        fields = {k: values[k] for k in TICKET_FIELDS if k in values}
        fields["status"] = TicketStatus(fields["status"])
        ticket = self._with_round(TicketDTO(id=next(self._ids), **fields))
        self.rows[ticket.id] = ticket
        return ticket

    def update(self, ticket_id: int, values: Mapping[str, Any]) -> TicketDTO:
        fields = {k: values[k] for k in TICKET_FIELDS if k in values}
        if "status" in fields:
            fields["status"] = TicketStatus(fields["status"])
        self.rows[ticket_id] = replace(self.rows[ticket_id], **fields)
        return self.rows[ticket_id]

    def add_event(
        self,
        ticket_id: int,
        *,
        from_status: TicketStatus | None,
        to_status: TicketStatus,
        by_id: int | None,
        note: str,
        at: datetime,
    ) -> TicketEventDTO:
        event = TicketEventDTO(
            next(self._event_ids),
            ticket_id,
            TicketStatus(from_status) if from_status else None,
            TicketStatus(to_status),
            by_id,
            note,
            at,
        )
        self.event_rows.append(event)
        return event

    def events(self, ticket_id: int) -> Sequence[TicketEventDTO]:
        return [e for e in self.event_rows if e.ticket_id == ticket_id]

    def _sorted(self, rows) -> list[TicketDTO]:
        return sorted(rows, key=lambda t: (t.opened_at, t.id))

    def find(
        self,
        *,
        clinic_ids: Sequence[int] | None = None,
        statuses: Sequence[TicketStatus] | None = None,
        chair_id: int | None = None,
        opened_by_id: int | None = None,
    ) -> Sequence[TicketDTO]:
        def scope(t: TicketDTO) -> bool:
            if clinic_ids is not None and opened_by_id is not None:
                return t.clinic_id in clinic_ids or t.opened_by_id == opened_by_id
            if clinic_ids is not None:
                return t.clinic_id in clinic_ids
            if opened_by_id is not None:
                return t.opened_by_id == opened_by_id
            return True

        return self._sorted(
            t
            for t in self.rows.values()
            if scope(t)
            and (statuses is None or t.status in statuses)
            and (chair_id is None or t.chair_id == chair_id)
        )

    def open_tickets(self, clinic_id: int | None) -> Sequence[TicketDTO]:
        return self._sorted(
            t
            for t in self.rows.values()
            if t.status in UNRESOLVED and clinic_id in (None, t.clinic_id)
        )

    def open_blocking(self, chair_ids: Sequence[int]) -> Sequence[TicketDTO]:
        return self._sorted(
            t
            for t in self.rows.values()
            if t.status in UNRESOLVED and t.blocks_chair and t.chair_id in chair_ids
        )

    def opened_on(self, clinic_id: int, day: date) -> Sequence[TicketDTO]:
        return self._sorted(
            t
            for t in self.rows.values()
            if t.clinic_id == clinic_id and localdate(t.opened_at) == day
        )


class InMemoryRoundStore:
    def __init__(self, tickets: InMemoryTicketStore | None = None) -> None:
        self.rows: dict[int, RoundDTO] = {}
        self.check_rows: dict[int, ChairCheckDTO] = {}
        self.tickets = tickets or InMemoryTicketStore()
        self._ids = itertools.count(1)
        self._check_ids = itertools.count(1)

    def _check(self, check: ChairCheckDTO) -> ChairCheckDTO:
        ticket = next(
            (t.id for t in self.tickets.rows.values() if t.chair_check_id == check.id), None
        )
        return replace(check, ticket_id=ticket)

    def _checks_of(self, round_id: int) -> tuple[ChairCheckDTO, ...]:
        return tuple(
            self._check(c)
            for c in sorted(
                (c for c in self.check_rows.values() if c.round_id == round_id),
                key=lambda c: (c.chair_id, c.item_id or 0, c.id),
            )
        )

    def _plain(self, round_: RoundDTO) -> RoundDTO:
        failed = sum(1 for c in self.check_rows.values() if c.round_id == round_.id and not c.ok)
        return replace(round_, failed_checks=failed, checks=(), ticket_ids=())

    def find(self, clinic_id: int, day: date, kind: RoundKind) -> RoundDTO | None:
        return next(
            (
                self._plain(r)
                for r in self.rows.values()
                if (r.clinic_id, r.day, r.kind) == (clinic_id, day, kind)
            ),
            None,
        )

    def get(self, round_id: int) -> RoundDTO | None:
        round_ = self.rows.get(round_id)
        if round_ is None:
            return None
        checks = self._checks_of(round_id)
        return replace(
            self._plain(round_),
            checks=checks,
            ticket_ids=tuple(c.ticket_id for c in checks if c.ticket_id is not None),
        )

    def on_day(self, clinic_id: int, day: date) -> Sequence[RoundDTO]:
        return sorted(
            (
                self.get(r.id)
                for r in self.rows.values()
                if (r.clinic_id, r.day) == (clinic_id, day)
            ),
            key=lambda r: (r.kind != RoundKind.MORNING, r.id),
        )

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
        if self.find(clinic_id, day, kind) is not None:
            raise ConflictError(
                "round_exists", _("This round was already submitted for the clinic today.")
            )
        round_ = RoundDTO(
            next(self._ids), clinic_id, day, RoundKind(kind), by_id, submitted_at, late=late
        )
        self.rows[round_.id] = round_
        for c in checks:
            check = ChairCheckDTO(
                next(self._check_ids), round_.id, c.chair_id, c.item_id, c.ok, c.note
            )
            self.check_rows[check.id] = check
            self.tickets.check_rounds[check.id] = round_.id
        return self.get(round_.id)

    def get_check(self, check_id: int, *, for_update: bool = False) -> ChairCheckDTO | None:
        check = self.check_rows.get(check_id)
        return self._check(check) if check else None

    def update_check(self, check_id: int, *, ok: bool, note: str) -> ChairCheckDTO:
        self.check_rows[check_id] = replace(self.check_rows[check_id], ok=ok, note=note)
        return self.get_check(check_id)

    def checks_of_chair(
        self, chair_id: int
    ) -> Sequence[tuple[RoundDTO, tuple[ChairCheckDTO, ...]]]:
        found = []
        for round_ in sorted(
            self.rows.values(), key=lambda r: (r.day, r.submitted_at, r.id), reverse=True
        ):
            checks = tuple(c for c in self._checks_of(round_.id) if c.chair_id == chair_id)
            if checks:
                found.append((self._plain(round_), checks))
        return found
