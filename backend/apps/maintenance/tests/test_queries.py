"""Maintenance query services (P1.9): the scope of each role, clinics with chair counts, open
tickets by age, chair history."""

import pytest

from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.maintenance.application.dtos import TicketStatus
from apps.maintenance.application.services import ResolveTicketCommand

from .conftest import (
    ADMIN,
    BROKEN,
    CHAIR_A,
    CHAIR_B,
    ENDO,
    MANAGEMENT,
    OTHER,
    OTHER_CHAIR,
    OUTSIDE_SUPERVISOR,
    SCRATCH,
    STUDENT,
    SUPERVISOR,
    TECH,
    failed,
)


def test_clinics_with_chair_counts_and_open_tickets(fakes):
    first = fakes.open(category=BROKEN)
    fakes.clock.advance(days=2)
    fakes.open(chair=CHAIR_B, category=SCRATCH)

    clinics = {c.id: c for c in fakes.queries().clinics(TECH)}

    assert (clinics[ENDO].in_service, clinics[ENDO].out_of_service) == (1, 1)
    assert clinics[ENDO].open_tickets == 2
    assert clinics[ENDO].oldest_open_at == first.opened_at
    assert (clinics[OTHER].in_service, clinics[OTHER].open_tickets) == (1, 0)


def test_supervisor_sees_only_their_clinics(fakes):
    assert [c.id for c in fakes.queries().clinics(SUPERVISOR)] == [ENDO]
    with pytest.raises(AccessDeniedError):
        fakes.queries().clinics(STUDENT)


def test_tickets_unresolved_first_oldest_first(fakes):
    old = fakes.open(category=SCRATCH)
    fakes.clock.advance(hours=1)
    new = fakes.open(chair=CHAIR_B, category=SCRATCH)
    fakes.start_service().execute(TECH, old.id)
    fakes.resolve_service().execute(TECH, ResolveTicketCommand(old.id, "تم"))
    fakes.clock.advance(hours=1)
    newest = fakes.open(chair=OTHER_CHAIR, category=SCRATCH)

    found = fakes.queries().tickets(TECH)
    assert [t.id for t in found] == [new.id, newest.id, old.id]
    assert [t.id for t in fakes.queries().tickets(TECH, unresolved=True)] == [new.id, newest.id]
    assert [t.id for t in fakes.queries().tickets(TECH, status=TicketStatus.RESOLVED)] == [old.id]
    assert [t.id for t in fakes.queries().tickets(TECH, clinic_id=OTHER)] == [newest.id]
    assert [t.id for t in fakes.queries().tickets(TECH, chair_id=CHAIR_B)] == [new.id]


def test_supervisor_ticket_scope_404_outside(fakes):
    mine = fakes.open(category=SCRATCH)
    outside = fakes.open(chair=OTHER_CHAIR, category=SCRATCH)

    assert [t.id for t in fakes.queries().tickets(SUPERVISOR)] == [mine.id]
    assert fakes.queries().ticket(SUPERVISOR, mine.id).id == mine.id
    with pytest.raises(NotFoundError):
        fakes.queries().ticket(SUPERVISOR, outside.id)
    assert fakes.queries().ticket(OUTSIDE_SUPERVISOR, outside.id).id == outside.id
    assert fakes.queries().can_read_ticket(MANAGEMENT, outside.id)
    assert not fakes.queries().can_read_ticket(SUPERVISOR, outside.id)
    assert not fakes.queries().can_read_ticket(STUDENT, mine.id)


def test_a_supervisor_reads_the_tickets_they_reported(fakes):
    reported = fakes.open(actor=SUPERVISOR, category=SCRATCH)
    fakes.academics.scopes.pop(SUPERVISOR.user_id)

    assert [t.id for t in fakes.queries().tickets(SUPERVISOR)] == [reported.id]


def test_chair_history_rounds_and_tickets(fakes):
    fakes.submit([failed(chair=CHAIR_A)])
    ticket = fakes.open(category=BROKEN)
    fakes.start_service().execute(TECH, ticket.id)

    history = fakes.queries().chair_history(TECH, CHAIR_A)

    assert history.in_service is False
    [(round_, checks)] = history.checks
    assert {c.chair_id for c in checks} == {CHAIR_A}
    assert sum(1 for c in checks if not c.ok) == 1
    assert history.tickets[0][0].id == ticket.id
    assert [e.to_status for e in history.tickets[0][1]] == [
        TicketStatus.OPEN,
        TicketStatus.IN_PROGRESS,
    ]
    with pytest.raises(NotFoundError):
        fakes.queries().chair_history(OUTSIDE_SUPERVISOR, CHAIR_A)
    assert fakes.queries().chair_history(ADMIN, CHAIR_B).checks[0][0].id == round_.id


def test_board_chairs_with_status_and_open_tickets(fakes):
    ticket = fakes.open(category=BROKEN)

    rows = fakes.queries().chairs(MANAGEMENT, ENDO)

    assert [(r.id, r.in_service) for r in rows] == [(CHAIR_A, False), (CHAIR_B, True)]
    assert [t.id for t in rows[0].open_tickets] == [ticket.id]
    with pytest.raises(NotFoundError):
        fakes.queries().chairs(OUTSIDE_SUPERVISOR, ENDO)
