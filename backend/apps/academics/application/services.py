"""Academics use cases (design section 5): one class per use case, built in ``container.py``.

Every academic record (``domain.records.Table``) is created and changed by the same two
services, ``SaveRecord`` and ``SetRecordActive``, which apply the record's rules from
``domain.records`` (as setup does, P1.1 #1). Records of other modules are checked through their
facades: terms, departments, clinics and case types through ``SetupFacade``; students and
supervisors through ``AccountsFacade``. Every change is written to the audit log (SYS-04).

Only the system administrator changes courses and enrollments (DB-03, DB-05, DB-07).

Enrolling a student creates their work card through ``WorkcardsFacade.create_work_card``
(P1.6), in the same transaction; P1.6's migration gave the cards of earlier enrollments.
"""

import secrets
from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from datetime import timedelta
from typing import Any

from apps.academics.domain.errors import (
    AcademicsAdminRequiredError,
    ImportRunningError,
    InvalidValueError,
    RecordTakenError,
    ReferenceNotFoundError,
)
from apps.academics.domain.records import (
    FIXED_AFTER_CREATE,
    MODEL_NAMES,
    REFERENCES,
    STEP_ORDER_TAKEN,
    STEP_ORDER_TAKEN_MESSAGE,
    UNIQUE_RULES,
    Reference,
    Table,
    clean,
)
from apps.accounts.application.dtos import ADMIN_ROLES as ACCOUNTS_ADMIN_ROLES
from apps.accounts.application.dtos import StudentRow
from apps.core.application.dtos import Actor
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import DomainError, NotFoundError
from apps.core.domain.i18n import _

from .dtos import (
    ImportOutcome,
    ImportReport,
    ImportRowResult,
    SavedRecord,
    SeedReport,
    SheetRow,
    StudentImportStatus,
)
from .ports import (
    AccountsFacade,
    AuditLogger,
    Clock,
    CourseRepository,
    RecordRepository,
    SeedSource,
    SetupFacade,
    StoredStudentImport,
    StudentImportQueue,
    StudentImportRepository,
    UnitOfWork,
    WorkcardsFacade,
)

# The roles that change the academic setup (design section 8: super admin and dean, accounts'
# ADMIN_ROLES), and the roles a student and a supervisor hold.
ADMIN_ROLES = ACCOUNTS_ADMIN_ROLES
STUDENT_ROLE = "student"
SUPERVISOR_ROLE = "supervisor"

STUDENT_IMPORT_MODEL = "academics.StudentImport"
# Rows of one worker job. Hashing a password takes up to half a second, so a batch is seconds.
STUDENT_IMPORT_BATCH = 20
# A running import with no progress for this long has lost its worker job.
STUDENT_IMPORT_STUCK_AFTER = timedelta(minutes=2)
# How long the new students' passwords can be shown.
IMPORT_PASSWORDS_KEPT_FOR = timedelta(hours=24)


def ensure_admin(actor: Actor) -> None:
    if actor.role not in ADMIN_ROLES:
        raise AcademicsAdminRequiredError()


def _exists(lookup) -> bool:
    try:
        lookup()
    except NotFoundError:
        return False
    return True


def _lookups_changed(table: Table, setup: SetupFacade) -> None:
    """Grading schemes are in ``GET /lookups/`` (P1.15, ADR-DS9AA4EBQNDGB): a stored change to
    one changes the lookups version, so the app fetches the lists again. Call inside the unit
    of work of the change."""
    if table == Table.GRADING_SCHEME:
        setup.bump_lookups_version()


