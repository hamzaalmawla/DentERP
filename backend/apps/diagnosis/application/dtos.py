"""What the diagnosis module gives other modules and its adapters. Frozen dataclasses only."""

from dataclasses import dataclass
from datetime import datetime

from apps.diagnosis.domain.f1 import (
    F1Changes,
    HistoryAnswer,
    IndexScore,
    PlanEntry,
    SoftTissueFinding,
    ToothFinding,
)
from apps.diagnosis.domain.values import DiagnosisStatus, PlanItemStatus

__all__ = [
    "DiagnosisDTO",
    "DiagnosisStatus",
    "DiagnosisSummaryDTO",
    "DiagnosisSupervisorDTO",
    "DiagnosisToReferDTO",
    "F1Changes",
    "HistoryAnswer",
    "IndexScore",
    "MedicalAlertDTO",
    "PlanEntry",
    "PlanItemDTO",
    "PlanItemStatus",
    "SoftTissueFinding",
    "ToothFinding",
]


@dataclass(frozen=True, slots=True)
class DiagnosisSummaryDTO:
    """A diagnosis without its F1 sections: enough for queues, links and scope checks."""

    id: int
    patient_id: int
    student_id: int
    clinic_id: int
    status: DiagnosisStatus
    version: int
    supervisor_id: int | None = None
    submitted_at: datetime | None = None
    approved_at: datetime | None = None


@dataclass(frozen=True, slots=True)
class DiagnosisSupervisorDTO:
    """A supervisor the student may send the diagnosis to (ST-06)."""

    id: int
    name_ar: str
    name_en: str


@dataclass(frozen=True, slots=True)
class DiagnosisToReferDTO:
    """SV-05: an approved diagnosis with plan items still to refer, and whose it is."""

    id: int
    patient_id: int
    patient_name: str
    patient_file_no: str
    clinic_id: int
    approved_at: datetime | None
    items_to_refer: int


@dataclass(frozen=True, slots=True)
class PlanItemDTO:
    """One treatment of an approved plan, referred to ``department_id``."""

    id: int
    diagnosis_id: int
    patient_id: int
    treatment_type_id: int
    department_id: int
    status: PlanItemStatus
    teeth: tuple[int, ...] = ()
    note: str = ""


@dataclass(frozen=True, slots=True)
class MedicalAlertDTO:
    """A medical history answer marked as an alert, for the patient's red banner."""

    item_id: int
    question_ar: str
    question_en: str
    details: str = ""


@dataclass(frozen=True, slots=True)
class DiagnosisDTO:
    """A diagnosis with every F1 section (``GET /diagnoses/{id}/``, the dashboard).

    ``version`` counts the patient's diagnoses (1, 2, …); ``previous_id`` is the one before
    it. ``supervisor_id`` is the supervisor it was sent to, then the one who approved it.
    """

    id: int
    patient_id: int
    student_id: int
    clinic_id: int
    status: DiagnosisStatus
    version: int
    created_at: datetime
    previous_id: int | None = None
    supervisor_id: int | None = None
    chief_complaint: str = ""
    soft_tissue_notes: str = ""
    xray_findings: str = ""
    xray_media_ids: tuple[int, ...] = ()
    diagnosis_text: str = ""
    return_comment: str = ""
    submitted_at: datetime | None = None
    approved_at: datetime | None = None
    returned_at: datetime | None = None
    medical_history: tuple[HistoryAnswer, ...] = ()
    tooth_findings: tuple[ToothFinding, ...] = ()
    soft_tissue_findings: tuple[SoftTissueFinding, ...] = ()
    index_scores: tuple[IndexScore, ...] = ()
    plan_items: tuple[PlanItemDTO, ...] = ()

    def summary(self) -> DiagnosisSummaryDTO:
        return DiagnosisSummaryDTO(
            id=self.id,
            patient_id=self.patient_id,
            student_id=self.student_id,
            clinic_id=self.clinic_id,
            status=self.status,
            version=self.version,
            supervisor_id=self.supervisor_id,
            submitted_at=self.submitted_at,
            approved_at=self.approved_at,
        )
