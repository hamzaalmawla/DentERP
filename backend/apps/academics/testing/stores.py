"""In-memory adapters of the academics repository ports, for this module's service tests.

One ``InMemoryAcademicsStore`` holds every table as plain values (as the ORM adapters do) and
hands out the repositories, so a record saved through ``SaveRecord`` is read back by the
facade:

    store = InMemoryAcademicsStore()
    SaveRecord(store.records, setup, accounts, workcards, audit, uow).execute(admin, command)
    store.courses.get(1)
"""

import itertools
from collections.abc import Mapping, Sequence
from dataclasses import dataclass, field, replace
from datetime import datetime
from decimal import Decimal
from typing import Any

from apps.academics.application.dtos import (
    CaseRequirementDTO,
    CourseDTO,
    CourseType,
    EnrollmentDTO,
    GradingSchemeDTO,
    GradingType,
    ImportRowResult,
    SheetRow,
    StepTemplateDTO,
    StudentImportStatus,
    SupervisorScopeDTO,
)
from apps.academics.application.ports import StoredRecord, StoredStudentImport
from apps.academics.domain.errors import ImportRunningError
from apps.academics.domain.records import Table
from apps.core.application.dtos import Actor
from apps.core.application.ports import Clock


def _plain(value: Any) -> Any:
    return value.value if hasattr(value, "value") and not isinstance(value, bool) else value


@dataclass
class _Row:
    id: int
    values: dict[str, Any]
    is_active: bool = True


@dataclass
class InMemoryAcademicsStore:
    rows: dict[Table, dict[int, _Row]] = field(default_factory=dict)
    _ids: Any = field(default_factory=lambda: itertools.count(1))

    def __post_init__(self) -> None:
        self.records = InMemoryRecordRepository(self)
        self.courses = InMemoryCourseRepository(self)
        self.schemes = InMemoryGradingSchemeRepository(self)
        self.enrollments = InMemoryEnrollmentRepository(self)
        self.scopes = InMemorySupervisorScopeRepository(self)

    def table(self, table: Table) -> dict[int, _Row]:
        return self.rows.setdefault(table, {})

    def active(self, table: Table) -> list[_Row]:
        return [row for row in self.table(table).values() if row.is_active]


class InMemoryRecordRepository:
    def __init__(self, store: InMemoryAcademicsStore) -> None:
        self._store = store

    def get(self, table: Table, record_id: int, *, for_update: bool = False) -> StoredRecord | None:
        row = self._store.table(table).get(record_id)
        if row is None:
            return None
        return StoredRecord(row.id, dict(row.values), row.is_active)

    def find(
        self, table: Table, values: Mapping[str, Any], *, exclude_id: int | None = None
    ) -> int | None:
        wanted = {key: _plain(value) for key, value in values.items()}
        for row in self._store.table(table).values():
            if row.id != exclude_id and all(row.values.get(k) == v for k, v in wanted.items()):
                return row.id
        return None

    def create(self, table: Table, values: Mapping[str, Any]) -> int:
        row_id = next(self._store._ids)
        self._store.table(table)[row_id] = _Row(
            row_id, {key: _plain(value) for key, value in values.items()}
        )
        return row_id

    def update(self, table: Table, record_id: int, values: Mapping[str, Any]) -> None:
        self._store.table(table)[record_id].values = {
            key: _plain(value) for key, value in values.items()
        }

    def set_active(self, table: Table, record_id: int, active: bool) -> None:
        self._store.table(table)[record_id].is_active = active