class _RecordWriter:
    """Applies the rules of ``domain.records`` and stores one record. Shared by ``SaveRecord``,
    the Excel import and ``SeedAcademics``, so none of them can store what the dashboard would
    refuse."""

    def __init__(
        self,
        records: RecordRepository,
        setup: SetupFacade,
        accounts: AccountsFacade,
        workcards: WorkcardsFacade,
        audit: AuditLogger,
    ) -> None:
        self._records = records
        self._setup = setup
        self._accounts = accounts
        self._workcards = workcards
        self._audit = audit

    def save(self, table: Table, record_id: int | None, values: Mapping[str, Any]) -> int:
        """Create (``record_id`` is ``None``) or change an active record; returns its id. Call
        inside a unit of work."""
        cleaned = clean(table, values)
        before: dict[str, Any] = {}
        if record_id is not None:
            stored = self._records.get(table, record_id, for_update=True)
            if stored is None or not stored.is_active:
                raise NotFoundError()
            before = stored.values
            for field in FIXED_AFTER_CREATE.get(table, ()):
                cleaned[field] = before[field]
        elif table == Table.ENROLLMENT:
            cleaned["term_id"] = self._term_of_course(cleaned["course_id"])
        for reference in REFERENCES.get(table, ()):
            value = cleaned.get(reference.field)
            changed = record_id is None or before.get(reference.field) != value
            if value is not None and changed and not self._active(reference, value):
                raise ReferenceNotFoundError(reference.code, reference.message, reference.field)
        self._check_unique(table, cleaned, record_id)
        if record_id is None:
            record_id = self._records.create(table, cleaned)
            action = AuditAction.CREATE
            if table == Table.ENROLLMENT:
                self._workcards.create_work_card(record_id)  # one card per enrollment (ST-07)
        else:
            self._records.update(table, record_id, cleaned)
            action = AuditAction.UPDATE
        changes = diff(before, cleaned)
        if changes or action == AuditAction.CREATE:
            self._audit.log(action, model=MODEL_NAMES[table], object_id=record_id, changes=changes)
            _lookups_changed(table, self._setup)
        return record_id

    def _term_of_course(self, course_id: int) -> int:
        course = self._records.get(Table.COURSE, course_id)
        if course is None or not course.is_active:
            reference = next(r for r in REFERENCES[Table.ENROLLMENT] if r.field == "course_id")
            raise ReferenceNotFoundError(reference.code, reference.message, reference.field)
        return course.values["term_id"]

    def _active(self, reference: Reference, value: int) -> bool:
        if reference.table is not None:
            stored = self._records.get(reference.table, value)
            return stored is not None and stored.is_active
        match reference.field:
            case "department_id":
                return _exists(lambda: self._setup.get_department(value))
            case "term_id":
                return any(term.id == value for term in self._setup.list_terms())
            case "clinic_id":
                return _exists(lambda: self._setup.get_clinic(value))
            case "case_type_id":
                return _exists(lambda: self._setup.get_case_type(value))
            case "student_id":
                return self._accounts.has_role(value, STUDENT_ROLE)
            case "supervisor_id":
                return self._accounts.has_role(value, SUPERVISOR_ROLE)
        raise AssertionError(reference.field)  # pragma: no cover

    def _check_unique(self, table: Table, values: Mapping[str, Any], record_id: int | None) -> None:
        for rule in UNIQUE_RULES.get(table, ()):
            wanted = {field: values[field] for field in rule.fields}
            if self._records.find(table, wanted, exclude_id=record_id) is not None:
                raise RecordTakenError(rule.code, rule.message, rule.field)
        if table == Table.STEP_TEMPLATE:
            self._check_step_order(values, record_id)

    def _check_step_order(self, values: Mapping[str, Any], record_id: int | None) -> None:
        """A case gets the course-wide steps and its case type's steps in one numbered list
        (workcards keeps one step per number), so a number is used once per case type, counting
        the course-wide steps."""
        course_id, case_type_id, order = (
            values["course_id"],
            values["case_type_id"],
            values["order"],
        )
        if case_type_id is None:
            clashes = [{"course_id": course_id, "order": order}]
        else:
            clashes = [
                {"course_id": course_id, "case_type_id": case_type_id, "order": order},
                {"course_id": course_id, "case_type_id": None, "order": order},
            ]
        for wanted in clashes:
            if self._records.find(Table.STEP_TEMPLATE, wanted, exclude_id=record_id) is not None:
                raise RecordTakenError(STEP_ORDER_TAKEN, STEP_ORDER_TAKEN_MESSAGE, "order")


# --- Academic records (DB-04, DB-05, DB-07) ---------------------------------------------


@dataclass(frozen=True, slots=True)
class SaveRecordCommand:
    table: Table
    values: Mapping[str, Any]
    record_id: int | None = None  # None creates a record


