"""Ports of the setup module. Adapters: ``infrastructure/``; fakes: ``testing/``.

Read ports return DTOs. ``RecordRepository`` is the write side of the configuration records
(``domain.records.Table``): it stores the plain values the services have checked. The shared
ports (clock, audit log, unit of work) come from core. Setup reads other modules through their
facades: ``AcademicsFacade`` for the grading schemes in ``GET /lookups/`` (P1.15,
ADR-DS9AA4EBQNDGB), ``PatientsFacade`` and ``SchedulingFacade`` for who is in a clinic before it is
deleted.
"""

from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from datetime import datetime
from typing import Any, Protocol, runtime_checkable

from apps.academics.application.facade import AcademicsFacade
from apps.core.application.ports import AuditLogger, Clock, UnitOfWork
from apps.patients.application.facade import PatientsFacade
from apps.scheduling.application.facade import SchedulingFacade
from apps.setup.domain.records import Table

from .dtos import (
    CaseKind,
    CaseTypeDTO,
    ChairDTO,
    ChairPlacement,
    ChairStatus,
    ChairStatusChangeDTO,
    ChecklistItemDTO,
    ClinicDTO,
    ClinicType,
    DepartmentDTO,
    FaultCategoryDTO,
    IndexDefinitionDTO,
    LookupsDTO,
    MedicalHistoryItemDTO,
    SensorBridgeDTO,
    SessionDTO,
    SoftTissueSiteDTO,
    TermDTO,
    ToothCodeDTO,
    TreatmentTypeDTO,
)

__all__ = [
    "AcademicsFacade",
    "AuditLogger",
    "ChairRepository",
    "ClinicRepository",
    "Clock",
    "LookupRepository",
    "PatientsFacade",
    "RecordRepository",
    "SchedulingFacade",
    "SeedSource",
    "SettingRepository",
    "StoredRecord",
    "TermRepository",
    "UnitOfWork",
]


@dataclass(frozen=True, slots=True)
class StoredRecord:
    id: int
    values: dict[str, Any]
    is_active: bool


@runtime_checkable
class RecordRepository(Protocol):
    """Configuration records as plain values (the names of ``domain.records``)."""

    def get(self, table: Table, record_id: int, *, for_update: bool = False) -> StoredRecord | None:
        """The record, active or deactivated."""
        ...

    def is_active(self, table: Table, record_id: int) -> bool: ...

    def find(
        self, table: Table, values: Mapping[str, Any], *, exclude_id: int | None = None
    ) -> int | None:
        """The id of a record (active or deactivated) holding all these values."""
        ...

    def list_active(self, table: Table, values: Mapping[str, Any]) -> Sequence[StoredRecord]:
        """The active records holding all these values."""
        ...

    def lock(self, table: Table) -> None:
        """Hold, until the transaction ends, a lock on changes that a rule checks against the
        table's other records, so two of them at the same moment follow one another."""
        ...

    def create(self, table: Table, values: Mapping[str, Any]) -> int: ...

    def update(self, table: Table, record_id: int, values: Mapping[str, Any]) -> None: ...

    def set_active(self, table: Table, record_id: int, active: bool) -> None: ...


@runtime_checkable
class TermRepository(Protocol):
    def current(self) -> TermDTO | None: ...

    def list(self) -> Sequence[TermDTO]:
        """Active terms, newest first."""
        ...

    def clear_current(self, *, except_id: int | None) -> None:
        """No term but ``except_id`` stays current (one current term)."""
        ...


@runtime_checkable
class ClinicRepository(Protocol):
    def get(self, clinic_id: int) -> ClinicDTO | None: ...

    def list(self, *, type: ClinicType | None = None) -> Sequence[ClinicDTO]:
        """Active clinics, by number (2 before 10)."""
        ...

    def sensor_bridges(self, clinic_ids: Sequence[int]) -> Sequence[SensorBridgeDTO]:
        """The sensor bridges of these clinics: active clinics with a sensor, by number."""
        ...

    def by_sensor_key(self, key_hash: str) -> int | None:
        """The active clinic with a sensor whose upload key has this hash."""
        ...

    def set_sensor_key(self, clinic_id: int, key_hash: str) -> None: ...


