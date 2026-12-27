"""The step and case state machines and the rules a step is checked by (design section 9).

Step::

    pending ──submit──▶ submitted ──approve──▶ approved (locked)
                          │  ▲
                    return│  │submit
                          ▼  │
                        returned

Case::

    open ──complete──▶ completed      (all steps approved, BR-08)

BR-06: a step is submitted only after every step before it is approved, unless the course
allows any order. A step whose template asks for a photo or an X-ray is submitted with one.
"""

from collections.abc import Iterable, Sequence
from enum import StrEnum

from apps.core.domain.errors import ConflictError, DomainError
from apps.core.domain.i18n import _

from .values import CaseStatus, StepStatus


class Action(StrEnum):
    SUBMIT = "submit"
    APPROVE = "approve"
    RETURN = "return"
    ADD_XRAY = "add_xray"  # by the supervisor who reviews it (SV-16)


TRANSITIONS: dict[Action, tuple[frozenset[StepStatus], StepStatus]] = {
    Action.SUBMIT: (frozenset({StepStatus.PENDING, StepStatus.RETURNED}), StepStatus.SUBMITTED),
    Action.APPROVE: (frozenset({StepStatus.SUBMITTED}), StepStatus.APPROVED),
    Action.RETURN: (frozenset({StepStatus.SUBMITTED}), StepStatus.RETURNED),
    Action.ADD_XRAY: (frozenset({StepStatus.SUBMITTED}), StepStatus.SUBMITTED),
}

_REFUSED = {
    Action.SUBMIT: _("Only a pending or a returned step can be submitted."),
    Action.APPROVE: _("Only a submitted step can be approved."),
    Action.RETURN: _("Only a submitted step can be returned."),
    Action.ADD_XRAY: _("A supervisor adds X-rays only to a submitted step."),
}


def transition(action: Action, current: StepStatus) -> StepStatus:
    """The step's status after ``action``. An approved step is locked (``step_locked``); any
    other move its status does not allow is ``step_status`` (409)."""
    status = StepStatus(current)
    allowed_from, target = TRANSITIONS[action]
    if status in allowed_from:
        return target
    if status == StepStatus.APPROVED:
        raise ConflictError(
            "step_locked",
            _("An approved step is locked."),
            {"status": status.value, "action": action.value},
        )
    raise ConflictError(
        "step_status", _REFUSED[action], {"status": status.value, "action": action.value}
    )


def check_order(order: int, earlier: Iterable[tuple[int, StepStatus]], *, any_order: bool) -> None:
    """BR-06: every step numbered before ``order`` is approved, unless the course allows any
    order. ``earlier`` holds (order, status) of the case's other steps."""
    if any_order:
        return
    waiting = sorted(o for o, status in earlier if o < order and status != StepStatus.APPROVED)
    if waiting:
        raise DomainError(
            "step_out_of_order",
            _("Finish the earlier steps first: a step waits for the one before it."),
            {"waiting_orders": waiting},
        )


def check_media(kinds: Sequence[str], *, photo_required: bool, xray_required: bool) -> None:
    """The step's files (their kinds, ``photo`` / ``xray``) include what its template asks
    for."""
    missing = []
    if photo_required and "photo" not in kinds:
        missing.append("photo")
    if xray_required and "xray" not in kinds:
        missing.append("xray")
    if missing:
        raise DomainError(
            "step_media_required",
            _("Attach the photo or X-ray this step asks for."),
            {"field": "media_ids", "missing": missing},
        )


def check_case_open(status: CaseStatus) -> None:
    if CaseStatus(status) != CaseStatus.OPEN:
        raise ConflictError(
            "case_not_open",
            _("The case is closed."),
            {"status": CaseStatus(status).value},
        )


def check_complete(steps: Iterable[tuple[int, StepStatus]]) -> None:
    """BR-08: a case is completed only when every step is approved."""
    waiting = sorted(order for order, status in steps if status != StepStatus.APPROVED)
    if waiting:
        raise DomainError(
            "steps_not_approved",
            _("Every step must be approved before the case is complete."),
            {"waiting_orders": waiting},
        )


def check_xrays(kinds: Iterable[str]) -> None:
    """What a supervisor adds are X-rays (SV-16)."""
    if any(kind != "xray" for kind in kinds):
        raise DomainError("xray_only", _("Only X-rays can be added here."), {"field": "media_ids"})
