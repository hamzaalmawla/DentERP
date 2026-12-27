"""What the workcards module gives other modules and its adapters (P0.5 contract, P1.6).
Frozen dataclasses only."""

from dataclasses import dataclass
from datetime import datetime
from decimal import Decimal

from apps.workcards.domain.values import CaseStatus, StepStatus

__all__ = [
    "ApprovalItemDTO",
    "CaseDTO",
    "CaseDetailDTO",
    "CaseStatus",
    "CaseToCompleteDTO",
    "NamedStepDTO",
    "NamedWorkCardDTO",
    "ProgressDTO",
    "StepDTO",
    "StepStatus",
    "WaitingStepDTO",
    "WorkCardDTO",
    "WorkCardDetailDTO",
    "WorkCardProgressDTO",
]


@dataclass(frozen=True, slots=True)
class WorkCardDTO:
    """A student's work card for one enrollment (one course in one term). ``card_no`` is
    unique in the term."""

    id: int
    enrollment_id: int
    student_id: int
    course_id: int
    card_no: str
    term_id: int | None = None


@dataclass(frozen=True, slots=True)
class NamedWorkCardDTO(WorkCardDTO):
    """P1.14: a card with the names of its course and term, as the API answers it (ST-07: one
    card per course and term). Empty strings when they cannot be read."""

    course_name_ar: str = ""
    course_name_en: str = ""
    term_name: str = ""


@dataclass(frozen=True, slots=True)
class CaseDTO:
    """A patient treated on a work card. ``student_id`` is the card's student (the case's
    owner now); each step keeps the student who did it (BR-09)."""

    id: int
    work_card_id: int
    student_id: int
    patient_id: int
    case_type_id: int
    clinic_id: int
    status: CaseStatus
    tooth: int | None = None
    referral_id: int | None = None
    course_id: int | None = None
    exercise_no: int = 1
    completed_by_id: int | None = None
    completed_at: datetime | None = None
    created_at: datetime | None = None


@dataclass(frozen=True, slots=True)
class StepDTO:
    """One step of a case, copied from the course's step template when the case opened: its
    name, grading scheme and what it must be sent with stay as they were then.
    ``student_id`` is the student who submitted it (BR-09), ``supervisor_id`` the one who
    approved or returned it."""

    id: int
    case_id: int
    order: int
    template_id: int
    status: StepStatus
    student_id: int | None = None
    supervisor_id: int | None = None
    grade_value: Decimal | None = None
    grade_code: str | None = None
    submitted_at: datetime | None = None
    approved_at: datetime | None = None
    name_ar: str = ""
    name_en: str = ""
    grading_scheme_id: int | None = None
    photo_required: bool = False
    xray_required: bool = False
    note: str = ""
    comment: str = ""
    returned_at: datetime | None = None
    media_ids: tuple[int, ...] = ()


@dataclass(frozen=True, slots=True)
class NamedStepDTO(StepDTO):
    """P1.18: a step with the names of the supervisor who decided on it, as the API answers it
    (ST-08). Empty strings while nobody decided, or when the supervisor cannot be read."""

    supervisor_name_ar: str = ""
    supervisor_name_en: str = ""


@dataclass(frozen=True, slots=True)
class ProgressDTO:
    """Completed cases of one case type against the course's requirement (BR-09)."""

    case_type_id: int
    completed: int
    required: int


@dataclass(frozen=True, slots=True)
class WorkCardProgressDTO:
    work_card_id: int
    enrollment_id: int
    items: tuple[ProgressDTO, ...] = ()

    @property
    def completed(self) -> int:
        return sum(item.completed for item in self.items)

    @property
    def required(self) -> int:
        return sum(item.required for item in self.items)


# --- Read models of the API and the dashboard -----------------------------------------------


@dataclass(frozen=True, slots=True)
class CaseDetailDTO:
    """A case with its steps in order (``GET /cases/{id}/``, ST-08)."""

    case: CaseDTO
    steps: tuple[StepDTO, ...] = ()

    @property
    def ready_to_complete(self) -> bool:
        """Every step approved: a supervisor may confirm the case complete (SV-08)."""
        return self.case.status == CaseStatus.OPEN and all(
            step.status == StepStatus.APPROVED for step in self.steps
        )


@dataclass(frozen=True, slots=True)
class WorkCardDetailDTO:
    """A work card with its progress per case type and its cases with their steps and grades
    (ST-07, US-08)."""

    card: NamedWorkCardDTO
    progress: WorkCardProgressDTO
    cases: tuple[CaseDetailDTO, ...] = ()


@dataclass(frozen=True, slots=True)
class WaitingStepDTO:
    """A submitted step with its case, for the approvals queue."""

    step: StepDTO
    case: CaseDTO


@dataclass(frozen=True, slots=True)
class CaseToCompleteDTO:
    """An open case whose steps are all approved (``GET /cases/to-complete/``, SV-08): a
    supervisor still has to confirm it. ``approved_at`` is the time of the last approval; the
    names are empty when the patient or student is not found."""

    id: int
    clinic_id: int
    patient_id: int
    student_id: int
    last_step_id: int
    approved_at: datetime | None
    tooth: int | None = None
    patient_name: str = ""
    patient_file_no: str = ""
    student_name_ar: str = ""
    student_name_en: str = ""


@dataclass(frozen=True, slots=True)
class ApprovalItemDTO:
    """One line of the supervisor's approvals queue (``GET /approvals/``): a submitted
    diagnosis or a submitted step."""

    type: str  # "diagnosis" or "step"
    id: int
    patient_id: int
    student_id: int
    clinic_id: int
    submitted_at: datetime | None
    case_id: int | None = None
    step_order: int | None = None
    step_name_ar: str = ""
    step_name_en: str = ""
    # P1.16: names read in one batch per page; empty when the patient or user is not found.
    patient_name: str = ""
    patient_file_no: str = ""
    student_name_ar: str = ""
    student_name_en: str = ""
