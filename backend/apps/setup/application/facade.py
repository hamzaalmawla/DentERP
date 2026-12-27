"""The setup module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never setup's models or repositories. Every function takes and
returns ids and DTOs. A missing or inactive row raises ``NotFoundError`` (404 ``not_found``).
"""

from collections.abc import Sequence
from typing import TYPE_CHECKING, Any, Protocol, runtime_checkable

from apps.core.domain.errors import NotFoundError
from apps.setup.domain.sensor_keys import hash_key

from .dtos import (
    CaseKind,
    CaseTypeDTO,
    ChairDTO,
    ChairStatus,
    ChecklistItemDTO,
    ClinicDTO,
    ClinicType,
    DepartmentDTO,
    FaultCategoryDTO,
    IndexDefinitionDTO,
    MedicalHistoryItemDTO,
    SensorBridgeDTO,
    SessionDTO,
    SetChairStatusCommand,
    SoftTissueSiteDTO,
    TermDTO,
    ToothCodeDTO,
    TreatmentTypeDTO,
)

if TYPE_CHECKING:  # the facade file imports only its DTOs and core at run time (P0.5)
    from .ports import (
        ChairRepository,
        ClinicRepository,
        LookupRepository,
        SettingRepository,
        TermRepository,
    )
    from .services import SetChairStatus


@runtime_checkable
class SetupFacade(Protocol):
    def current_term(self) -> TermDTO:
        """The one current term. ``NotFoundError`` when none is marked current.

        (Setup owns the Term table, so ``current_term`` is here, not in academics.)
        """
        ...

    def list_terms(self) -> Sequence[TermDTO]:
        """Active terms, newest first (P1.2: the term of a course or an enrollment)."""
        ...

    def get_department(self, department_id: int) -> DepartmentDTO: ...

    def list_departments(self) -> Sequence[DepartmentDTO]:
        """Active departments, by Arabic name (the department of a user, DB-02)."""
        ...

    def get_clinic(self, clinic_id: int) -> ClinicDTO: ...

    def list_clinics(self, *, type: ClinicType | None = None) -> Sequence[ClinicDTO]:
        """Active clinics, ordered by number; only those of ``type`` when given."""
        ...

    def sensor_bridges(self, clinic_ids: Sequence[int]) -> Sequence[SensorBridgeDTO]:
        """The X-ray sensor bridges of these clinics, by clinic number: active clinics with a
        sensor number and pairing code; others are left out. The pairing code is a secret:
        the caller decides who may read it (scheduling: seated students and supervisors)."""
        ...

    def clinic_of_sensor_key(self, key: str) -> int | None:
        """The clinic whose PC uploads sensor images with this key; ``None`` for a wrong or
        replaced key, and for a clinic that is deactivated or has no sensor any more."""
        ...

    def get_chair(self, chair_id: int) -> ChairDTO: ...

    def list_chairs(self, clinic_id: int, *, in_service_only: bool = False) -> Sequence[ChairDTO]:
        """The clinic's active chairs by number. ``in_service_only`` leaves out chairs that are
        out of service, which may not be given to students (BR-12)."""
        ...

    def set_chair_status(
        self, chair_id: int, status: ChairStatus, *, reason: str, by_user_id: int | None
    ) -> ChairDTO:
        """Put a chair in or out of service and write its history (MT-07, BR-12).

        ``reason`` is required (``reason_required``). ``by_user_id`` is ``None`` when the
        system does it (a ticket in a blocking category). Setting the status it already has
        changes nothing.
        """
        ...

    def list_sessions(self, clinic_id: int) -> Sequence[SessionDTO]:
        """The sessions of the clinic's day in order: its own, or those of its clinic type."""
        ...

    def get_case_type(self, case_type_id: int) -> CaseTypeDTO: ...

    def list_case_types(self, *, kind: CaseKind | None = None) -> Sequence[CaseTypeDTO]:
        """Active case types in their order; only those of ``kind`` when given (P1.2:
        a course's case requirements and step templates)."""
        ...

    def get_treatment_type(self, treatment_type_id: int) -> TreatmentTypeDTO: ...

    def get_fault_category(self, category_id: int) -> FaultCategoryDTO: ...

    def list_fault_categories(self) -> Sequence[FaultCategoryDTO]:
        """P1.9: active fault categories in their order (reporting a fault on the
        dashboard)."""
        ...

    def list_checklist_items(self) -> Sequence[ChecklistItemDTO]:
        """The chair round checklist, in order (F6/F18)."""
        ...

    def list_tooth_codes(self) -> Sequence[ToothCodeDTO]:
        """P1.4: the dental chart codes, in order (a diagnosis' tooth findings)."""
        ...

    def list_medical_history_items(self) -> Sequence[MedicalHistoryItemDTO]:
        """P1.4: the medical history questions in order, with their answer type and whether a
        positive answer is an alert (US-12)."""
        ...

    def list_soft_tissue_sites(self) -> Sequence[SoftTissueSiteDTO]:
        """P1.4: the soft tissue sites of F1, in order."""
        ...

    def list_index_definitions(self) -> Sequence[IndexDefinitionDTO]:
        """P1.4: the calculus and plaque index surfaces in order, each with its score range."""
        ...

    def get_setting(self, key: str, default: Any = None) -> Any:
        """A ``SystemSetting`` value (JSON), or ``default`` when the key is not set."""
        ...

    def get_lookups_version(self) -> int:
        """A number that changes whenever any lookup list changes; the app re-downloads
        ``/lookups/`` when it differs from its cached one."""
        ...

    def bump_lookups_version(self) -> int:
        """P1.15: add one to the lookups version and return it. For a list another module keeps
        in ``/lookups/`` (academics' grading schemes); call it in the unit of work of the
        change."""
        ...

    def chair_layout_version(self, clinic_id: int | None = None) -> str:
        """P1.5b: text that changes whenever a chair (of the clinic, or of any clinic), its
        status, its label or cell, or a floor plan changes: part of the live chair board's
        ETag."""
        ...


