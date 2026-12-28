"""In-memory adapters of the patients repository ports, for this module's service tests.

One ``InMemoryPatientsStore`` holds every table and hands out the repositories, so a patient
registered through ``RegisterPatient`` is read back by the queries and the facade:

    store = InMemoryPatientsStore()
    RegisterPatient(store.patients, store.numbers, clock, audit, uow).execute(actor, command)
    store.patients.get(1)

The scope and search rules are the same as the ORM adapters' (``infrastructure.repositories``).
"""

import itertools
from collections.abc import Mapping, Sequence
from dataclasses import dataclass, field, replace
from datetime import UTC, date, datetime
from typing import Any
from zoneinfo import ZoneInfo

from apps.patients.application.dtos import (
    AssignmentDTO,
    AssignmentPurpose,
    PatientDTO,
    PatientPage,
    PatientScope,
    PatientSummaryDTO,
    QueueEntryDTO,
    QueueStatus,
    Sex,
    TransferDTO,
)
from apps.patients.domain.patient import (
    format_file_no,
    normalize_name,
    normalize_national_id,
    normalize_phone,
    single_spaces,
    to_ascii_digits,
)

CLINIC_TIME_ZONE = ZoneInfo("Asia/Damascus")


@dataclass
class _Patient:
    dto: PatientDTO
    name_normalized: str
    phone_normalized: str


@dataclass
class InMemoryPatientsStore:
    now: datetime = field(default_factory=lambda: datetime(2026, 12, 1, 9, 0, tzinfo=UTC))
    patient_rows: dict[int, _Patient] = field(default_factory=dict)
    assignment_rows: dict[int, AssignmentDTO] = field(default_factory=dict)
    queue_rows: dict[int, dict[str, Any]] = field(default_factory=dict)
    transfer_rows: list[TransferDTO] = field(default_factory=list)
    counters: dict[int, int] = field(default_factory=dict)
    _ids: Any = field(default_factory=lambda: itertools.count(1))

    def __post_init__(self) -> None:
        self.patients = InMemoryPatientRepository(self)
        self.numbers = InMemoryFileNumberGenerator(self)
        self.assignments = InMemoryAssignmentRepository(self)
        self.queue = InMemoryDiagnosisQueueRepository(self)
        self.transfers = InMemoryTransferRepository(self)

    def next_id(self) -> int:
        return next(self._ids)

    # --- Scope (the same rule as ``repositories.scope_filter``) ------------------------------

    def in_scope(self, scope: PatientScope, patient_id: int) -> bool:
        if scope.everything:
            return True
        assigned = {
            a.student_id
            for a in self.assignment_rows.values()
            if a.patient_id == patient_id and a.active
        }
        queued = {q["clinic_id"] for q in self.queue_rows.values() if q["patient_id"] == patient_id}
        return bool(
            (scope.student_id is not None and scope.student_id in assigned)
            or (queued & scope.clinic_ids)
            or (assigned & scope.student_ids)
        )


