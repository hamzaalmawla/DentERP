"""Ports of the diagnosis module. Adapters: ``infrastructure/``; fakes: ``testing/stores.py``.

Repository ports return DTOs. Other modules are reached through their facades only.
"""

from collections.abc import Mapping, Sequence
from typing import Any, Protocol, runtime_checkable

from apps.academics.application.facade import AcademicsFacade
from apps.accounts.application.facade import AccountsFacade
from apps.core.application.ports import AuditLogger, Clock, Notifier, UnitOfWork
from apps.media.application.facade import MediaFacade
from apps.patients.application.facade import PatientsFacade
from apps.setup.application.facade import SetupFacade

from .dtos import (
    DiagnosisDTO,
    DiagnosisStatus,
    DiagnosisSummaryDTO,
    HistoryAnswer,
    IndexScore,
    PlanEntry,
    PlanItemDTO,
    PlanItemStatus,
    SoftTissueFinding,
    ToothFinding,
)

__all__ = [
    "AcademicsFacade",  # the clinics a supervisor works in (BR-07)
    "AccountsFacade",  # the chosen supervisor is a supervisor
    "AuditLogger",
    "Clock",
    "DiagnosisRepository",
    "MediaFacade",  # X-rays attached to the diagnosis
    "Notifier",
    "PatientsFacade",  # the assignment (BR-03), the queue entry and its clinic
    "PlanItemRepository",
    "SetupFacade",  # the F1 lists, treatment type → department
    "UnitOfWork",
]

# The scalar values ``DiagnosisRepository.create`` and ``update`` store, by name.
SCALAR_FIELDS = (
    "patient_id",
    "student_id",
    "clinic_id",
    "status",
    "version",
    "previous_id",
    "supervisor_id",
    "chief_complaint",
    "soft_tissue_notes",
    "xray_findings",
    "xray_media_ids",
    "diagnosis_text",
    "return_comment",
    "submitted_at",
    "approved_at",
    "returned_at",
)


@runtime_checkable
class DiagnosisRepository(Protocol):
    """The diagnosis aggregate with its F1 sections (plan items: ``PlanItemRepository``).
    Only active rows are read."""

    def get(self, diagnosis_id: int, *, for_update: bool = False) -> DiagnosisDTO | None: ...

    def get_summary(self, diagnosis_id: int) -> DiagnosisSummaryDTO | None: ...

    def summaries(self, diagnosis_ids: Sequence[int]) -> Sequence[DiagnosisSummaryDTO]:
        """P1.14: the diagnoses found among the ids, in one query and any order."""
        ...

    def of_patient(self, patient_id: int) -> Sequence[DiagnosisDTO]:
        """P1.14: the patient's diagnoses with their sections, newest version first."""
        ...

    def in_progress_for(self, patient_id: int) -> DiagnosisSummaryDTO | None:
        """BR-02: the patient's diagnosis that is a draft, submitted or returned."""
        ...

    def latest_for(
        self, patient_id: int, *, status: DiagnosisStatus | None = None
    ) -> DiagnosisDTO | None:
        """The patient's newest diagnosis (highest version), of ``status`` when given."""
        ...

    def create(self, values: Mapping[str, Any]) -> DiagnosisDTO:
        """A new diagnosis (``SCALAR_FIELDS``). ``diagnosis_in_progress`` (409) when the
        patient already has one in progress (the database's partial unique index)."""
        ...

    def update(self, diagnosis_id: int, values: Mapping[str, Any]) -> None:
        """Change scalar values (``SCALAR_FIELDS``)."""
        ...

    def replace_history(self, diagnosis_id: int, answers: Sequence[HistoryAnswer]) -> None: ...

    def replace_teeth(self, diagnosis_id: int, findings: Sequence[ToothFinding]) -> None: ...

    def replace_soft_tissue(
        self, diagnosis_id: int, findings: Sequence[SoftTissueFinding]
    ) -> None: ...

    def replace_indices(self, diagnosis_id: int, scores: Sequence[IndexScore]) -> None: ...

    def latest_answers(self, patient_ids: Sequence[int]) -> Mapping[int, Sequence[HistoryAnswer]]:
        """For each patient with a diagnosis: the medical history answers of their newest one
        (an approved one or the one in progress), in one query."""
        ...

    def submitted_in(self, clinic_ids: Sequence[int]) -> Sequence[DiagnosisSummaryDTO]:
        """Submitted diagnoses of these clinics, oldest submission first."""
        ...

    def submitted_count(self) -> int:
        """Submitted diagnoses of every clinic."""
        ...

    def to_refer_in(
        self, clinic_ids: Sequence[int], department_ids: Sequence[int]
    ) -> Sequence[tuple[DiagnosisSummaryDTO, int]]:
        """Approved diagnoses of these clinics with planned items of these departments, each
        with how many, oldest approval first; in one query."""
        ...


@runtime_checkable
class PlanItemRepository(Protocol):
    """Treatment plan items. Only active rows are read."""

    def get_many(self, plan_item_ids: Sequence[int]) -> Sequence[PlanItemDTO]:
        """The items found, in the order of the ids."""
        ...

    def of_diagnosis(self, diagnosis_id: int) -> Sequence[PlanItemDTO]: ...

    def set_status(
        self, plan_item_ids: Sequence[int], status: PlanItemStatus
    ) -> Sequence[PlanItemDTO]: ...

    def replace(
        self, diagnosis_id: int, entries: Sequence[tuple[PlanEntry, int]]
    ) -> Sequence[PlanItemDTO]:
        """The plan becomes ``entries`` (each with its department id): an entry with an id
        changes that item, one without is added as planned, and items left out are
        deactivated."""
        ...

    def copy(self, from_diagnosis_id: int, to_diagnosis_id: int) -> Sequence[PlanItemDTO]:
        """Copy the planned items to a new version, each remembering the item it copies."""
        ...

    def sources(self, diagnosis_id: int) -> Mapping[int, int]:
        """The diagnosis' items copied from an earlier version: item id → copied item id."""
        ...