class SaveRecord:
    """Creates or changes one academic record: a course, one of its clinics, case requirements,
    step templates or supervisors, a grading scheme, or an enrollment.

    The values are checked by the table's rules; unique values are checked against every
    record, deactivated ones included; references must point to active records (a student must
    hold the student role, a supervisor the supervisor role). An enrollment belongs to its
    course's term.
    """

    def __init__(
        self,
        records: RecordRepository,
        setup: SetupFacade,
        accounts: AccountsFacade,
        workcards: WorkcardsFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._writer = _RecordWriter(records, setup, accounts, workcards, audit)
        self._uow = uow

    def execute(self, actor: Actor, command: SaveRecordCommand) -> SavedRecord:
        ensure_admin(actor)
        with self._uow:
            record_id = self._writer.save(command.table, command.record_id, command.values)
        return SavedRecord(command.table, record_id)


@dataclass(frozen=True, slots=True)
class SetRecordActiveCommand:
    table: Table
    record_id: int
    active: bool


class SetRecordActive:
    """Deactivates a record, or activates it again. Nothing is deleted (SYS-10): a deactivated
    enrollment, step template or scope row stays on the records that used it and is no longer
    used for new ones."""

    def __init__(
        self, records: RecordRepository, setup: SetupFacade, audit: AuditLogger, uow: UnitOfWork
    ) -> None:
        self._records = records
        self._setup = setup
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SetRecordActiveCommand) -> SavedRecord:
        ensure_admin(actor)
        table = command.table
        with self._uow:
            stored = self._records.get(table, command.record_id, for_update=True)
            if stored is None:
                raise NotFoundError()
            if stored.is_active != command.active:
                self._records.set_active(table, stored.id, command.active)
                self._audit.log(
                    AuditAction.ACTIVATE if command.active else AuditAction.DEACTIVATE,
                    model=MODEL_NAMES[table],
                    object_id=stored.id,
                    changes=diff({"is_active": stored.is_active}, {"is_active": command.active}),
                )
                _lookups_changed(table, self._setup)
        return SavedRecord(table, stored.id)


# --- Excel import (DB-03, US-03) ----------------------------------------------------------

# The columns of each import (SRS section 9), by the names the services read.
STUDENT_COLUMNS = ("university_id", "full_name_ar", "full_name_en", "mobile", "study_year")
ENROLLMENT_COLUMNS = ("university_id", "course_code", "term")


def cell_text(value: Any) -> str:
    """A cell as text: a whole number typed as a number (2021001.0) loses its ``.0``."""
    if value is None:
        return ""
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value).strip()


def _study_year(value: Any) -> int | None:
    text = cell_text(value)
    if not text:
        return None
    try:
        return int(text)
    except ValueError:
        raise InvalidValueError(
            "study_year_invalid", _("The study year must be a whole number."), "study_year"
        ) from None


def _rejected(row: SheetRow, key: str, error: DomainError) -> ImportRowResult:
    return ImportRowResult(
        row.number,
        key,
        ImportOutcome.REJECTED,
        error_code=error.code,
        error_message=error.message,
        error_details=dict(error.details),
    )


class ImportStudents:
    """Creates or updates student accounts from the student sheet (US-03): university ID,
    full name (AR), full name (EN), mobile, study year.

    Accounts owns the users, so the rows go to ``AccountsFacade.import_students``: the
    university ID is the student's username, new students get a temporary password (derived
    from ``password_key``, see ``GetStudentImport``), and a university ID already there is
    updated, never created again.
    """

    def __init__(self, accounts: AccountsFacade) -> None:
        self._accounts = accounts

    def execute(self, actor: Actor, rows: Sequence[SheetRow], password_key: str) -> ImportReport:
        ensure_admin(actor)
        results: dict[int, ImportRowResult] = {}
        sent: list[tuple[SheetRow, StudentRow]] = []
        for row in rows:
            university_id = cell_text(row.values.get("university_id"))
            try:
                study_year = _study_year(row.values.get("study_year"))
            except DomainError as error:
                results[row.number] = _rejected(row, university_id, error)
                continue
            sent.append(
                (
                    row,
                    StudentRow(
                        university_id=university_id,
                        full_name_ar=cell_text(row.values.get("full_name_ar")),
                        full_name_en=cell_text(row.values.get("full_name_en")),
                        phone=cell_text(row.values.get("mobile")),
                        study_year=study_year,
                    ),
                )
            )
        imported = self._accounts.import_students(
            actor, [student for _, student in sent], password_key=password_key
        )
        for (row, student), result in zip(sent, imported, strict=True):
            results[row.number] = ImportRowResult(
                row.number,
                student.university_id,
                ImportOutcome(result.outcome.value),
                error_code=result.error_code,
                error_message=result.error_message,
                error_details=dict(result.error_details),
                username=result.username,
                full_name=student.full_name_ar,
            )
        return ImportReport(tuple(results[row.number] for row in rows))


