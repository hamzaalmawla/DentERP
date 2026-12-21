"""Referrals query service: inbox and sent lists, scope (P1.7, design section 8)."""

import pytest

from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.patients.testing import InMemoryPatientsFacade
from apps.referrals.application.dtos import NamedReferralDTO, ReferralStatus

from .helpers import (
    DIAG_SUPERVISOR,
    ENDO_CLINIC,
    ENDO_SUPERVISOR,
    MANAGEMENT,
    OTHER_SUPERVISOR,
    PATIENT,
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


def test_p1_17_referrals_carry_the_patient_name_read_once(fakes, two, monkeypatch):
    first, second = two
    reads = []
    batch = fakes.patients.get_patient_summaries

    def counted(ids):
        reads.append(sorted(ids))
        return batch(ids)

    monkeypatch.setattr(fakes.patients, "get_patient_summaries", counted)
    queries = fakes.queries()

    named = queries.with_patient_names(queries.referrals(ENDO_SUPERVISOR, direction="in"))

    assert [(r.id, r.patient_name, r.patient_file_no) for r in named] == [
        (second.id, "مريض", "2026-000003"),
        (first.id, "مريض", "2026-000003"),
    ]
    assert all(isinstance(r, NamedReferralDTO) for r in named)
    assert (named[1].status, named[1].plan_item_ids) == (first.status, first.plan_item_ids)
    assert reads == [[PATIENT]]


def test_p1_17_a_missing_patient_gives_empty_names(fakes, two):
    fakes.patients = InMemoryPatientsFacade()
    queries = fakes.queries()

    named = queries.with_patient_names(queries.referrals(DIAG_SUPERVISOR))

    assert {(r.patient_name, r.patient_file_no) for r in named} == {("", "")}


def test_p1_17_no_referral_reads_no_patient(fakes, monkeypatch):
    monkeypatch.setattr(fakes.patients, "get_patient_summaries", lambda ids: pytest.fail("read"))

    assert fakes.queries().with_patient_names([]) == []
