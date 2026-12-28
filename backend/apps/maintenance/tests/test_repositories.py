"""The ORM adapters of the maintenance ports, against PostgreSQL (P1.9)."""

from datetime import UTC, date, datetime, timedelta

import pytest

from apps.core.domain.errors import ConflictError
from apps.maintenance.application.dtos import RoundKind, TicketStatus
from apps.maintenance.application.ports import NewCheck
from apps.maintenance.infrastructure.repositories import OrmRoundRepository, OrmTicketRepository

pytestmark = pytest.mark.django_db

NOW = datetime(2026, 12, 1, 7, 0, tzinfo=UTC)
DAY = date(2026, 12, 1)


def _round(world, kind=RoundKind.MORNING, day=DAY, failed_chair=None):
    checks = [
        NewCheck(chair.pk, item.pk, chair != failed_chair, "مكسور" if chair == failed_chair else "")
        for chair in (world.chair_a, world.chair_b)
        for item in (world.clean, world.light)
    ]
    return OrmRoundRepository().create(
        clinic_id=world.clinic.pk,
        day=day,
        kind=kind,
        by_id=world.tech.pk,
        submitted_at=NOW,
        late=True,
        checks=checks,
    )


def _ticket(world, chair=None, blocks=True, check_id=None, at=NOW, status="open"):
    return OrmTicketRepository().create(
        {
            "clinic_id": (chair or world.chair_a).clinic_id,
            "chair_id": (chair or world.chair_a).pk,
            "category_id": world.broken.pk,
            "blocks_chair": blocks,
            "status": status,
            "is_external": False,
            "description": "عطل",
            "opened_by_id": world.tech.pk,
            "opened_at": at,
            "chair_check_id": check_id,
        }
    )


def test_round_with_checks_and_the_database_keeps_one_round(world):
    round_ = _round(world, failed_chair=world.chair_a)

    assert (len(round_.checks), round_.failed_checks, round_.late) == (4, 2, True)
    with pytest.raises(ConflictError):
        _round(world)
    assert _round(world, kind=RoundKind.AFTERNOON).kind == RoundKind.AFTERNOON
    repo = OrmRoundRepository()
    assert repo.find(world.clinic.pk, DAY, RoundKind.MORNING).id == round_.id
    assert [r.kind for r in repo.on_day(world.clinic.pk, DAY)] == [
        RoundKind.MORNING,
        RoundKind.AFTERNOON,
    ]
    # P1.11: with their checks (F6/F18).
    assert len(repo.on_day(world.clinic.pk, DAY)[0].checks) == 4


def test_check_ticket_link_and_chair_history(world):
    round_ = _round(world, failed_chair=world.chair_a)
    check = next(c for c in round_.checks if not c.ok)
    ticket = _ticket(world, check_id=check.id)
    _round(world, day=DAY + timedelta(days=1))

    repo = OrmRoundRepository()
    assert ticket.round_id == round_.id
    assert repo.get_check(check.id).ticket_id == ticket.id
    assert ticket.id in repo.get(round_.id).ticket_ids
    history = repo.checks_of_chair(world.chair_a.pk)
    assert [r.day for r, _c in history] == [DAY + timedelta(days=1), DAY]
    assert all(c.chair_id == world.chair_a.pk for _r, checks in history for c in checks)
    assert history[1][0].failed_checks == 2

    updated = repo.update_check(check.id, ok=True, note="")
    assert updated.ok


def test_tickets_events_and_blocking(world):
    repo = OrmTicketRepository()
    first = _ticket(world)
    second = _ticket(world, at=NOW + timedelta(hours=1))
    _ticket(world, chair=world.chair_b, blocks=False)
    repo.add_event(
        first.id, from_status=None, to_status=TicketStatus.OPEN, by_id=None, note="", at=NOW
    )
    repo.update(first.id, {"status": "resolved", "resolved_at": NOW})

    assert [t.id for t in repo.open_blocking([world.chair_a.pk, world.chair_b.pk])] == [second.id]
    assert len(repo.open_tickets(world.clinic.pk)) == 2
    assert repo.open_tickets(world.other_clinic.pk) == []
    assert [e.to_status for e in repo.events(first.id)] == [TicketStatus.OPEN]
    assert repo.get(first.id).status == TicketStatus.RESOLVED
    mine = repo.find(clinic_ids=[world.other_clinic.pk], opened_by_id=world.tech.pk)
    assert len(mine) == 3
    assert repo.find(clinic_ids=[world.other_clinic.pk]) == []
    assert len(repo.find(statuses=[TicketStatus.OPEN], chair_id=world.chair_a.pk)) == 1


def test_opened_on_reads_the_clinic_and_day(world):
    """P1.11: the faults reported in a clinic on a day (F6/F18 report)."""
    from django.utils import timezone

    today = timezone.localtime(NOW).date()
    first = _ticket(world)
    _ticket(world, at=NOW - timedelta(days=1))
    other = _ticket(world, chair=world.other_chair)
    repo = OrmTicketRepository()

    assert [t.id for t in repo.opened_on(world.clinic.pk, today)] == [first.id]
    assert [t.id for t in repo.opened_on(world.other_clinic.pk, today)] == [other.id]
