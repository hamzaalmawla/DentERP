"""Setup use cases (design section 5): one class per use case, built in ``container.py``.

Every configuration record (``domain.records.Table``) is created and changed by the same two
services, ``SaveRecord`` and ``SetRecordActive``, which apply the record's rules from
``domain.records``. A change to a lookup list also changes the lookups version, so the app
downloads the lists again. Every change is written to the audit log (SYS-04).

Only the system administrator changes the setup (DB-04, DB-06, DB-18). ``SetChairStatus`` is
the exception: maintenance calls it through the facade for a technician or for the system.
"""

from collections.abc import Iterable, Mapping, Sequence
from dataclasses import dataclass
from datetime import date, time
from typing import Any

from apps.accounts.application.dtos import ADMIN_ROLES
from apps.core.application.dtos import Actor
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import DomainError, NotFoundError
from apps.core.domain.i18n import _
from apps.setup.domain.errors import (
    CellOutsideLayoutError,
    CellTakenError,
    ChairCountError,
    ClinicHasSeatedStudentsError,
    ClinicHasWaitingPatientsError,
    CurrentTermError,
    InvalidValueError,
    LabelTakenError,
    LabelTooLongError,
    LayoutTooSmallError,
    ReasonRequiredError,
    RecordTakenError,
    ReferenceNotFoundError,
    SessionOverlapError,
    SetupAdminRequiredError,
)
from apps.setup.domain.records import (
    FIXED_AFTER_CREATE,
    HIDDEN,
    LOOKUP_TABLES,
    MODEL_NAMES,
    ORDERED_TABLES,
    REFERENCES,
    SECRET_FIELDS,
    SESSION_TARGET,
    UNIQUE_RULES,
    Table,
    check_session_hours,
    clean,
)
from apps.setup.domain.sensor_keys import hash_key, new_key
from apps.setup.domain.settings import SETTINGS_BY_KEY, check_windows, clean_settings

from .dtos import (
    ArrangeChairsCommand,
    ChairDTO,
    ChairPlacement,
    ChairStatus,
    SavedRecord,
    SeedReport,
    SetChairStatusCommand,
)
from .ports import (
    AuditLogger,
    ChairRepository,
    ClinicRepository,
    Clock,
    PatientsFacade,
    RecordRepository,
    SchedulingFacade,
    SeedSource,
    SettingRepository,
    TermRepository,
    UnitOfWork,
)

# The roles that change the setup (design section 8): accounts' ADMIN_ROLES, the super admin
# and the dean (P1.5b).
SETUP_ADMIN_ROLES = ADMIN_ROLES

SETTING_MODEL = "setup.SystemSetting"
REORDER = "reorder"
CHAIR_STATUS = "chair_status"

MAX_CHAIRS_AT_ONCE = 100
ARRANGE_CHAIRS = "arrange_chairs"
RENEW_SENSOR_KEY = "renew_sensor_key"
MAX_LAYOUT_SIDE = 30
MAX_LABEL_LENGTH = 20


def _ensure_setup_admin(actor: Actor) -> None:
    if actor.role not in SETUP_ADMIN_ROLES:
        raise SetupAdminRequiredError()


def _check_session_hours(
    records: RecordRepository, values: Mapping[str, Any], session_id: int | None
) -> None:
    """No other active session of the same clinic or clinic type shares the session's hours.
    The lock makes two people saving at the same moment follow one another."""
    records.lock(Table.SESSION)
    target = {field: values[field] for field in SESSION_TARGET}
    others = {s.id: s.values for s in records.list_active(Table.SESSION, target)}
    others.pop(session_id, None)
    check_session_hours(values, others)