class InMemoryCourseRepository:
    def __init__(self, store: InMemoryAcademicsStore) -> None:
        self._store = store

    def _course(self, row: _Row) -> CourseDTO:
        v = row.values
        clinic_ids = sorted(
            link.values["clinic_id"]
            for link in self._store.active(Table.COURSE_CLINIC)
            if link.values["course_id"] == row.id
        )
        return CourseDTO(
            id=row.id,
            code=v["code"],
            name_ar=v["name_ar"],
            name_en=v["name_en"],
            type=CourseType(v["type"]),
            department_id=v["department_id"],
            term_id=v["term_id"],
            students_per_chair=v["students_per_chair"],
            any_step_order=v["any_step_order"],
            clinic_ids=tuple(clinic_ids),
        )

    def get(self, course_id: int) -> CourseDTO | None:
        row = self._store.table(Table.COURSE).get(course_id)
        return self._course(row) if row and row.is_active else None

    def get_many(self, course_ids: Sequence[int]) -> Sequence[CourseDTO]:
        return [course for pk in course_ids if (course := self.get(pk)) is not None]

    def by_code(self, code: str, term_id: int) -> CourseDTO | None:
        for row in self._store.active(Table.COURSE):
            if (
                row.values["code"].casefold() == code.casefold()
                and row.values["term_id"] == term_id
            ):
                return self._course(row)
        return None

    def list(self, *, term_id: int | None = None) -> Sequence[CourseDTO]:
        rows = sorted(self._store.active(Table.COURSE), key=lambda r: (r.values["code"], r.id))
        return [self._course(r) for r in rows if term_id is None or r.values["term_id"] == term_id]

    def in_clinic(self, clinic_id: int, term_id: int) -> Sequence[CourseDTO]:
        return [course for course in self.list(term_id=term_id) if clinic_id in course.clinic_ids]

    def requirements(self, course_id: int) -> Sequence[CaseRequirementDTO]:
        return [
            CaseRequirementDTO(course_id, r.values["case_type_id"], r.values["required_count"])
            for r in sorted(self._store.active(Table.CASE_REQUIREMENT), key=lambda r: r.id)
            if r.values["course_id"] == course_id
        ]

    def templates(self, course_id: int, case_type_id: int) -> Sequence[StepTemplateDTO]:
        rows = [
            r
            for r in self._store.active(Table.STEP_TEMPLATE)
            if r.values["course_id"] == course_id
            and r.values["case_type_id"] in (None, case_type_id)
        ]
        return [
            StepTemplateDTO(
                id=r.id,
                course_id=course_id,
                case_type_id=r.values["case_type_id"],
                order=r.values["order"],
                name_ar=r.values["name_ar"],
                name_en=r.values["name_en"],
                grading_scheme_id=r.values["grading_scheme_id"],
                photo_required=r.values["photo_required"],
                xray_required=r.values["xray_required"],
            )
            for r in sorted(rows, key=lambda r: (r.values["order"], r.id))
        ]


class InMemoryGradingSchemeRepository:
    def __init__(self, store: InMemoryAcademicsStore) -> None:
        self._store = store

    def get(self, scheme_id: int) -> GradingSchemeDTO | None:
        row = self._store.table(Table.GRADING_SCHEME).get(scheme_id)
        if row is None or not row.is_active:
            return None
        return self._dto(row)

    def list_active(self) -> list[GradingSchemeDTO]:
        rows = self._store.table(Table.GRADING_SCHEME).values()
        return [self._dto(row) for row in sorted(rows, key=lambda r: r.id) if row.is_active]

    @staticmethod
    def _dto(row: _Row) -> GradingSchemeDTO:
        v = row.values
        return GradingSchemeDTO(
            id=row.id,
            type=GradingType(v["type"]),
            min_value=Decimal(v["min_value"]) if v["min_value"] is not None else None,
            max_value=Decimal(v["max_value"]) if v["max_value"] is not None else None,
            codes=tuple(v["codes"]),
        )


class InMemoryEnrollmentRepository:
    """Active enrollments of active courses, as the ORM adapter."""

    def __init__(self, store: InMemoryAcademicsStore) -> None:
        self._store = store

    def _rows(self) -> list[_Row]:
        courses = {row.id for row in self._store.active(Table.COURSE)}
        return sorted(
            (r for r in self._store.active(Table.ENROLLMENT) if r.values["course_id"] in courses),
            key=lambda r: r.id,
        )

    @staticmethod
    def _dto(row: _Row) -> EnrollmentDTO:
        v = row.values
        return EnrollmentDTO(row.id, v["student_id"], v["course_id"], v["term_id"])

    def get(self, enrollment_id: int) -> EnrollmentDTO | None:
        return next((self._dto(r) for r in self._rows() if r.id == enrollment_id), None)

    def of_course(self, course_id: int, term_id: int) -> Sequence[EnrollmentDTO]:
        return [
            self._dto(r)
            for r in self._rows()
            if r.values["course_id"] == course_id and r.values["term_id"] == term_id
        ]

    def of_student(self, student_id: int, term_id: int) -> Sequence[EnrollmentDTO]:
        return [
            self._dto(r)
            for r in self._rows()
            if r.values["student_id"] == student_id and r.values["term_id"] == term_id
        ]


