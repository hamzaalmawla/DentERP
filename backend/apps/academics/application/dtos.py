"""What the academics module gives other modules (P0.5 contract). Frozen dataclasses only."""

from dataclasses import dataclass, field
from datetime import datetime
from decimal import Decimal
from enum import StrEnum
from typing import Any

from apps.academics.domain.records import Table
from apps.academics.domain.values import CourseType, GradingType

__all__ = [
    "CaseRequirementDTO",
    "Choice",
    "CourseDTO",
    "CourseType",
    "EligibleStudentDTO",
    "EnrollmentDTO",
    "GradingSchemeDTO",
    "GradingType",
    "ImportOutcome",
    "ImportReport",
    "ImportRowResult",
    "SavedRecord",
    "SeedReport",
    "SheetRow",
    "StepTemplateDTO",
    "StudentImportDTO",
    "StudentImportStatus",
    "SupervisorScopeDTO",
]


@dataclass(frozen=True, slots=True)
class CourseDTO:
    id: int
    code: str
    name_ar: str
    name_en: str
    type: CourseType
    department_id: int
    term_id: int
    students_per_chair: int
    any_step_order: bool
    clinic_ids: tuple[int, ...] = ()


@dataclass(frozen=True, slots=True)
class CaseRequirementDTO:
    course_id: int
    case_type_id: int
    required_count: int


@dataclass(frozen=True, slots=True)
class GradingSchemeDTO:
    id: int
    type: GradingType
    min_value: Decimal | None = None
    max_value: Decimal | None = None
    codes: tuple[str, ...] = ()


@dataclass(frozen=True, slots=True)
class StepTemplateDTO:
    """One step of a course's cases, copied onto each new case. ``case_type_id`` is ``None``
    for a step that every case type of the course has."""

    id: int
    course_id: int
    case_type_id: int | None
    order: int
    name_ar: str
    name_en: str
    grading_scheme_id: int
    photo_required: bool
    xray_required: bool


@dataclass(frozen=True, slots=True)
class EnrollmentDTO:
    id: int
    student_id: int
    course_id: int
    term_id: int


@dataclass(frozen=True, slots=True)
class EligibleStudentDTO:
    """A student who may be given a referral in a clinic (BR-05), with their progress."""

    student_id: int
    enrollment_id: int
    course_id: int
    completed_count: int
    required_count: int


@dataclass(frozen=True, slots=True)
class SupervisorScopeDTO:
    """The clinics and courses a supervisor works in (design section 8, BR-07)."""

    supervisor_id: int
    clinic_ids: frozenset[int] = frozenset()
    course_ids: frozenset[int] = frozenset()

    def covers(self, *, clinic_id: int | None = None, course_id: int | None = None) -> bool:
        """True when the clinic or the course is in scope."""
        return (clinic_id is not None and clinic_id in self.clinic_ids) or (
            course_id is not None and course_id in self.course_ids
        )


# --- What the academics services return to the dashboard and the seed command ----------


@dataclass(frozen=True, slots=True)
class SavedRecord:
    table: Table
    id: int


@dataclass(frozen=True, slots=True)
class Choice:
    """One option of a dashboard choice list, with its label in both languages."""

    id: int
    label_ar: str
    label_en: str


@dataclass(frozen=True, slots=True)
class SheetRow:
    """One row of an imported sheet: its number in the sheet (the header is row 1) and its
    cells by column name (``services.STUDENT_COLUMNS``, ``services.ENROLLMENT_COLUMNS``)."""

    number: int
    values: dict[str, Any]


class ImportOutcome(StrEnum):
    CREATED = "created"
    UPDATED = "updated"
    UNCHANGED = "unchanged"
    REJECTED = "rejected"


@dataclass(frozen=True, slots=True)
class ImportRowResult:
    """What happened to one row of an Excel import. ``temporary_password`` is filled only when
    the page of a student import shows it, never when a row is saved. ``row_number`` is the row
    in the sheet (the header is row 1). A refused row has the error's code, message (to
    translate) and details."""

    row_number: int
    key: str
    outcome: ImportOutcome
    error_code: str = ""
    error_message: str = ""
    error_details: dict[str, Any] = field(default_factory=dict)
    username: str = ""
    full_name: str = ""
    temporary_password: str | None = None


@dataclass(frozen=True, slots=True)
class ImportReport:
    rows: tuple[ImportRowResult, ...] = ()

    def count(self, outcome: ImportOutcome) -> int:
        return sum(1 for row in self.rows if row.outcome == outcome)

    @property
    def rejected(self) -> tuple[ImportRowResult, ...]:
        return tuple(row for row in self.rows if row.outcome == ImportOutcome.REJECTED)

    @property
    def new_accounts(self) -> tuple[ImportRowResult, ...]:
        """Students created by this import whose temporary password can be shown."""
        return tuple(row for row in self.rows if row.temporary_password)


class StudentImportStatus(StrEnum):
    RUNNING = "running"
    DONE = "done"
    FAILED = "failed"  # an unexpected error; the rows imported before it are kept


@dataclass(frozen=True, slots=True)
class StudentImportDTO:
    """One student import as its page shows it: ``done`` of ``total`` rows, and the report so
    far. ``is_stuck``: running, but nothing has happened for a while (``ContinueStudentImport``).
    """

    id: int
    status: StudentImportStatus
    total: int
    done: int
    has_passwords: bool
    is_stuck: bool
    started_at: datetime
    report: ImportReport = field(default_factory=ImportReport)

    @property
    def is_running(self) -> bool:
        return self.status == StudentImportStatus.RUNNING


@dataclass(frozen=True)
class SeedReport:
    """How many records of each table ``seed_academics`` created, and how many were there."""

    created: dict[str, int] = field(default_factory=dict)
    existing: dict[str, int] = field(default_factory=dict)