class _RecordWriter:
    """Applies the rules of ``domain.records`` and stores one record. Shared by ``SaveRecord``
    and ``SeedDefaults`` so the seed cannot store what the dashboard would refuse."""

    def __init__(
        self,
        records: RecordRepository,
        terms: TermRepository,
        settings: SettingRepository,
        audit: AuditLogger,
    ) -> None:
        self._records = records
        self._terms = terms
        self._settings = settings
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
        self._check_references(table, cleaned)
        self._check_unique(table, cleaned, record_id)
        if table == Table.SESSION:
            _check_session_hours(self._records, cleaned, record_id)
        if table == Table.TERM and cleaned["is_current"]:
            self._terms.clear_current(except_id=record_id)  # one current term
        if record_id is None:
            record_id = self._records.create(table, cleaned)
            action = AuditAction.CREATE
        else:
            self._records.update(table, record_id, cleaned)
            action = AuditAction.UPDATE
        changes = diff(before, cleaned)
        for field in SECRET_FIELDS.get(table, frozenset()) & changes.keys():
            changes[field] = {
                side: HIDDEN if value else value for side, value in changes[field].items()
            }
        if changes or action == AuditAction.CREATE:
            if table in LOOKUP_TABLES:
                self._settings.bump_lookups_version()
            self._audit.log(action, model=MODEL_NAMES[table], object_id=record_id, changes=changes)
        return record_id

    def _check_references(self, table: Table, values: Mapping[str, Any]) -> None:
        for reference in REFERENCES.get(table, ()):
            target_id = values.get(reference.field)
            if target_id is not None and not self._records.is_active(reference.table, target_id):
                raise ReferenceNotFoundError(reference.code, reference.message, reference.field)

    def _check_unique(self, table: Table, values: Mapping[str, Any], record_id: int | None) -> None:
        for rule in UNIQUE_RULES.get(table, ()):
            wanted = {field: values[field] for field in rule.fields}
            if rule.skip_empty and any(value in ("", None) for value in wanted.values()):
                continue
            if self._records.find(table, wanted, exclude_id=record_id) is not None:
                raise RecordTakenError(rule.code, rule.message, rule.field)


# --- Configuration records (DB-04, DB-06) ----------------------------------------------


@dataclass(frozen=True, slots=True)
class SaveRecordCommand:
    table: Table
    values: Mapping[str, Any]
    record_id: int | None = None  # None creates a record


