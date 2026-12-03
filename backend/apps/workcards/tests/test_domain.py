"""The step state machine and its rules (P1.6)."""

import pytest

from apps.core.domain.errors import ConflictError, DomainError
from apps.workcards.domain.values import CaseStatus, StepStatus
from apps.workcards.domain.workflow import (
    Action,
    check_case_open,
    check_complete,
    check_media,
    check_order,
    transition,
)

P, S, A, R = StepStatus.PENDING, StepStatus.SUBMITTED, StepStatus.APPROVED, StepStatus.RETURNED


@pytest.mark.parametrize(
    ("action", "current", "target"),
    [
        (Action.SUBMIT, P, S),
        (Action.SUBMIT, R, S),
        (Action.APPROVE, S, A),
        (Action.RETURN, S, R),
    ],
)
def test_allowed_transitions(action, current, target):
    assert transition(action, current) == target


@pytest.mark.parametrize(
    ("action", "current", "code"),
    [
        (Action.SUBMIT, S, "step_status"),
        (Action.APPROVE, P, "step_status"),
        (Action.APPROVE, R, "step_status"),
        (Action.RETURN, P, "step_status"),
        (Action.SUBMIT, A, "step_locked"),
        (Action.APPROVE, A, "step_locked"),
        (Action.RETURN, A, "step_locked"),
    ],
)
def test_refused_transitions(action, current, code):
    with pytest.raises(ConflictError) as error:
        transition(action, current)
    assert error.value.code == code


def test_order_rule():
    check_order(2, [(1, A), (3, P)], any_order=False)
    check_order(3, [(1, P), (2, S)], any_order=True)
    with pytest.raises(DomainError) as error:
        check_order(3, [(1, A), (2, S)], any_order=False)
    assert error.value.details["waiting_orders"] == [2]


def test_media_rule():
    check_media(["photo", "xray"], photo_required=True, xray_required=True)
    check_media([], photo_required=False, xray_required=False)
    with pytest.raises(DomainError) as error:
        check_media(["photo"], photo_required=True, xray_required=True)
    assert error.value.details["missing"] == ["xray"]


def test_case_rules():
    check_case_open(CaseStatus.OPEN)
    with pytest.raises(ConflictError):
        check_case_open(CaseStatus.COMPLETED)
    check_complete([(1, A), (2, A)])
    with pytest.raises(DomainError) as error:
        check_complete([(1, A), (2, R)])
    assert error.value.code == "steps_not_approved"
