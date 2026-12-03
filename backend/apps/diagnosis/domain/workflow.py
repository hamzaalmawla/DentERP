"""The diagnosis state machine (design section 9, SYS-05).

    draft ──submit──▶ submitted ──approve──▶ approved (locked)
                         │  ▲
                   return│  │submit
                         ▼  │
                       returned

Only a draft or a returned diagnosis can be edited. An approved diagnosis is never changed: a
change after approval is a new diagnosis (the next version) that copies it.
"""

from enum import StrEnum

from apps.core.domain.errors import ConflictError
from apps.core.domain.i18n import _

from .values import DiagnosisStatus


class Action(StrEnum):
    SUBMIT = "submit"
    APPROVE = "approve"
    RETURN = "return"


TRANSITIONS: dict[Action, tuple[frozenset[DiagnosisStatus], DiagnosisStatus]] = {
    Action.SUBMIT: (
        frozenset({DiagnosisStatus.DRAFT, DiagnosisStatus.RETURNED}),
        DiagnosisStatus.SUBMITTED,
    ),
    Action.APPROVE: (frozenset({DiagnosisStatus.SUBMITTED}), DiagnosisStatus.APPROVED),
    Action.RETURN: (frozenset({DiagnosisStatus.SUBMITTED}), DiagnosisStatus.RETURNED),
}

EDITABLE = frozenset({DiagnosisStatus.DRAFT, DiagnosisStatus.RETURNED})
# BR-02: at most one of these per patient.
IN_PROGRESS = frozenset(
    {DiagnosisStatus.DRAFT, DiagnosisStatus.SUBMITTED, DiagnosisStatus.RETURNED}
)

_REFUSED = {
    Action.SUBMIT: _("Only a draft or a returned diagnosis can be submitted."),
    Action.APPROVE: _("Only a submitted diagnosis can be approved."),
    Action.RETURN: _("Only a submitted diagnosis can be returned."),
}


def transition(action: Action, current: DiagnosisStatus) -> DiagnosisStatus:
    """The status after ``action``; ``diagnosis_status`` (409) when ``current`` does not allow
    it."""
    allowed_from, target = TRANSITIONS[action]
    if DiagnosisStatus(current) not in allowed_from:
        raise ConflictError(
            "diagnosis_status",
            _REFUSED[action],
            {"status": DiagnosisStatus(current).value, "action": action.value},
        )
    return target


def check_editable(current: DiagnosisStatus) -> None:
    """SYS-05: an approved diagnosis is locked; a submitted one waits for its review."""
    status = DiagnosisStatus(current)
    if status == DiagnosisStatus.APPROVED:
        raise ConflictError(
            "diagnosis_locked",
            _("An approved diagnosis is locked. Start a new version to change it."),
            {"status": status.value},
        )
    if status not in EDITABLE:
        raise ConflictError(
            "diagnosis_not_editable",
            _("A submitted diagnosis cannot be edited until the supervisor returns it."),
            {"status": status.value},
        )
