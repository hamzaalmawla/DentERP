"""Ports of the patients module. Adapters: ``infrastructure/``; fakes: ``testing/stores.py``.

Repository ports return DTOs. Reads that depend on the user take a ``PatientScope`` (built by
``queries.ResolveScope``), so the scope rule is applied the same way by the ORM and by the
fakes. Other modules are reached through their facades only.
"""

from collections.abc import Mapping, Sequence
from datetime import date, datetime
from typing import Any, Protocol, runtime_checkable

from apps.academics.application.facade import AcademicsFacade
from apps.accounts.application.facade import AccountsFacade
from apps.core.application.ports import AuditLogger, Clock, Notifier, UnitOfWork
from apps.diagnosis.application.facade import DiagnosisFacade
from apps.setup.application.facade import SetupFacade
from apps.workcards.application.facade import WorkcardsFacade

from .dtos import (
    AssignmentDTO,
    AssignmentPurpose,
    PatientDTO,
    PatientPage,
    PatientScope,
    PatientSummaryDTO,
    QueueEntryDTO,
    QueueStatus,
    TransferDTO,
)

__all__ = [
    "AcademicsFacade",  # supervisor scope; a student's courses in a diagnosis clinic
    "AccountsFacade",  # students (assign, transfer)
    "AssignmentRepository",
    "AuditLogger",
    "Clock",
    "DiagnosisFacade",  # medical alerts on the patient record; transfer_in_progress (SV-09)
    "DiagnosisQueueRepository",
    "FileNumberGenerator",
    "Notifier",  # the student given or transferred a patient (SYS-03)
    "PatientRepository",
    "SetupFacade",  # diagnosis clinics
    "TransferRepository",
    "UnitOfWork",
    "WorkcardsFacade",  # transfer_open_cases
]


@runtime_checkable
class PatientRepository(Protocol):
    """The patient aggregate's details. Values are named as in ``PatientDetails`` plus
    ``file_no``, ``name_normalized`` and ``phone_normalized``."""

    def get(self, patient_id: int) -> PatientDTO | None:
        """An active patient."""
        ...

    def summaries(self, patient_ids: Sequence[int]) -> Sequence[PatientSummaryDTO]:
        """P1.16: the active patients among the ids, in one query; others are left out."""
        ...

    def with_national_id(
        self, national_id: str, *, exclude_id: int | None = None
    ) -> PatientSummaryDTO | None:
        """The patient (active or not) holding this national ID."""
        ...

    def same_name_and_phone(
        self, name_normalized: str, phone_normalized: str, *, exclude_id: int | None = None
    ) -> Sequence[PatientSummaryDTO]:
        """Active patients with this normalized name and phone (the duplicate warning)."""
        ...

    def create(self, values: Mapping[str, Any]) -> PatientDTO: ...

    def update(self, patient_id: int, values: Mapping[str, Any]) -> PatientDTO: ...

    def registered_count(self, from_day: date, to_day: date) -> int:
        """Patients registered on these days (clinic time zone), both included."""
        ...

    def search(self, scope: PatientScope, text: str, offset: int, limit: int) -> PatientPage:
        """Active patients in scope whose file number, national ID, name or phone matches
        ``text`` (all when it is empty), newest first."""
        ...

    def get_in_scope(self, scope: PatientScope, patient_id: int) -> PatientDTO | None: ...


@runtime_checkable
class FileNumberGenerator(Protocol):
    def next_file_no(self, year: int) -> str:
        """The next file number of the year, e.g. ``2026-000123``: no gaps, no duplicates,
        safe under concurrent registrations (the caller's transaction holds the counter)."""
        ...


@runtime_checkable
class AssignmentRepository(Protocol):
    def active(
        self,
        patient_id: int,
        *,
        student_id: int | None = None,
        purpose: AssignmentPurpose | None = None,
        case_id: int | None = None,
        any_case: bool = True,
    ) -> Sequence[AssignmentDTO]:
        """The patient's active assignments matching the filters. With ``any_case=False``,
        ``case_id`` is matched exactly (``None`` means no case)."""
        ...

    def create(
        self,
        patient_id: int,
        student_id: int,
        purpose: AssignmentPurpose,
        case_id: int | None,
        at: datetime,
    ) -> AssignmentDTO: ...

    def end(self, assignment_id: int, at: datetime) -> AssignmentDTO: ...


@runtime_checkable
class DiagnosisQueueRepository(Protocol):
    def get(self, entry_id: int, *, for_update: bool = False) -> QueueEntryDTO | None: ...

    def waiting_entry(self, patient_id: int) -> QueueEntryDTO | None: ...

    def create(self, patient_id: int, clinic_id: int, at: datetime) -> QueueEntryDTO: ...

    def mark_assigned(
        self, entry_id: int, student_id: int, by_id: int, at: datetime
    ) -> QueueEntryDTO: ...

    def mark_cancelled(
        self, entry_id: int, reason: str, by_id: int, at: datetime
    ) -> QueueEntryDTO: ...

    def waiting_count(self, clinic_ids: Sequence[int] | None) -> int: ...

    def assigned_entries(self, patient_id: int) -> Sequence[QueueEntryDTO]:
        """The patient's entries given to a student and not done yet, newest first."""
        ...

    def mark_done(self, entry_id: int) -> QueueEntryDTO: ...

    def entries(
        self,
        *,
        clinic_ids: Sequence[int] | None = None,
        status: QueueStatus | None = None,
        sent_on: date | None = None,
    ) -> Sequence[QueueEntryDTO]:
        """Active entries of active patients, oldest first, filtered by clinic, status and the
        day they were sent (clinic time zone)."""
        ...


@runtime_checkable
class TransferRepository(Protocol):
    def create(
        self,
        patient_id: int,
        from_student_id: int,
        to_student_id: int,
        reason: str,
        by_id: int,
        at: datetime,
        moved_case_ids: Sequence[int],
    ) -> TransferDTO: ...
