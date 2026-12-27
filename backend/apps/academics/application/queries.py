"""Academics reads for the dashboard. The Academic setup screens are the system
administrator's alone, so no scope filter applies (design section 8); the supervisor scope
itself is read through the facade (``supervisor_scope``)."""

from collections.abc import Sequence
from dataclasses import replace

from apps.core.application.dtos import Actor
from apps.core.domain.errors import NotFoundError

from .dtos import Choice, ImportOutcome, ImportReport, StudentImportDTO, StudentImportStatus
from .ports import (
    AccountsFacade,
    Clock,
    SetupFacade,
    StoredStudentImport,
    StudentImportRepository,
)
from .services import ensure_admin, is_stuck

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


def _view(stored: StoredStudentImport, clock: Clock, report: ImportReport) -> StudentImportDTO:
    return StudentImportDTO(
        id=stored.id,
        status=stored.status,
        total=stored.total,
        done=len(stored.results),
        has_passwords=bool(stored.password_key),
        is_stuck=is_stuck(stored, clock),
        started_at=stored.started_at,
        report=report,
    )


class GetStudentImport:
    """One student import with its report so far. The passwords of the students it created are
    worked out again (never read from storage) until they are confirmed or 24 hours pass."""

    def __init__(
        self, imports: StudentImportRepository, accounts: AccountsFacade, clock: Clock
    ) -> None:
        self._imports = imports
        self._accounts = accounts
        self._clock = clock

    def execute(self, actor: Actor, import_id: int) -> StudentImportDTO:
        ensure_admin(actor)
        stored = self._imports.get(import_id)
        if stored is None:
            raise NotFoundError()
        passwords = {}
        created = [r.key for r in stored.results if r.outcome == ImportOutcome.CREATED]
        if stored.password_key and created:
            passwords = self._accounts.temporary_passwords(
                actor, password_key=stored.password_key, university_ids=created
            )
        rows = tuple(
            replace(r, temporary_password=passwords.get(r.key))
            if r.outcome == ImportOutcome.CREATED
            else r
            for r in stored.results
        )
        return _view(stored, self._clock, ImportReport(rows))


class ListOpenStudentImports:
    """Imports to go back to: running, or with new passwords not confirmed yet (an import that
    created nobody has none)."""

    def __init__(self, imports: StudentImportRepository, clock: Clock) -> None:
        self._imports = imports
        self._clock = clock

    def execute(self, actor: Actor) -> Sequence[StudentImportDTO]:
        ensure_admin(actor)
        return tuple(
            _view(stored, self._clock, ImportReport(stored.results))
            for stored in self._imports.open()
            if stored.status == StudentImportStatus.RUNNING
            or any(row.outcome == ImportOutcome.CREATED for row in stored.results)
        )
