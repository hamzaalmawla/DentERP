"""The referral state machine and rules (P1.7, design section 9)."""

from datetime import UTC, datetime, timedelta

import pytest

from apps.core.domain.errors import ConflictError, DomainError
from apps.referrals.application.dtos import ReferralDTO
from apps.referrals.domain.values import ReferralStatus as S
from apps.referrals.domain.workflow import Action, check_department, check_reason, transition


@pytest.mark.parametrize(
    ("action", "current", "target"),
    [
        (Action.ACCEPT, S.SENT, S.ACCEPTED),
        (Action.REJECT, S.SENT, S.REJECTED),
        (Action.ASSIGN, S.ACCEPTED, S.ASSIGNED),
        (Action.START, S.ASSIGNED, S.IN_TREATMENT),
        (Action.COMPLETE, S.ASSIGNED, S.COMPLETED),
        (Action.COMPLETE, S.IN_TREATMENT, S.COMPLETED),
    ],
)
def test_allowed_moves(action, current, target):
    assert transition(action, current) == target


@pytest.mark.parametrize(
    ("action", "current", "code"),
    [
        (Action.ACCEPT, S.ACCEPTED, "referral_status"),
        (Action.REJECT, S.ASSIGNED, "referral_status"),
        (Action.ASSIGN, S.SENT, "referral_status"),
        (Action.ASSIGN, S.REJECTED, "referral_status"),
        (Action.START, S.ACCEPTED, "referral_status"),
        (Action.COMPLETE, S.SENT, "referral_not_in_treatment"),
        (Action.COMPLETE, S.COMPLETED, "referral_not_in_treatment"),
    ],
)
def test_refused_moves(action, current, code):
    with pytest.raises(ConflictError) as error:
        transition(action, current)
    assert error.value.code == code


def test_reason_required():
    with pytest.raises(DomainError, match="reason_required"):
        check_reason("")
    check_reason("لا يوجد مكان")


def test_department_of_every_item():
    check_department(7, [7, 7])
    with pytest.raises(DomainError) as error:
        check_department(7, [7, 8])
    assert error.value.details["department_ids"] == [8]
    with pytest.raises(DomainError):
        check_department(None, [7])


def test_age_in_days_stops_when_closed():
    sent = datetime(2026, 12, 1, 9, tzinfo=UTC)
    referral = ReferralDTO(1, 3, 1, 2, 30, S.SENT, (9,), sent)
    assert referral.age_days(sent + timedelta(days=3, hours=5)) == 3
    rejected = ReferralDTO(
        1, 3, 1, 2, 30, S.REJECTED, (9,), sent, rejected_at=sent + timedelta(days=1)
    )
    assert rejected.age_days(sent + timedelta(days=10)) == 1
    assert not rejected.is_open
