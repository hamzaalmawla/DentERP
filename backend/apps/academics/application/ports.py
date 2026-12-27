"""Ports of the academics module. Adapters: ``infrastructure/``; fakes: ``testing/``.

Read ports return DTOs. ``RecordRepository`` is the write side of the academic records
(``domain.records.Table``): it stores the plain values the services have checked. Other modules
are reached through their facades only.
"""

from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from datetime import datetime
from typing import Any, Protocol, runtime_checkable

from apps.academics.domain.records import Table
from apps.accounts.application.facade import AccountsFacade
from apps.core.application.dtos import Actor
from apps.core.application.ports import AuditLogger, Clock, UnitOfWork
from apps.setup.application.facade import SetupFacade
from apps.workcards.application.facade import WorkcardsFacade

from .dtos import (
    CaseRequirementDTO,
    CourseDTO,
    EnrollmentDTO,
    GradingSchemeDTO,
    ImportRowResult,
    SheetRow,
    StepTemplateDTO,
    StudentImportStatus,
    SupervisorScopeDTO,
)

__all__ = [
    "AccountsFacade",  # students and supervisors (enrollments, scopes, the student import)
    "AuditLogger",
    "Clock",
    "CourseRepository",
    "EnrollmentRepository",
    "GradingSchemeRepository",
    "RecordRepository",
    "SeedSource",
    "SetupFacade",  # terms, departments, clinics and case types
    "StoredRecord",
    "StoredStudentImport",
    "StudentImportQueue",
    "StudentImportRepository",
    "SupervisorScopeRepository",
    "UnitOfWork",
    "WorkcardsFacade",  # progress for eligible_students; a work card on enrollment (P1.6)
]


@dataclass(frozen=True, slots=True)
class StoredRecord:
    id: int
    values: dict[str, Any]
    is_active: bool


@runtime_checkable
class RecordRepository(Protocol):
    """Academic records as plain values (the names of ``domain.records``)."""

    def get(self, table: Table, record_id: int, *, for_update: bool = False) -> StoredRecord | None:
        """The record, active or deactivated."""
        ...

    def find(
        self, table: Table, values: Mapping[str, Any], *, exclude_id: int | None = None
    ) -> int | None:
        """The id of a record (active or deactivated) holding all these values."""
        ...

    def create(self, table: Table, values: Mapping[str, Any]) -> int: ...

    def update(self, table: Table, record_id: int, values: Mapping[str, Any]) -> None: ...

    def set_active(self, table: Table, record_id: int, active: bool) -> None: ...


@runtime_checkable
class CourseRepository(Protocol):
    """The course aggregate: its clinics, case requirements and step templates. Only active
    rows are found."""

    def get(self, course_id: int) -> CourseDTO | None: ...

    def get_many(self, course_ids: Sequence[int]) -> Sequence[CourseDTO]:
        """P1.14: the active courses among the ids, in any order."""
        ...

    def by_code(self, code: str, term_id: int) -> CourseDTO | None: ...

    def list(self, *, term_id: int | None = None) -> Sequence[CourseDTO]:
        """Active courses by code; only those of ``term_id`` when given."""
        ...

    def in_clinic(self, clinic_id: int, term_id: int) -> Sequence[CourseDTO]: ...

    def requirements(self, course_id: int) -> Sequence[CaseRequirementDTO]: ...

    def templates(self, course_id: int, case_type_id: int) -> Sequence[StepTemplateDTO]:
        """The course-wide steps and the steps of the case type, in order."""
        ...


@runtime_checkable
class GradingSchemeRepository(Protocol):
    def get(self, scheme_id: int) -> GradingSchemeDTO | None: ...

    def list_active(self) -> Sequence[GradingSchemeDTO]:
        """Every active scheme, by id."""
        ...


@runtime_checkable
class EnrollmentRepository(Protocol):
    def get(self, enrollment_id: int) -> EnrollmentDTO | None: ...

    def of_course(self, course_id: int, term_id: int) -> Sequence[EnrollmentDTO]: ...

    def of_student(self, student_id: int, term_id: int) -> Sequence[EnrollmentDTO]: ...


@runtime_checkable
class SupervisorScopeRepository(Protocol):
    def scope_of(self, user_id: int) -> SupervisorScopeDTO:
        """The clinics and courses of the user's active scope rows (deactivated courses left
        out); empty sets when there are none."""
        ...


@runtime_checkable
class SeedSource(Protocol):
    """The default academic records (``seed_academics``). A row refers to a record of another
    module by that record's key, under ``"<name>@"``; see ``services.SeedAcademics``."""

    def load(self) -> Mapping[str, Any]: ...


@dataclass(frozen=True, slots=True)
class StoredStudentImport:
    """``waiting``: the rows not imported yet. ``password_key``: what the new students'
    passwords are derived from; empty once they may no longer be shown."""

    id: int
    status: StudentImportStatus
    total: int
    waiting: tuple[SheetRow, ...]
    results: tuple[ImportRowResult, ...]
    password_key: str
    started_at: datetime
    updated_at: datetime


@runtime_checkable
class StudentImportRepository(Protocol):
    def start(self, rows: Sequence[SheetRow], password_key: str) -> int:
        """A new running import. ``ImportRunningError`` when one is running already."""
        ...

    def get(self, import_id: int, *, for_update: bool = False) -> StoredStudentImport | None: ...

    def open(self) -> Sequence[StoredStudentImport]:
        """The running imports and those whose passwords can still be shown, newest first."""
        ...

    def save_batch(
        self, import_id: int, results: Sequence[ImportRowResult], waiting: Sequence[SheetRow]
    ) -> None:
        """Add the results of a batch and keep the rows left; none left means it is done."""
        ...

    def touch(self, import_id: int) -> None:
        """Count as progress now (``updated_at``): the worker was asked again."""
        ...

    def fail(self, import_id: int) -> None:
        """Stop a running import and drop its waiting rows. Nothing for one that ended."""
        ...

    def forget_key(self, import_id: int) -> None: ...

    def forget_keys_before(self, moment: datetime) -> int:
        """Empty the keys of ended imports started before ``moment``; how many."""
        ...


@runtime_checkable
class StudentImportQueue(Protocol):
    def run_batch(self, import_id: int, actor: Actor) -> None:
        """Have the worker import the next batch, on behalf of ``actor``."""
        ...