class SaveRecord:
    """Creates or changes one configuration record (a term, a clinic, a tooth code, …).

    The values are checked by the table's rules; unique values are checked against every
    record, deactivated ones included; references must point to active records. Active sessions
    of one clinic or clinic type never overlap (``session_overlap``). Making a term current
    makes the previous current term not current.
    """

    def __init__(
        self,
        records: RecordRepository,
        terms: TermRepository,
        settings: SettingRepository,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._writer = _RecordWriter(records, terms, settings, audit)
        self._uow = uow

    def execute(self, actor: Actor, command: SaveRecordCommand) -> SavedRecord:
        _ensure_setup_admin(actor)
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
    chair keeps its history and is left out of distributions and rounds; a deactivated list
    item is no longer offered in the app but stays on the records that used it.

    The current term cannot be deactivated. A session is activated only when no other active
    session of its clinic or clinic type has taken its hours (``session_overlap``).
    """

    def __init__(
        self,
        records: RecordRepository,
        settings: SettingRepository,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._records = records
        self._settings = settings
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SetRecordActiveCommand) -> SavedRecord:
        _ensure_setup_admin(actor)
        table = command.table
        with self._uow:
            stored = self._records.get(table, command.record_id, for_update=True)
            if stored is None:
                raise NotFoundError()
            if stored.is_active == command.active:
                return SavedRecord(table, stored.id)
            if not command.active and table == Table.TERM and stored.values["is_current"]:
                raise CurrentTermError()
            if command.active and table == Table.SESSION:
                _check_session_hours(self._records, stored.values, stored.id)
            self._records.set_active(table, stored.id, command.active)
            if table in LOOKUP_TABLES:
                self._settings.bump_lookups_version()
            self._audit.log(
                AuditAction.ACTIVATE if command.active else AuditAction.DEACTIVATE,
                model=MODEL_NAMES[table],
                object_id=stored.id,
                changes=diff({"is_active": stored.is_active}, {"is_active": command.active}),
            )
        return SavedRecord(table, stored.id)


# --- Deleting and restoring a clinic (DB-04, SYS-10) -------------------------------------


@dataclass(frozen=True, slots=True)
class ClinicContents:
    """What a clinic holds now, shown before it is deleted."""

    chairs: int
    waiting_patients: int
    seated_students: int

    def refusal(self) -> DomainError | None:
        """Why the clinic cannot be deleted now: nobody could see these people any more."""
        if self.waiting_patients:
            return ClinicHasWaitingPatientsError(self.waiting_patients)
        if self.seated_students:
            return ClinicHasSeatedStudentsError(self.seated_students)
        return None


class GetClinicContents:
    def __init__(
        self,
        chairs: ChairRepository,
        patients: PatientsFacade,
        scheduling: SchedulingFacade,
        clock: Clock,
    ) -> None:
        self._chairs = chairs
        self._patients = patients
        self._scheduling = scheduling
        self._clock = clock

    def execute(self, clinic_id: int) -> ClinicContents:
        seated = {
            student_id
            for occupancy in self._scheduling.occupancies_on(clinic_id, self._clock.today())
            if occupancy.is_open
            for student_id in occupancy.student_ids
        }
        return ClinicContents(
            chairs=len(self._chairs.list_for_clinic([clinic_id], in_service_only=False)),
            waiting_patients=self._patients.waiting_in_queue(clinic_ids=[clinic_id]),
            seated_students=len(seated),
        )


class DeleteClinic:
    """Switches a clinic off. Its chairs and history stay (SYS-10, BR-13) and ``RestoreClinic``
    brings it back. Refused while patients wait in its queue or students sit in it. Its sensor
    bridge number is freed for another clinic and its upload key stops working. Deleting a
    deleted clinic changes nothing."""

    def __init__(
        self,
        records: RecordRepository,
        clinics: ClinicRepository,
        contents: GetClinicContents,
        activation: SetRecordActive,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._records = records
        self._clinics = clinics
        self._contents = contents
        self._activation = activation
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, clinic_id: int) -> None:
        _ensure_setup_admin(actor)
        with self._uow:
            # The lock also holds back a patient or a student being added to the clinic.
            stored = self._records.get(Table.CLINIC, clinic_id, for_update=True)
            if stored is None:
                raise NotFoundError()
            if not stored.is_active:
                return
            refusal = self._contents.execute(clinic_id).refusal()
            if refusal is not None:
                raise refusal
            self._free_sensor(stored.id, stored.values)
            self._activation.execute(
                actor, SetRecordActiveCommand(Table.CLINIC, clinic_id, active=False)
            )

    def _free_sensor(self, clinic_id: int, values: Mapping[str, Any]) -> None:
        self._clinics.set_sensor_key(clinic_id, "")
        before = {name: values.get(name) or "" for name in ("sensor_number", "sensor_pairing_code")}
        after = dict.fromkeys(before, "")
        changes = diff(before, after)
        if not changes:
            return
        self._records.update(Table.CLINIC, clinic_id, after)
        if "sensor_pairing_code" in changes:
            changes["sensor_pairing_code"] = {"old": HIDDEN, "new": ""}
        self._audit.log(
            AuditAction.UPDATE,
            model=MODEL_NAMES[Table.CLINIC],
            object_id=clinic_id,
            changes=changes,
        )


class RestoreClinic:
    """Switches a deleted clinic on again, with its chairs and history as they were. Its sensor
    bridge is entered again."""

    def __init__(self, activation: SetRecordActive) -> None:
        self._activation = activation

    def execute(self, actor: Actor, clinic_id: int) -> None:
        self._activation.execute(
            actor, SetRecordActiveCommand(Table.CLINIC, clinic_id, active=True)
        )


@dataclass(frozen=True, slots=True)
class ReorderCommand:
    table: Table
    # The new position of each record, by id. Records left out keep their position.
    orders: Mapping[int, int]


class Reorder:
    """Stores the order of a list after the administrator dragged its rows."""

    def __init__(
        self,
        records: RecordRepository,
        terms: TermRepository,
        settings: SettingRepository,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._records = records
        self._writer = _RecordWriter(records, terms, settings, audit)
        self._uow = uow

    def execute(self, actor: Actor, command: ReorderCommand) -> None:
        _ensure_setup_admin(actor)
        if command.table not in ORDERED_TABLES:
            raise NotFoundError()
        with self._uow:
            for record_id, order in command.orders.items():
                stored = self._records.get(command.table, record_id)
                if stored is None or not stored.is_active:
                    raise NotFoundError()
                if stored.values["order"] != order:
                    self._writer.save(command.table, record_id, {**stored.values, "order": order})


# --- Chairs (DB-04, MT-07, BR-12) -------------------------------------------------------


@dataclass(frozen=True, slots=True)
class AddChairsCommand:
    clinic_id: int
    count: int


class AddChairs:
    """Adds ``count`` chairs to a clinic, in service, numbered after its highest chair (US-01:
    "create clinic 5 with 12 chairs")."""

    def __init__(
        self,
        records: RecordRepository,
        chairs: ChairRepository,
        terms: TermRepository,
        settings: SettingRepository,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._chairs = chairs
        self._writer = _RecordWriter(records, terms, settings, audit)
        self._uow = uow

    def execute(self, actor: Actor, command: AddChairsCommand) -> Sequence[SavedRecord]:
        _ensure_setup_admin(actor)
        count = command.count
        if isinstance(count, bool) or not isinstance(count, int):
            raise ChairCountError()
        if not 1 <= count <= MAX_CHAIRS_AT_ONCE:
            raise ChairCountError()
        with self._uow:
            first = self._chairs.next_number(command.clinic_id)
            return [
                SavedRecord(
                    Table.CHAIR,
                    self._writer.save(
                        Table.CHAIR, None, {"clinic_id": command.clinic_id, "number": number}
                    ),
                )
                for number in range(first, first + count)
            ]


class SetChairStatus:
    """Puts a chair in or out of service with a reason, and writes its history (MT-07). An
    out-of-service chair cannot be given to students (BR-12). Setting the status the chair
    already has changes nothing. When it goes out, scheduling tells the students planned on it
    and the clinic's supervisors, after the commit.

    Who may do it is checked by the caller: the maintenance module for technicians and
    tickets, the dashboard for the system administrator.
    """

    def __init__(
        self,
        chairs: ChairRepository,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
        scheduling: SchedulingFacade,
    ) -> None:
        self._scheduling = scheduling
        self._chairs = chairs
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, command: SetChairStatusCommand) -> ChairDTO:
        status = ChairStatus(command.status)
        reason = command.reason.strip()
        with self._uow:
            chair = self._chairs.get(command.chair_id, for_update=True)
            if chair is None:
                raise NotFoundError()
            if not reason:
                raise ReasonRequiredError()
            if chair.status == status:
                return chair
            before = chair.status
            chair = self._chairs.set_status(
                chair.id,
                status,
                reason=reason,
                by_user_id=command.by_user_id,
                at=self._clock.now(),
            )
            self._audit.log(
                CHAIR_STATUS,
                model=MODEL_NAMES[Table.CHAIR],
                object_id=chair.id,
                changes={
                    **diff({"status": str(before)}, {"status": str(status)}),
                    "reason": reason,
                },
                user_id=command.by_user_id,
            )
            if status == ChairStatus.OUT_OF_SERVICE:
                self._uow.on_commit(
                    lambda: self._scheduling.tell_chair_out(
                        command.chair_id, by_user_id=command.by_user_id
                    )
                )
        return chair


class ArrangeChairs:
    """Saves a clinic's floor plan (DB-23): its size, and each chair's label and cell, in one
    transaction. Every cell is inside the grid (``cell_outside_layout``), one chair per cell
    (``cell_taken``), labels unique in the clinic among all its chairs, deactivated ones
    included (``label_taken``), and the grid has a cell for each active chair
    (``layout_too_small``). Chairs left out of ``placements`` keep their label and cell.
    Audited with what changed. The lookups do not carry chairs, so their version stays.
    """

    def __init__(
        self,
        clinics: ClinicRepository,
        chairs: ChairRepository,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._clinics = clinics
        self._chairs = chairs
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: ArrangeChairsCommand) -> None:
        _ensure_setup_admin(actor)
        rows, cols = command.rows, command.cols
        for name, value in (("layout_rows", rows), ("layout_cols", cols)):
            if isinstance(value, bool) or not isinstance(value, int):
                raise _layout_invalid(name)
            if not 1 <= value <= MAX_LAYOUT_SIDE:
                raise _layout_invalid(name)
        with self._uow:
            clinic = self._clinics.get(command.clinic_id)
            if clinic is None:
                raise NotFoundError()
            current = {
                chair.id: chair
                for chair in self._chairs.list_for_clinic([clinic.id], in_service_only=False)
            }
            if rows * cols < len(current):
                raise LayoutTooSmallError(rows * cols, len(current))
            wanted: dict[int, ChairPlacement] = {
                chair.id: ChairPlacement(chair.id, chair.label, chair.layout_row, chair.layout_col)
                for chair in current.values()
            }
            original = dict(wanted)
            for placement in command.placements:
                if placement.chair_id not in current:
                    raise NotFoundError(details={"chair_id": placement.chair_id})
                wanted[placement.chair_id] = _clean_placement(placement)
            self._check(wanted, rows, cols, self._chairs.labels_in_clinic(clinic.id))
            before = _layout_snapshot(clinic.layout_rows, clinic.layout_cols, original.values())
            after = _layout_snapshot(rows, cols, wanted.values())
            changes = diff(before, after)
            if not changes:
                return
            self._chairs.arrange(clinic.id, rows, cols, tuple(wanted.values()))
            self._audit.log(
                ARRANGE_CHAIRS,
                model=MODEL_NAMES[Table.CLINIC],
                object_id=clinic.id,
                changes=changes,
            )

    @staticmethod
    def _check(
        wanted: Mapping[int, ChairPlacement], rows: int, cols: int, labels: Mapping[str, int]
    ) -> None:
        cells: dict[tuple[int, int], int] = {}
        seen_labels: dict[str, int] = {}
        for placement in sorted(wanted.values(), key=lambda p: p.chair_id):
            if placement.row is not None:
                if not (1 <= placement.row <= rows and 1 <= placement.col <= cols):
                    raise CellOutsideLayoutError(placement.chair_id)
                cell = (placement.row, placement.col)
                if cell in cells:
                    raise CellTakenError(placement.chair_id, cells[cell])
                cells[cell] = placement.chair_id
            if placement.label:
                key = placement.label.casefold()
                owner = seen_labels.get(key)
                if owner is None:
                    owner = next(
                        (
                            chair_id
                            for label, chair_id in labels.items()
                            if label.casefold() == key and chair_id not in wanted
                        ),
                        None,
                    )
                if owner is not None and owner != placement.chair_id:
                    raise LabelTakenError(placement.chair_id, placement.label)
                seen_labels[key] = placement.chair_id


def _layout_invalid(field: str) -> InvalidValueError:
    return InvalidValueError(
        "layout_invalid",
        _("The floor plan must have between 1 and 30 rows and columns."),
        field,
    )


def _clean_placement(placement: ChairPlacement) -> ChairPlacement:
    label = (placement.label or "").strip()
    if len(label) > MAX_LABEL_LENGTH:
        raise LabelTooLongError(placement.chair_id)
    row, col = placement.row, placement.col
    if (row is None) != (col is None):
        raise CellOutsideLayoutError(placement.chair_id)
    for value in (row, col):
        if value is not None and (isinstance(value, bool) or not isinstance(value, int)):
            raise CellOutsideLayoutError(placement.chair_id)
    return ChairPlacement(placement.chair_id, label, row, col)


def _layout_snapshot(rows: int, cols: int, placements: Iterable[ChairPlacement]) -> dict[str, Any]:
    """The floor plan as flat values for the audit log's diff."""
    snapshot: dict[str, Any] = {"layout_rows": rows, "layout_cols": cols}
    for p in placements:
        snapshot[f"chair_{p.chair_id}"] = {
            "label": p.label,
            "cell": [p.row, p.col] if p.row is not None else None,
        }
    return snapshot


# --- System settings (DB-18) -------------------------------------------------------------


class UpdateSettings:
    """Stores the system settings that changed. Settings sent to the app (photo size, round
    times) change the lookups version."""

    def __init__(self, settings: SettingRepository, audit: AuditLogger, uow: UnitOfWork) -> None:
        self._settings = settings
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, values: Mapping[str, Any]) -> dict[str, Any]:
        _ensure_setup_admin(actor)
        cleaned = clean_settings(values)
        with self._uow:
            before = self._settings.all()
            check_windows({**before, **cleaned})
            changed = {key: value for key, value in cleaned.items() if before.get(key) != value}
            if changed:
                self._settings.set_many(changed)
                if any(SETTINGS_BY_KEY[key].in_lookups for key in changed):
                    self._settings.bump_lookups_version()
                self._audit.log(
                    AuditAction.UPDATE,
                    model=SETTING_MODEL,
                    changes=diff({key: before.get(key) for key in changed}, changed),
                )
            return {**before, **cleaned}


