"""The referral state machine and the rules a referral is checked by (design section 9).

::

    sent ──accept──▶ accepted ──assign──▶ assigned ──(first step submitted)──▶ in_treatment
     │                                        │                                     │
     └──reject──▶ rejected                    └───────────complete──────────────────┴──▶ completed

BR-04: a plan item is in only one open referral at a time. BR-05: the assigned student is
enrolled this term in a course run in the receiving clinic. BR-07: only a supervisor of the
receiving clinic accepts, rejects or assigns.
"""

from collections.abc import Iterable
from enum import StrEnum

from apps.core.domain.errors import ConflictError, DomainError
from apps.core.domain.i18n import _

from .values import ReferralStatus


class Action(StrEnum):
    ACCEPT = "accept"
    REJECT = "reject"
    ASSIGN = "assign"
    START = "start"  # the first step of the case is submitted
    COMPLETE = "complete"


TRANSITIONS: dict[Action, tuple[frozenset[ReferralStatus], ReferralStatus]] = {
    Action.ACCEPT: (frozenset({ReferralStatus.SENT}), ReferralStatus.ACCEPTED),
    Action.REJECT: (frozenset({ReferralStatus.SENT}), ReferralStatus.REJECTED),
    Action.ASSIGN: (frozenset({ReferralStatus.ACCEPTED}), ReferralStatus.ASSIGNED),
    Action.START: (frozenset({ReferralStatus.ASSIGNED}), ReferralStatus.IN_TREATMENT),
    Action.COMPLETE: (
        frozenset({ReferralStatus.ASSIGNED, ReferralStatus.IN_TREATMENT}),
        ReferralStatus.COMPLETED,
    ),
}

_REFUSED = {
    Action.ACCEPT: ("referral_status", _("Only a referral just sent can be accepted.")),
    Action.REJECT: ("referral_status", _("Only a referral just sent can be rejected.")),
    Action.ASSIGN: ("referral_status", _("Accept the referral before assigning a student.")),
    Action.START: ("referral_status", _("The referral is not assigned to a student.")),
    Action.COMPLETE: ("referral_not_in_treatment", _("The referral is not being treated.")),
}


def transition(action: Action, current: ReferralStatus) -> ReferralStatus:
    """The referral's status after ``action``; a move its status does not allow is a 409."""
    status = ReferralStatus(current)
    allowed_from, target = TRANSITIONS[action]
    if status not in allowed_from:
        code, message = _REFUSED[action]
        raise ConflictError(code, message, {"status": status.value, "action": action.value})
    return target


def check_reason(reason: str) -> None:
    if not reason:
        raise DomainError(
            "reason_required", _("Write why the referral is rejected."), {"field": "reason"}
        )


def check_department(clinic_department_id: int | None, item_departments: Iterable[int]) -> None:
    """The receiving clinic belongs to the department of every plan item's treatment."""
    wrong = sorted({d for d in item_departments if d != clinic_department_id})
    if wrong:
        raise DomainError(
            "clinic_department_mismatch",
            _("The clinic does not belong to the department of these treatments."),
            {"field": "to_clinic_id", "department_ids": wrong},
        )
