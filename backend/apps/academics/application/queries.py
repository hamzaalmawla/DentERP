"""Academics reads for the dashboard. The Academic setup screens are the system
administrator's alone, so no scope filter applies (design section 8); the supervisor scope
itself is read through the facade (``supervisor_scope``)."""

from collections.abc import Sequence

from .dtos import Choice
from .ports import AccountsFacade, SetupFacade

STUDENT_ROLE = "student"
SUPERVISOR_ROLE = "supervisor"


class ListChoices:
    """The records of other modules a course or an enrollment form offers: active terms,
    departments, clinics and case types (setup), students and supervisors (accounts)."""

    def __init__(self, setup: SetupFacade, accounts: AccountsFacade) -> None:
        self._setup = setup
        self._accounts = accounts

    def terms(self) -> Sequence[Choice]:
        return [Choice(t.id, t.name, t.name) for t in self._setup.list_terms()]

    def current_term_id(self) -> int | None:
        return next((t.id for t in self._setup.list_terms() if t.is_current), None)

    def departments(self) -> Sequence[Choice]:
        return [Choice(d.id, d.name_ar, d.name_en) for d in self._setup.list_departments()]

    def clinics(self) -> Sequence[Choice]:
        return [
            Choice(c.id, f"{c.number} — {c.name_ar}", f"{c.number} — {c.name_en}")
            for c in self._setup.list_clinics()
        ]

    def case_types(self) -> Sequence[Choice]:
        return [Choice(c.id, c.name_ar, c.name_en) for c in self._setup.list_case_types()]

    def students(self) -> Sequence[Choice]:
        return self._users(STUDENT_ROLE)

    def supervisors(self) -> Sequence[Choice]:
        return self._users(SUPERVISOR_ROLE)

    def _users(self, role: str) -> Sequence[Choice]:
        choices = []
        for user in self._accounts.users_with_role(role):
            suffix = f" ({user.university_id})" if user.university_id else ""
            choices.append(
                Choice(
                    user.id,
                    f"{user.full_name_ar}{suffix}",
                    f"{user.full_name_en or user.full_name_ar}{suffix}",
                )
            )
        return choices