class InMemoryPatientRepository:
    def __init__(self, store: InMemoryPatientsStore) -> None:
        self._store = store

    def _active(self) -> list[_Patient]:
        return [row for row in self._store.patient_rows.values() if row.dto.is_active]

    def get(self, patient_id: int) -> PatientDTO | None:
        row = self._store.patient_rows.get(patient_id)
        return row.dto if row and row.dto.is_active else None

    def summaries(self, patient_ids: Sequence[int]) -> Sequence[PatientSummaryDTO]:
        return [
            row.dto.summary()
            for pk in sorted(set(patient_ids))
            if (row := self._store.patient_rows.get(pk)) and row.dto.is_active
        ]

    def with_national_id(
        self, national_id: str, *, exclude_id: int | None = None
    ) -> PatientSummaryDTO | None:
        for row in self._store.patient_rows.values():
            if row.dto.national_id == national_id and row.dto.id != exclude_id:
                return row.dto.summary()
        return None

    def same_name_and_phone(
        self, name_normalized: str, phone_normalized: str, *, exclude_id: int | None = None
    ) -> Sequence[PatientSummaryDTO]:
        return [
            row.dto.summary()
            for row in sorted(self._active(), key=lambda r: r.dto.file_no)
            if (row.name_normalized, row.phone_normalized) == (name_normalized, phone_normalized)
            and row.dto.id != exclude_id
        ]

    def create(self, values: Mapping[str, Any]) -> PatientDTO:
        patient_id = self._store.next_id()
        dto = PatientDTO(
            id=patient_id,
            file_no=values["file_no"],
            full_name=values["full_name"],
            sex=Sex(values["sex"]),
            registered_at=self._store.now,
            date_of_birth=values.get("date_of_birth"),
            national_id=values.get("national_id"),
            phone=values.get("phone", ""),
            job=values.get("job", ""),
            address=values.get("address", ""),
        )
        self._store.patient_rows[patient_id] = _Patient(
            dto, values["name_normalized"], values["phone_normalized"]
        )
        return dto

    def update(self, patient_id: int, values: Mapping[str, Any]) -> PatientDTO:
        row = self._store.patient_rows[patient_id]
        changes = {
            name: (Sex(value) if name == "sex" else value)
            for name, value in values.items()
            if name
            in ("full_name", "sex", "date_of_birth", "national_id", "phone", "job", "address")
        }
        row.dto = replace(row.dto, **changes)
        row.name_normalized = values.get("name_normalized", row.name_normalized)
        row.phone_normalized = values.get("phone_normalized", row.phone_normalized)
        return row.dto

    def registered_count(self, from_day: date, to_day: date) -> int:
        return sum(
            1
            for row in self._active()
            if from_day <= row.dto.registered_at.astimezone(CLINIC_TIME_ZONE).date() <= to_day
        )

    def search(self, scope: PatientScope, text: str, offset: int, limit: int) -> PatientPage:
        rows = [
            row
            for row in self._active()
            if self._store.in_scope(scope, row.dto.id) and _matches(row, text)
        ]
        rows.sort(key=lambda r: (r.dto.registered_at, r.dto.id), reverse=True)
        return PatientPage(
            total=len(rows), items=tuple(row.dto for row in rows[offset : offset + limit])
        )

    def get_in_scope(self, scope: PatientScope, patient_id: int) -> PatientDTO | None:
        patient = self.get(patient_id)
        return patient if patient and self._store.in_scope(scope, patient_id) else None


def _matches(row: _Patient, text: str) -> bool:
    raw = single_spaces(to_ascii_digits(text))
    if not raw:
        return True
    digits = normalize_phone(raw)
    name = normalize_name(raw)
    return (
        raw in row.dto.file_no
        or bool(name and name in row.name_normalized)
        or bool(digits and digits in row.phone_normalized)
        or bool(digits and row.dto.national_id == normalize_national_id(raw))
    )


class InMemoryFileNumberGenerator:
    def __init__(self, store: InMemoryPatientsStore) -> None:
        self._store = store

    def next_file_no(self, year: int) -> str:
        self._store.counters[year] = self._store.counters.get(year, 0) + 1
        return format_file_no(year, self._store.counters[year])


class InMemoryAssignmentRepository:
    def __init__(self, store: InMemoryPatientsStore) -> None:
        self._store = store

    def active(
        self,
        patient_id: int,
        *,
        student_id: int | None = None,
        purpose: AssignmentPurpose | None = None,
        case_id: int | None = None,
        any_case: bool = True,
    ) -> Sequence[AssignmentDTO]:
        return [
            a
            for a in self._store.assignment_rows.values()
            if a.active
            and a.patient_id == patient_id
            and student_id in (None, a.student_id)
            and purpose in (None, a.purpose)
            and (a.case_id == case_id if not any_case else case_id in (None, a.case_id))
        ]

    def create(
        self,
        patient_id: int,
        student_id: int,
        purpose: AssignmentPurpose,
        case_id: int | None,
        at: datetime,
    ) -> AssignmentDTO:
        assignment = AssignmentDTO(
            id=self._store.next_id(),
            patient_id=patient_id,
            student_id=student_id,
            purpose=AssignmentPurpose(purpose),
            active=True,
            started_at=at,
            case_id=case_id,
        )
        self._store.assignment_rows[assignment.id] = assignment
        return assignment

    def end(self, assignment_id: int, at: datetime) -> AssignmentDTO:
        ended = replace(self._store.assignment_rows[assignment_id], active=False, ended_at=at)
        self._store.assignment_rows[assignment_id] = ended
        return ended