class SetupFacadeService:
    """The setup facade the container hands out. Missing and deactivated rows raise
    ``NotFoundError``."""

    def __init__(
        self,
        *,
        terms: "TermRepository",
        clinics: "ClinicRepository",
        chairs: "ChairRepository",
        lookups: "LookupRepository",
        settings: "SettingRepository",
        set_chair_status: "SetChairStatus",
    ) -> None:
        self._terms = terms
        self._clinics = clinics
        self._chairs = chairs
        self._lookups = lookups
        self._settings = settings
        self._set_chair_status = set_chair_status

    def current_term(self) -> TermDTO:
        return _found(self._terms.current())

    def list_terms(self) -> Sequence[TermDTO]:
        return tuple(self._terms.list())

    def get_department(self, department_id: int) -> DepartmentDTO:
        return _found(self._lookups.department(department_id))

    def list_departments(self) -> Sequence[DepartmentDTO]:
        return tuple(self._lookups.departments())

    def get_clinic(self, clinic_id: int) -> ClinicDTO:
        return _found(self._clinics.get(clinic_id))

    def list_clinics(self, *, type: ClinicType | None = None) -> Sequence[ClinicDTO]:
        return tuple(self._clinics.list(type=type))

    def sensor_bridges(self, clinic_ids: Sequence[int]) -> Sequence[SensorBridgeDTO]:
        return tuple(self._clinics.sensor_bridges(clinic_ids)) if clinic_ids else ()

    def clinic_of_sensor_key(self, key: str) -> int | None:
        return self._clinics.by_sensor_key(hash_key(key)) if key.strip() else None

    def get_chair(self, chair_id: int) -> ChairDTO:
        return _found(self._chairs.get(chair_id))

    def list_chairs(self, clinic_id: int, *, in_service_only: bool = False) -> Sequence[ChairDTO]:
        return tuple(self._chairs.list_for_clinic([clinic_id], in_service_only=in_service_only))

    def set_chair_status(
        self, chair_id: int, status: ChairStatus, *, reason: str, by_user_id: int | None
    ) -> ChairDTO:
        return self._set_chair_status.execute(
            SetChairStatusCommand(chair_id, status, reason, by_user_id)
        )

    def list_sessions(self, clinic_id: int) -> Sequence[SessionDTO]:
        return tuple(self._lookups.sessions_for(self.get_clinic(clinic_id)))

    def get_case_type(self, case_type_id: int) -> CaseTypeDTO:
        return _found(self._lookups.case_type(case_type_id))

    def list_case_types(self, *, kind: CaseKind | None = None) -> Sequence[CaseTypeDTO]:
        return tuple(self._lookups.case_types(kind=kind))

    def get_treatment_type(self, treatment_type_id: int) -> TreatmentTypeDTO:
        return _found(self._lookups.treatment_type(treatment_type_id))

    def get_fault_category(self, category_id: int) -> FaultCategoryDTO:
        return _found(self._lookups.fault_category(category_id))

    def list_fault_categories(self) -> Sequence[FaultCategoryDTO]:
        return tuple(self._lookups.fault_categories())

    def list_checklist_items(self) -> Sequence[ChecklistItemDTO]:
        return tuple(self._lookups.checklist_items())

    def list_tooth_codes(self) -> Sequence[ToothCodeDTO]:
        return tuple(self._lookups.tooth_codes())

    def list_medical_history_items(self) -> Sequence[MedicalHistoryItemDTO]:
        return tuple(self._lookups.medical_history_items())

    def list_soft_tissue_sites(self) -> Sequence[SoftTissueSiteDTO]:
        return tuple(self._lookups.soft_tissue_sites())

    def list_index_definitions(self) -> Sequence[IndexDefinitionDTO]:
        return tuple(self._lookups.index_definitions())

    def get_setting(self, key: str, default: Any = None) -> Any:
        value = self._settings.get(key)
        return default if value is None else value

    def get_lookups_version(self) -> int:
        return self._settings.lookups_version()

    def bump_lookups_version(self) -> int:
        return self._settings.bump_lookups_version()

    def chair_layout_version(self, clinic_id: int | None = None) -> str:
        return self._chairs.layout_version(clinic_id)


def _found[T](item: T | None) -> T:
    if item is None:
        raise NotFoundError()
    return item