# --- Default data (SRS section 4, build-prompts section 1) -------------------------------

# How seed_defaults recognises a record it created before, active or deactivated: by these
# values. A deactivated default is never created again.
SEED_KEYS: Mapping[Table, tuple[str, ...]] = {
    Table.TERM: ("name",),
    Table.DEPARTMENT: ("name_en",),
    Table.CLINIC: ("number",),
    Table.CHAIR: ("clinic_id", "number"),
    Table.SESSION: ("clinic_id", "clinic_type", "order"),
    Table.CASE_TYPE: ("name_en",),
    Table.TOOTH_CODE: ("letter",),
    Table.MEDICAL_HISTORY_ITEM: ("question_en",),
    Table.SOFT_TISSUE_SITE: ("name_en",),
    Table.INDEX_DEFINITION: ("kind", "tooth", "surface"),
    Table.TREATMENT_TYPE: ("name_en",),
    Table.CHECKLIST_ITEM: ("name_en",),
    Table.FAULT_CATEGORY: ("name_en",),
}

# Tables in the order they are seeded: a record comes after the records it refers to.
SEED_ORDER: tuple[Table, ...] = (
    Table.TERM,
    Table.DEPARTMENT,
    Table.CLINIC,
    Table.SESSION,
    Table.CASE_TYPE,
    Table.TREATMENT_TYPE,
    Table.TOOTH_CODE,
    Table.MEDICAL_HISTORY_ITEM,
    Table.SOFT_TISSUE_SITE,
    Table.INDEX_DEFINITION,
    Table.CHECKLIST_ITEM,
    Table.FAULT_CATEGORY,
)

