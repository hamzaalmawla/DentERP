"""Acceptance criteria of US-18 and US-19 (P1.9), with in-memory fakes."""

import pytest

from apps.core.domain.errors import ConflictError, DomainError
from apps.maintenance.application.dtos import TicketStatus
from apps.maintenance.application.services import ResolveTicketCommand
from apps.setup.application.dtos import ChairDTO, ChairStatus

from .conftest import BROKEN, ENDO, OTHER_TECH, TECH, failed


def test_us18_twenty_chairs_all_ok_in_one_request(fakes):
    for number in range(3, 21):
        fakes.setup.add_chair(ChairDTO(100 + number, ENDO, number, ChairStatus.IN_SERVICE))

    round_ = fakes.submit()

    assert len({c.chair_id for c in round_.checks}) == 20
    assert all(c.ok for c in round_.checks)
    assert fakes.uow.commits == 1


def test_us18_only_one_round_per_clinic_kind_and_day(fakes):
    fakes.submit()
    with pytest.raises(ConflictError):
        fakes.submit()


def test_us18_a_fault_requires_a_note(fakes):
    with pytest.raises(DomainError) as error:
        fakes.submit([failed(note="")])
    assert error.value.code == "note_required"


def test_us19_ticket_created_from_the_failed_check(fakes):
    round_ = fakes.submit([failed(category=BROKEN)])
    ticket = fakes.tickets.get(round_.ticket_ids[0])
    assert ticket.round_id == round_.id


def test_us19_blocking_category_takes_the_chair_out_and_resolving_puts_it_back(fakes):
    round_ = fakes.submit([failed(category=BROKEN)])
    ticket_id = round_.ticket_ids[0]
    chair_id = fakes.tickets.get(ticket_id).chair_id
    assert fakes.setup.get_chair(chair_id).status == ChairStatus.OUT_OF_SERVICE

    fakes.start_service().execute(OTHER_TECH, ticket_id)
    resolved = fakes.resolve_service().execute(
        OTHER_TECH, ResolveTicketCommand(ticket_id, "نظّف وبدّل الخرطوم")
    )

    assert fakes.setup.get_chair(chair_id).status == ChairStatus.IN_SERVICE
    assert resolved.status == TicketStatus.RESOLVED
    assert (resolved.resolved_by_id, resolved.resolution) == (
        OTHER_TECH.user_id,
        "نظّف وبدّل الخرطوم",
    )
    assert resolved.opened_by_id == TECH.user_id
