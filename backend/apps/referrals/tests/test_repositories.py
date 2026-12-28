"""The referrals ORM adapter against PostgreSQL (P1.7)."""

import pytest
from django.db import IntegrityError, transaction
from django.utils import timezone

from apps.core.domain.errors import ConflictError
from apps.referrals.application.dtos import ReferralStatus
from apps.referrals.infrastructure.repositories import OrmReferralRepository
from apps.referrals.models import ReferralItem

pytestmark = pytest.mark.django_db


def _values(world, **extra):
    return {
        "patient_id": world.patient.pk,
        "diagnosis_id": world.diagnosis.pk,
        "from_clinic_id": world.diag_clinic.pk,
        "to_clinic_id": world.endo_clinic.pk,
        "referred_by_id": world.diag_supervisor.pk,
        "status": "sent",
        "sent_at": timezone.now(),
        **extra,
    }


def test_create_reads_back_with_its_items(world):
    repo = OrmReferralRepository()
    first, second = world.items[0].pk, world.items[1].pk

    referral = repo.create(_values(world, procedure="لبية"), [first, second])

    assert referral.plan_item_ids == (first, second)
    assert (referral.status, referral.procedure) == (ReferralStatus.SENT, "لبية")
    assert repo.open_referral_of(first) == referral
    assert repo.open_count([world.endo_clinic.pk]) == 1
    assert repo.open_count([world.perio_clinic.pk]) == 0


def test_br04_database_refuses_a_plan_item_in_two_open_referrals(world):
    repo = OrmReferralRepository()
    item = world.items[0].pk
    repo.create(_values(world), [item])

    with pytest.raises(ConflictError, match="plan_item_in_open_referral"):
        repo.create(_values(world), [item])
    with pytest.raises(IntegrityError), transaction.atomic():
        ReferralItem.objects.create(referral_id=repo.find()[0].id, plan_item_id=item)


def test_closing_frees_the_items(world):
    repo = OrmReferralRepository()
    item = world.items[0].pk
    referral = repo.create(_values(world), [item])

    repo.update(
        referral.id, {"status": "rejected", "reject_reason": "لا", "rejected_at": timezone.now()}
    )

    assert repo.open_referral_of(item) is None
    assert repo.create(_values(world), [item]).plan_item_ids == (item,)
    assert repo.get(referral.id).reject_reason == "لا"


def test_find_by_direction_and_status(world):
    repo = OrmReferralRepository()
    sent = repo.create(_values(world), [world.items[0].pk])
    accepted = repo.create(_values(world), [world.items[1].pk])
    repo.update(accepted.id, {"status": "accepted"})
    endo, diag = [world.endo_clinic.pk], [world.diag_clinic.pk]

    assert [r.id for r in repo.find(to_clinic_ids=endo)] == [accepted.id, sent.id]
    assert repo.find(to_clinic_ids=diag) == []
    assert [r.id for r in repo.find(from_clinic_ids=diag, statuses=["sent"])] == [sent.id]
    assert len(repo.find(to_clinic_ids=diag, from_clinic_ids=diag)) == 2


def test_sent_between_reads_by_day_and_clinic(world):
    """P1.11: the referral statistics read referrals sent in a period, to or from clinics."""
    repo = OrmReferralRepository()
    today = timezone.localdate()
    old = repo.create(
        _values(world, sent_at=timezone.now() - timezone.timedelta(days=10)), [world.items[0].pk]
    )
    new = repo.create(_values(world), [world.items[1].pk])
    endo, diag = [world.endo_clinic.pk], [world.diag_clinic.pk]

    assert [r.id for r in repo.sent_between(today, today, None)] == [new.id]
    week_ago = today - timezone.timedelta(days=14)
    assert [r.id for r in repo.sent_between(week_ago, today, endo)] == [old.id, new.id]
    assert [r.id for r in repo.sent_between(week_ago, today, diag)] == [old.id, new.id]
    assert repo.sent_between(week_ago, today, [999_999]) == []