CHAIR_COUNT = "chair_count"  # in a clinic row: the chairs it gets, numbered from 1
REFERENCE_MARK = "@"  # "department_id@": {"name_en": "…"} refers to a record by its values


def _from_json(values: Mapping[str, Any]) -> dict[str, Any]:
    """Dates and times come as text in the seed file."""
    converted = dict(values)
    for key, value in values.items():
        if key.endswith("_date") and isinstance(value, str):
            converted[key] = date.fromisoformat(value)
        elif key.endswith("_time") and isinstance(value, str):
            converted[key] = time.fromisoformat(value)
    return converted


class SeedDefaults:
    """Loads the default lists and the Release 1 data (``python manage.py seed_defaults``).

    Safe to run again: a record that is already there (by ``SEED_KEYS``), active or
    deactivated, is left as it is, and a setting that is already set keeps its value. Records
    go through the same rules as the dashboard's. A term is made current only when no term is
    current yet. A default session whose hours the administrator already gave to another session
    is left out. Runs as the system, so the audit log shows no user.

    P1.5b: the seeded clinics' chairs that have no label are labelled with their number and,
    when they have no cell, placed on the floor plan in number order (2 x 6 by default).
    """

    def __init__(
        self,
        records: RecordRepository,
        terms: TermRepository,
        settings: SettingRepository,
        source: SeedSource,
        audit: AuditLogger,
        uow: UnitOfWork,
        *,
        clinics: ClinicRepository,
        chairs: ChairRepository,
    ) -> None:
        self._clinics = clinics
        self._chairs = chairs
        self._records = records
        self._terms = terms
        self._settings = settings
        self._source = source
        self._audit = audit
        self._writer = _RecordWriter(records, terms, settings, audit)
        self._uow = uow

    def execute(self) -> SeedReport:
        data = self._source.load()
        report = SeedReport()
        with self._uow:
            # First, before the lists below change the lookups version: a session being saved
            # takes the two in this order, and the other order could end in a deadlock.
            self._records.lock(Table.SESSION)
            for table in SEED_ORDER:
                for row in data.get(str(table), ()):
                    record_id = self._seed_row(table, row, report)
                    if table == Table.CLINIC and row.get(CHAIR_COUNT):
                        for number in range(1, int(row[CHAIR_COUNT]) + 1):
                            self._seed_values(
                                Table.CHAIR, {"clinic_id": record_id, "number": number}, report
                            )
                        self._label_chairs(record_id)
            self._seed_settings(data.get("settings", {}), report)
        return report

    def _seed_row(self, table: Table, row: Mapping[str, Any], report: SeedReport) -> int:
        values: dict[str, Any] = {}
        for key, value in _from_json(row).items():
            if key == CHAIR_COUNT:
                continue
            if key.endswith(REFERENCE_MARK):
                field = key.removesuffix(REFERENCE_MARK)
                values[field] = self._resolve(field, table, value)
            else:
                values[key] = value
        if table == Table.TERM and values.get("is_current") and self._terms.current():
            values["is_current"] = False
        return self._seed_values(table, values, report)

    def _seed_values(self, table: Table, values: dict[str, Any], report: SeedReport) -> int:
        key = {field: values.get(field) for field in SEED_KEYS[table]}
        existing = self._records.find(table, key)
        if existing is not None:
            report.existing[table.value] = report.existing.get(table.value, 0) + 1
            return existing
        try:
            record_id = self._writer.save(table, None, values)
        except SessionOverlapError as error:
            report.existing[table.value] = report.existing.get(table.value, 0) + 1
            return error.details["session_id"]
        report.created[table.value] = report.created.get(table.value, 0) + 1
        return record_id

    def _label_chairs(self, clinic_id: int) -> None:
        clinic = self._clinics.get(clinic_id)
        if clinic is None:
            return
        chairs = self._chairs.list_for_clinic([clinic_id], in_service_only=False)
        labels = self._chairs.labels_in_clinic(clinic_id)
        taken = {(c.layout_row, c.layout_col) for c in chairs if c.layout_row is not None}
        placements = []
        for chair in chairs:
            if chair.label:
                continue
            label = str(chair.number)
            if label in labels:
                continue
            row, col = chair.layout_row, chair.layout_col
            if row is None:
                cell = divmod(chair.number - 1, clinic.layout_cols)
                cell = (cell[0] + 1, cell[1] + 1)
                if cell[0] <= clinic.layout_rows and cell not in taken:
                    row, col = cell
                    taken.add(cell)
            placements.append(ChairPlacement(chair.id, label, row, col))
            labels[label] = chair.id
        if placements:
            self._chairs.arrange(clinic_id, clinic.layout_rows, clinic.layout_cols, placements)

    def _resolve(self, field: str, table: Table, key: Mapping[str, Any]) -> int:
        target = next(r.table for r in REFERENCES.get(table, ()) if r.field == field)
        record_id = self._records.find(target, key)
        if record_id is None:
            raise NotFoundError(details={"table": str(target), "key": dict(key)})
        return record_id

    def _seed_settings(self, settings: Mapping[str, Any], report: SeedReport) -> None:
        stored = self._settings.all()
        missing = clean_settings({k: v for k, v in settings.items() if k not in stored})
        if missing:
            check_windows({**stored, **missing})
            self._settings.set_many(missing)
            self._settings.bump_lookups_version()
            self._audit.log(AuditAction.CREATE, model=SETTING_MODEL, changes=diff({}, missing))
        report.created["setting"] = len(missing)
        report.existing["setting"] = len(settings) - len(missing)


# --- The key of a clinic's sensor PC (DB-25) ----------------------------------------------


class RenewSensorKey:
    """Gives the clinic a new key for uploading its sensor images and returns it. Only its
    hash is stored, so it is shown this once; the key before it stops working."""

    def __init__(self, clinics: ClinicRepository, audit: AuditLogger, uow: UnitOfWork) -> None:
        self._clinics = clinics
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, clinic_id: int) -> str:
        _ensure_setup_admin(actor)
        if self._clinics.get(clinic_id) is None:
            raise NotFoundError()
        if not self._clinics.sensor_bridges([clinic_id]):
            raise InvalidValueError(
                "sensor_number_required",
                _("Enter the clinic number typed in the sensor bridge."),
                "sensor_number",
            )
        key = new_key()
        with self._uow:
            self._clinics.set_sensor_key(clinic_id, hash_key(key))
            self._audit.log(RENEW_SENSOR_KEY, model=MODEL_NAMES[Table.CLINIC], object_id=clinic_id)
        return key