@runtime_checkable
class ChairRepository(Protocol):
    """The chair aggregate: the chair and its status history. Only active chairs are found."""

    def get(self, chair_id: int, *, for_update: bool = False) -> ChairDTO | None: ...

    def list_for_clinic(
        self, clinic_ids: Sequence[int], *, in_service_only: bool
    ) -> Sequence[ChairDTO]:
        """Active chairs of these clinics, by clinic then number."""
        ...

    def set_status(
        self,
        chair_id: int,
        status: ChairStatus,
        *,
        reason: str,
        by_user_id: int | None,
        at: datetime,
    ) -> ChairDTO:
        """Store the new status and add a history row."""
        ...

    def history(self, chair_id: int) -> Sequence[ChairStatusChangeDTO]:
        """Status changes of the chair (active or deactivated), oldest first."""
        ...

    def next_number(self, clinic_id: int) -> int:
        """One more than the highest chair number of the clinic, deactivated chairs included."""
        ...

    def labels_in_clinic(self, clinic_id: int) -> dict[str, int]:
        """P1.5b: every label of the clinic's chairs, deactivated chairs included, with the
        chair that holds it."""
        ...

    def arrange(
        self, clinic_id: int, rows: int, cols: int, placements: Sequence[ChairPlacement]
    ) -> None:
        """P1.5b: store the clinic's floor plan size and each listed chair's label and cell.
        Checked by the service first."""
        ...

    def layout_version(self, clinic_id: int | None = None) -> str:
        """P1.5b: the newest change time of the chairs (of one clinic, or of all), their
        status history, their labels and cells and the clinics' floor plans, as text; the
        same text while nothing changed."""
        ...


@runtime_checkable
class LookupRepository(Protocol):
    """The configuration lists. Only active rows are found."""

    def department(self, department_id: int) -> DepartmentDTO | None: ...

    def departments(self) -> Sequence[DepartmentDTO]: ...

    def sessions_for(self, clinic: ClinicDTO) -> Sequence[SessionDTO]:
        """The clinic's own sessions, or else those of its clinic type, in order."""
        ...

    def case_type(self, case_type_id: int) -> CaseTypeDTO | None: ...

    def case_types(self, *, kind: CaseKind | None = None) -> Sequence[CaseTypeDTO]:
        """Active case types in their order; only those of ``kind`` when given."""
        ...

    def treatment_type(self, treatment_type_id: int) -> TreatmentTypeDTO | None: ...

    def fault_category(self, category_id: int) -> FaultCategoryDTO | None: ...

    def fault_categories(self) -> Sequence[FaultCategoryDTO]:
        """P1.9: active fault categories in their order."""
        ...

    def checklist_items(self) -> Sequence[ChecklistItemDTO]: ...

    def tooth_codes(self) -> Sequence[ToothCodeDTO]: ...

    def medical_history_items(self) -> Sequence[MedicalHistoryItemDTO]: ...

    def soft_tissue_sites(self) -> Sequence[SoftTissueSiteDTO]: ...

    def index_definitions(self) -> Sequence[IndexDefinitionDTO]: ...

    def lookup_lists(self) -> LookupsDTO:
        """Every list of ``GET /lookups/`` in order; ``version`` and ``settings`` are left
        empty for the caller to fill."""
        ...


@runtime_checkable
class SettingRepository(Protocol):
    def get(self, key: str) -> Any | None: ...

    def all(self) -> dict[str, Any]:
        """Every stored setting, the lookups version included."""
        ...

    def set_many(self, values: Mapping[str, Any]) -> None: ...

    def lookups_version(self) -> int: ...

    def bump_lookups_version(self) -> int:
        """Add one to the lookups version and return the new number; safe when two requests
        change lists at the same time."""
        ...


@runtime_checkable
class SeedSource(Protocol):
    """The default records (``seed_defaults``): for each table, the rows to create, in order.

    A row refers to another record by that record's key values, under ``"<field>@"`` (for
    example ``{"department_id@": {"name_en": "Endodontics"}}``); settings come under the
    ``"settings"`` key.
    """

    def load(self) -> Mapping[str, Any]: ...
