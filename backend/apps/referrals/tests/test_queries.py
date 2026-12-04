"""Referrals query service: inbox and sent lists, scope (P1.7, design section 8)."""

import pytest

from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.referrals.application.dtos import ReferralStatus

from .helpers import (
    DIAG_SUPERVISOR,
    ENDO_CLINIC,
    ENDO_SUPERVISOR,
    MANAGEMENT,
    OTHER_SUPERVISOR,
    PLAN_ITEM,
    RECEPTION,
    SECOND_ITEM,
    STUDENT_ACTOR,
)


@pytest.fixture
def two(fakes):
    """An accepted referral and a sent one, both from Diagnosis to Endodontics."""
    first = fakes.create(items=(PLAN_ITEM,))
    fakes.accept(first.id)
    fakes.clock.advance(hours=1)
    second = fakes.create(items=(SECOND_ITEM,))
    return fakes.store.get(first.id), second


def test_inbox_and_sent_filters(fakes, two):
    first, second = two
    queries = fakes.queries()

    assert queries.referrals(ENDO_SUPERVISOR, direction="in") == [second, first]
    assert queries.referrals(ENDO_SUPERVISOR, direction="out") == []
    assert queries.referrals(DIAG_SUPERVISOR, direction="out") == [second, first]
    assert queries.referrals(DIAG_SUPERVISOR, direction="in") == []
    assert queries.referrals(DIAG_SUPERVISOR) == [second, first]
    assert queries.referrals(ENDO_SUPERVISOR, status=ReferralStatus.SENT) == [second]
    assert queries.referrals(ENDO_SUPERVISOR, clinic_id=ENDO_CLINIC) == [second, first]


def test_other_clinics_see_nothing(fakes, two):
    first, _ = two
    queries = fakes.queries()

    assert queries.referrals(OTHER_SUPERVISOR) == []
    assert queries.referrals(OTHER_SUPERVISOR, clinic_id=ENDO_CLINIC) == []
    with pytest.raises(NotFoundError):
        queries.referral(OTHER_SUPERVISOR, first.id)
    assert queries.referral(DIAG_SUPERVISOR, first.id) == first


def test_management_reads_all_and_others_none(fakes, two):
    queries = fakes.queries()

    assert len(queries.referrals(MANAGEMENT)) == 2
    for actor in (STUDENT_ACTOR, RECEPTION):
        with pytest.raises(AccessDeniedError):
            queries.referrals(actor)