class InMemorySupervisorScopeRepository:
    def __init__(self, store: InMemoryAcademicsStore) -> None:
        self._store = store

    def scope_of(self, user_id: int) -> SupervisorScopeDTO:
        active_courses = {row.id for row in self._store.active(Table.COURSE)}
        clinic_ids, course_ids = set(), set()
        for row in self._store.active(Table.SUPERVISOR_SCOPE):
            v = row.values
            if v["supervisor_id"] != user_id:
                continue
            if v["course_id"] is not None and v["course_id"] not in active_courses:
                continue
            if v["course_id"] is not None:
                course_ids.add(v["course_id"])
            if v["clinic_id"] is not None:
                clinic_ids.add(v["clinic_id"])
        return SupervisorScopeDTO(user_id, frozenset(clinic_ids), frozenset(course_ids))


class StaticSeedSource:
    def __init__(self, data: Mapping[str, Any]) -> None:
        self.data = data

    def load(self) -> Mapping[str, Any]:
        return self.data


class InMemoryStudentImportRepository:
    def __init__(self, clock: Clock) -> None:
        self._clock = clock
        self._ids = itertools.count(1)
        self.rows: dict[int, StoredStudentImport] = {}

    def _change(self, import_id: int, **values: Any) -> None:
        self.rows[import_id] = replace(self.rows[import_id], updated_at=self._clock.now(), **values)

    def start(self, rows: Sequence[SheetRow], password_key: str) -> int:
        if any(r.status == StudentImportStatus.RUNNING for r in self.rows.values()):
            raise ImportRunningError()
        now = self._clock.now()
        stored = StoredStudentImport(
            next(self._ids),
            StudentImportStatus.RUNNING,
            len(rows),
            tuple(rows),
            (),
            password_key,
            now,
            now,
        )
        self.rows[stored.id] = stored
        return stored.id

    def get(self, import_id: int, *, for_update: bool = False) -> StoredStudentImport | None:
        return self.rows.get(import_id)

    def open(self) -> Sequence[StoredStudentImport]:
        rows = sorted(self.rows.values(), key=lambda r: -r.id)
        return [r for r in rows if r.status == StudentImportStatus.RUNNING or r.password_key]

    def save_batch(
        self, import_id: int, results: Sequence[ImportRowResult], waiting: Sequence[SheetRow]
    ) -> None:
        self._change(
            import_id,
            results=(*self.rows[import_id].results, *results),
            waiting=tuple(waiting),
            status=StudentImportStatus.RUNNING if waiting else StudentImportStatus.DONE,
        )

    def touch(self, import_id: int) -> None:
        self._change(import_id)

    def fail(self, import_id: int) -> None:
        stored = self.rows.get(import_id)
        if stored and stored.status == StudentImportStatus.RUNNING:
            self._change(import_id, status=StudentImportStatus.FAILED, waiting=())

    def forget_key(self, import_id: int) -> None:
        self._change(import_id, password_key="")

    def forget_keys_before(self, moment: datetime) -> int:
        old = [
            r.id
            for r in self.rows.values()
            if r.password_key and r.status != StudentImportStatus.RUNNING and r.started_at < moment
        ]
        for import_id in old:
            self.forget_key(import_id)
        return len(old)


class FakeStudentImportQueue:
    """Keeps the jobs; the test runs them (``RunStudentImportBatch``)."""

    def __init__(self) -> None:
        self.jobs: list[tuple[int, Actor]] = []

    def run_batch(self, import_id: int, actor: Actor) -> None:
        self.jobs.append((import_id, actor))