class StartStudentImport:
    """Saves the rows of a student sheet and hands them to the worker (US-03). Hashing 200
    passwords takes longer than a web request may last on the server, and a request that is cut
    off would lose the passwords of the students it had created."""

    def __init__(
        self,
        imports: StudentImportRepository,
        queue: StudentImportQueue,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._imports = imports
        self._queue = queue
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, rows: Sequence[SheetRow]) -> int:
        ensure_admin(actor)
        if not rows:
            raise InvalidValueError("import_empty", _("The file has no rows to import."), "file")
        # Cells as text: the rows are kept as JSON until the worker takes them.
        kept = [SheetRow(r.number, {k: cell_text(v) for k, v in r.values.items()}) for r in rows]
        with self._uow:
            import_id = self._imports.start(kept, secrets.token_urlsafe(32))
            self._audit.log(
                AuditAction.CREATE,
                model=STUDENT_IMPORT_MODEL,
                object_id=import_id,
                changes=diff({}, {"total": len(kept)}),
            )
            self._uow.on_commit(lambda: self._queue.run_batch(import_id, actor))
        return import_id


class RunStudentImportBatch:
    """Imports the next rows of a running import and asks for the batch after them.

    The accounts and the progress are saved in one transaction: a worker that dies leaves
    neither, so the import goes on from the same row and every account it made is in its
    report. An unexpected error ends the import as failed and is raised again (it is logged and
    reported); what the earlier batches did is kept, and the same file can be imported again.
    """

    def __init__(
        self,
        imports: StudentImportRepository,
        import_students: ImportStudents,
        queue: StudentImportQueue,
        uow: UnitOfWork,
    ) -> None:
        self._imports = imports
        self._import_students = import_students
        self._queue = queue
        self._uow = uow

    def execute(self, import_id: int, actor: Actor) -> None:
        try:
            with self._uow:
                self._run(import_id, actor)
        except Exception:
            with self._uow:
                self._imports.fail(import_id)
            raise

    def _run(self, import_id: int, actor: Actor) -> None:
        # The lock makes two jobs of one import take turns: each does the rows left then.
        stored = self._imports.get(import_id, for_update=True)
        if stored is None or stored.status != StudentImportStatus.RUNNING:
            return
        batch = stored.waiting[:STUDENT_IMPORT_BATCH]
        left = stored.waiting[STUDENT_IMPORT_BATCH:]
        report = self._import_students.execute(actor, batch, stored.password_key)
        self._imports.save_batch(import_id, report.rows, left)
        if left:
            self._uow.on_commit(lambda: self._queue.run_batch(import_id, actor))


def is_stuck(stored: StoredStudentImport, clock: Clock) -> bool:
    return (
        stored.status == StudentImportStatus.RUNNING
        and clock.now() - stored.updated_at > STUDENT_IMPORT_STUCK_AFTER
    )


class ContinueStudentImport:
    """Asks the worker again for an import that is stuck (its job was lost when the worker or
    Redis stopped). Does nothing for one that is working or has ended."""

    def __init__(
        self,
        imports: StudentImportRepository,
        queue: StudentImportQueue,
        clock: Clock,
        uow: UnitOfWork,
    ) -> None:
        self._imports = imports
        self._queue = queue
        self._clock = clock
        self._uow = uow

    def execute(self, actor: Actor, import_id: int) -> None:
        ensure_admin(actor)
        with self._uow:
            stored = self._imports.get(import_id, for_update=True)
            if stored is None:
                raise NotFoundError()
            if is_stuck(stored, self._clock):
                self._imports.touch(import_id)  # its page shows it working again at once
                self._uow.on_commit(lambda: self._queue.run_batch(import_id, actor))