class InMemoryDiagnosisQueueRepository:
    def __init__(self, store: InMemoryPatientsStore) -> None:
        self._store = store

    def _dto(self, row: dict[str, Any]) -> QueueEntryDTO:
        patient = self._store.patient_rows[row["patient_id"]].dto
        return QueueEntryDTO(
            id=row["id"],
            patient=patient.summary(),
            clinic_id=row["clinic_id"],
            status=row["status"],
            sent_at=row["sent_at"],
            assigned_student_id=row.get("assigned_student_id"),
            assigned_at=row.get("assigned_at"),
            cancel_reason=row.get("cancel_reason"),
            cancelled_at=row.get("cancelled_at"),
        )

    def _rows(self) -> list[dict[str, Any]]:
        return [
            row
            for row in self._store.queue_rows.values()
            if self._store.patient_rows[row["patient_id"]].dto.is_active
        ]

    def get(self, entry_id: int, *, for_update: bool = False) -> QueueEntryDTO | None:
        row = next((r for r in self._rows() if r["id"] == entry_id), None)
        return self._dto(row) if row else None

    def waiting_entry(self, patient_id: int) -> QueueEntryDTO | None:
        for row in self._rows():
            if row["patient_id"] == patient_id and row["status"] == QueueStatus.WAITING:
                return self._dto(row)
        return None

    def create(self, patient_id: int, clinic_id: int, at: datetime) -> QueueEntryDTO:
        row = {
            "id": self._store.next_id(),
            "patient_id": patient_id,
            "clinic_id": clinic_id,
            "status": QueueStatus.WAITING,
            "sent_at": at,
        }
        self._store.queue_rows[row["id"]] = row
        return self._dto(row)

    def mark_assigned(
        self, entry_id: int, student_id: int, by_id: int, at: datetime
    ) -> QueueEntryDTO:
        row = self._store.queue_rows[entry_id]
        row.update(
            status=QueueStatus.ASSIGNED,
            assigned_student_id=student_id,
            assigned_by_id=by_id,
            assigned_at=at,
        )
        return self._dto(row)

    def assigned_entries(self, patient_id: int) -> Sequence[QueueEntryDTO]:
        rows = [
            row
            for row in self._rows()
            if row["patient_id"] == patient_id and row["status"] == QueueStatus.ASSIGNED
        ]
        rows.sort(key=lambda r: (r["sent_at"], r["id"]), reverse=True)
        return [self._dto(row) for row in rows]

    def mark_done(self, entry_id: int) -> QueueEntryDTO:
        row = self._store.queue_rows[entry_id]
        row["status"] = QueueStatus.DONE
        return self._dto(row)

    def mark_cancelled(self, entry_id: int, reason: str, by_id: int, at: datetime) -> QueueEntryDTO:
        row = self._store.queue_rows[entry_id]
        row.update(
            status=QueueStatus.CANCELLED,
            cancel_reason=reason,
            cancelled_by_id=by_id,
            cancelled_at=at,
        )
        return self._dto(row)

    def waiting_count(self, clinic_ids: Sequence[int] | None) -> int:
        return sum(
            1
            for row in self._rows()
            if row["status"] == QueueStatus.WAITING
            and (clinic_ids is None or row["clinic_id"] in clinic_ids)
        )

    def entries(
        self,
        *,
        clinic_ids: Sequence[int] | None = None,
        status: QueueStatus | None = None,
        sent_on: date | None = None,
    ) -> Sequence[QueueEntryDTO]:
        rows = [
            row
            for row in self._rows()
            if (clinic_ids is None or row["clinic_id"] in clinic_ids)
            and status in (None, row["status"])
            and (sent_on is None or row["sent_at"].astimezone(CLINIC_TIME_ZONE).date() == sent_on)
        ]
        return [self._dto(row) for row in sorted(rows, key=lambda r: (r["sent_at"], r["id"]))]


class InMemoryTransferRepository:
    def __init__(self, store: InMemoryPatientsStore) -> None:
        self._store = store

    def create(
        self,
        patient_id: int,
        from_student_id: int,
        to_student_id: int,
        reason: str,
        by_id: int,
        at: datetime,
        moved_case_ids: Sequence[int],
    ) -> TransferDTO:
        transfer = TransferDTO(
            id=self._store.next_id(),
            patient_id=patient_id,
            from_student_id=from_student_id,
            to_student_id=to_student_id,
            reason=reason,
            by_id=by_id,
            at=at,
            moved_case_ids=tuple(moved_case_ids),
        )
        self._store.transfer_rows.append(transfer)
        return transfer