class CloseStudentImport:
    """The administrator has the passwords: they can never be shown again."""

    def __init__(
        self, imports: StudentImportRepository, audit: AuditLogger, uow: UnitOfWork
    ) -> None:
        self._imports = imports
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, import_id: int) -> None:
        ensure_admin(actor)
        with self._uow:
            stored = self._imports.get(import_id, for_update=True)
            if stored is None:
                raise NotFoundError()
            if stored.status == StudentImportStatus.RUNNING:
                raise ImportRunningError()
            if not stored.password_key:
                return
            self._imports.forget_key(import_id)
            self._audit.log(
                AuditAction.UPDATE,
                model=STUDENT_IMPORT_MODEL,
                object_id=import_id,
                changes=diff({"passwords_shown": True}, {"passwords_shown": False}),
            )


class ForgetImportPasswords:
    """Beat job: passwords nobody confirmed can be shown for 24 hours only."""

    def __init__(self, imports: StudentImportRepository, clock: Clock) -> None:
        self._imports = imports
        self._clock = clock

    def execute(self) -> int:
        return self._imports.forget_keys_before(self._clock.now() - IMPORT_PASSWORDS_KEPT_FOR)


class ImportEnrollments:
    """Enrolls students from the enrollment sheet (US-03): university ID, course code, term.

    A row is refused with its reason when the university ID is missing or is not a student's,
    or the course code or the term is unknown; the other rows are still saved, each on its
    own. An empty term means the current term. A student already enrolled in the course that
    term is left as is, so importing the same file again creates nothing.
    """

    def __init__(
        self,
        records: RecordRepository,
        courses: CourseRepository,
        setup: SetupFacade,
        accounts: AccountsFacade,
        workcards: WorkcardsFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._records = records
        self._courses = courses
        self._setup = setup
        self._accounts = accounts
        self._writer = _RecordWriter(records, setup, accounts, workcards, audit)
        self._uow = uow

    def execute(self, actor: Actor, rows: Sequence[SheetRow]) -> ImportReport:
        ensure_admin(actor)
        terms = {term.name.strip().casefold(): term.id for term in self._setup.list_terms()}
        current = next((t.id for t in self._setup.list_terms() if t.is_current), None)
        results = []
        for row in rows:
            key = " · ".join(
                cell_text(row.values.get(column)) for column in ("university_id", "course_code")
            )
            try:
                with self._uow:
                    results.append(self._import(row, key, terms, current))
            except DomainError as error:
                results.append(_rejected(row, key, error))
        return ImportReport(tuple(results))

    def _import(
        self, row: SheetRow, key: str, terms: Mapping[str, int], current: int | None
    ) -> ImportRowResult:
        university_id = cell_text(row.values.get("university_id"))
        code = cell_text(row.values.get("course_code")).upper()
        term_name = cell_text(row.values.get("term"))
        if not university_id:
            raise InvalidValueError(
                "university_id_required", _("The university ID is missing."), "university_id"
            )
        if not code:
            raise InvalidValueError("value_required", _("This value is required."), "course_code")
        term_id = terms.get(term_name.casefold()) if term_name else current
        if term_id is None:
            raise ReferenceNotFoundError(
                "term_not_found", _("The term was not found or is deactivated."), "term"
            )
        student = self._accounts.find_by_university_id(university_id)
        if student is None or STUDENT_ROLE not in student.roles:
            raise ReferenceNotFoundError(
                "student_not_found",
                _("No student has this university ID. Import the students first."),
                "university_id",
            )
        course = self._courses.by_code(code, term_id)
        if course is None:
            raise ReferenceNotFoundError(
                "course_not_found",
                _("No active course has this code in this term."),
                "course_code",
            )
        wanted = {"student_id": student.id, "course_id": course.id, "term_id": term_id}
        outcome = ImportOutcome.UNCHANGED
        if self._records.find(Table.ENROLLMENT, wanted) is None:
            self._writer.save(Table.ENROLLMENT, None, wanted)
            outcome = ImportOutcome.CREATED
        return ImportRowResult(
            row.number, key, outcome, username=student.username, full_name=student.full_name_ar
        )


# --- Default data (build-prompts section 1) -----------------------------------------------

# How seed_academics recognises a record it created before, active or deactivated: by these
# values. A deactivated default is never created again.
SEED_KEYS: Mapping[Table, tuple[str, ...]] = {
    Table.GRADING_SCHEME: ("name_en",),
    Table.COURSE: ("term_id", "code"),
    Table.COURSE_CLINIC: ("course_id", "clinic_id"),
    Table.CASE_REQUIREMENT: ("course_id", "case_type_id"),
    Table.STEP_TEMPLATE: ("course_id", "case_type_id", "order"),
}


class SeedAcademics:
    """Loads the default courses (``python manage.py seed_academics``, after ``seed_defaults``).

    The data file names the records of setup by their keys: a department and a case type by
    English name, a clinic by number; every course goes in the current term. They are found
    through ``SetupFacade``. Safe to run again: a record already there (by ``SEED_KEYS``),
    active or deactivated, is left as it is. Records go through the same rules as the
    dashboard's. Runs as the system, so the audit log shows no user.
    """

    def __init__(
        self,
        records: RecordRepository,
        setup: SetupFacade,
        accounts: AccountsFacade,
        workcards: WorkcardsFacade,
        source: SeedSource,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._records = records
        self._setup = setup
        self._source = source
        self._writer = _RecordWriter(records, setup, accounts, workcards, audit)
        self._uow = uow

    def execute(self) -> SeedReport:
        data = self._source.load()
        report = SeedReport()
        with self._uow:
            term = self._setup.current_term()
            for scheme in data.get("grading_schemes", ()):
                self._seed(Table.GRADING_SCHEME, dict(scheme), report)
            for course in data.get("courses", ()):
                self._seed_course(course, term.id, report)
        return report

    def _seed_course(self, row: Mapping[str, Any], term_id: int, report: SeedReport) -> None:
        values = {
            key: value
            for key, value in row.items()
            if key not in ("department", "clinics", "case_requirements", "step_templates")
        }
        values["department_id"] = self._department(row["department"])
        values["term_id"] = term_id
        course_id = self._seed(Table.COURSE, values, report)
        for clinic in row.get("clinics", ()):
            self._seed(
                Table.COURSE_CLINIC,
                {"course_id": course_id, "clinic_id": self._clinic(clinic)},
                report,
            )
        for requirement in row.get("case_requirements", ()):
            self._seed(
                Table.CASE_REQUIREMENT,
                {
                    "course_id": course_id,
                    "case_type_id": self._case_type(requirement["case_type"]),
                    "required_count": requirement["required_count"],
                },
                report,
            )
        for step in row.get("step_templates", ()):
            case_type = step.get("case_type")
            self._seed(
                Table.STEP_TEMPLATE,
                {
                    **{k: v for k, v in step.items() if k not in ("case_type", "grading_scheme")},
                    "course_id": course_id,
                    "case_type_id": self._case_type(case_type) if case_type else None,
                    "grading_scheme_id": self._scheme(step["grading_scheme"]),
                },
                report,
            )

    def _seed(self, table: Table, values: dict[str, Any], report: SeedReport) -> int:
        key = {field: values.get(field) for field in SEED_KEYS[table]}
        existing = self._records.find(table, key)
        if existing is not None:
            report.existing[table.value] = report.existing.get(table.value, 0) + 1
            return existing
        record_id = self._writer.save(table, None, values)
        report.created[table.value] = report.created.get(table.value, 0) + 1
        return record_id

    @staticmethod
    def _missing(kind: str, key: Mapping[str, Any]) -> NotFoundError:
        return NotFoundError(details={"table": kind, "key": dict(key)})

    def _department(self, key: Mapping[str, Any]) -> int:
        found = [d.id for d in self._setup.list_departments() if d.name_en == key["name_en"]]
        if not found:
            raise self._missing("department", key)
        return found[0]

    def _clinic(self, key: Mapping[str, Any]) -> int:
        found = [c.id for c in self._setup.list_clinics() if c.number == str(key["number"])]
        if not found:
            raise self._missing("clinic", key)
        return found[0]

    def _case_type(self, key: Mapping[str, Any]) -> int:
        found = [c.id for c in self._setup.list_case_types() if c.name_en == key["name_en"]]
        if not found:
            raise self._missing("case_type", key)
        return found[0]

    def _scheme(self, key: Mapping[str, Any]) -> int:
        scheme_id = self._records.find(Table.GRADING_SCHEME, {"name_en": key["name_en"]})
        if scheme_id is None:
            raise self._missing("grading_scheme", key)
        return scheme_id
