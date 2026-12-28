"""What the patients module gives other modules and its adapters. Frozen dataclasses only.

None of these hold clinical data, so reception may see every one of them (design section 8).
The medical alerts of a patient's record come from the diagnosis module (``PatientRecordDTO``).
"""

from dataclasses import dataclass, field
from datetime import date, datetime

from apps.diagnosis.application.dtos import MedicalAlertDTO
from apps.patients.domain.patient import PatientDetails
from apps.patients.domain.values import AssignmentPurpose, QueueStatus, Sex

__all__ = [
    "AssignmentDTO",
    "AssignmentPurpose",
    "NamedAssignmentDTO",
    "PatientDTO",
    "PatientDetails",
    "PatientPage",
    "PatientRecordDTO",
    "PatientScope",
    "PatientSummaryDTO",
    "QueueEntryDTO",
    "QueueStatus",
    "Sex",
    "TransferDTO",
]


@dataclass(frozen=True, slots=True)
class PatientSummaryDTO:
    id: int
    file_no: str
    full_name: str
    sex: Sex
    date_of_birth: date | None = None
    phone: str = ""


@dataclass(frozen=True, slots=True)
class AssignmentDTO:
    """A student's access to a patient, for diagnosis or for treatment (BR-03)."""

    id: int
    patient_id: int
    student_id: int
    purpose: AssignmentPurpose
    active: bool
    started_at: datetime
    case_id: int | None = None
    ended_at: datetime | None = None


@dataclass(frozen=True, slots=True)
class NamedAssignmentDTO(AssignmentDTO):
    """P1.17: an assignment with its student's names, as the patient record shows it. Empty
    strings when the student cannot be read."""

    student_name_ar: str = ""
    student_name_en: str = ""


@dataclass(frozen=True, slots=True)
class StudentChoiceDTO:
    """A student a supervisor may choose on the dashboard (DB-21), with their progress in the
    clinic's course where it matters (assigning from a queue)."""

    id: int
    name_ar: str
    name_en: str
    university_id: str | None
    completed: int = 0
    required: int = 0


@dataclass(frozen=True, slots=True)
class TransferChoicesDTO:
    """The students who have the patient now, and the ones the supervisor may give them to."""

    current: tuple[StudentChoiceDTO, ...]
    others: tuple[StudentChoiceDTO, ...]


# --- Patients' own reads ---------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class PatientDTO:
    """A patient's personal details (DB-08). No clinical data."""

    id: int
    file_no: str
    full_name: str
    sex: Sex
    registered_at: datetime
    date_of_birth: date | None = None
    national_id: str | None = None
    phone: str = ""
    job: str = ""
    address: str = ""
    is_active: bool = True

    def summary(self) -> PatientSummaryDTO:
        return PatientSummaryDTO(
            self.id, self.file_no, self.full_name, self.sex, self.date_of_birth, self.phone
        )


@dataclass(frozen=True, slots=True)
class PatientPage:
    """One page of a patient list: the rows and how many match in all. ``alerts`` holds the
    medical alerts of the rows that have any (P1.4, shown first, ST-03); never for reception."""

    total: int
    items: tuple[PatientDTO, ...] = ()
    alerts: dict[int, tuple[MedicalAlertDTO, ...]] = field(default_factory=dict)


@dataclass(frozen=True, slots=True)
class PatientRecordDTO:
    """``GET /patients/{id}/``: the details, the medical alerts first (ST-03, US-12) and the
    patient's active assignments."""

    patient: PatientDTO
    alerts: tuple[MedicalAlertDTO, ...] = ()
    assignments: tuple[AssignmentDTO, ...] = ()


@dataclass(frozen=True, slots=True)
class QueueEntryDTO:
    """A patient in a diagnosis clinic's waiting queue (DB-09, SV-03)."""

    id: int
    patient: PatientSummaryDTO
    clinic_id: int
    status: QueueStatus
    sent_at: datetime
    assigned_student_id: int | None = None
    assigned_at: datetime | None = None
    cancel_reason: str | None = None
    cancelled_at: datetime | None = None


@dataclass(frozen=True, slots=True)
class TransferDTO:
    """SV-09: a patient moved from one student to another, with the reason."""

    id: int
    patient_id: int
    from_student_id: int
    to_student_id: int
    reason: str
    by_id: int
    at: datetime
    moved_case_ids: tuple[int, ...] = ()


@dataclass(frozen=True, slots=True)
class PatientScope:
    """The patients one user may see (design section 8), as the repositories filter them.

    - ``everything``: reception, management and the system administrator.
    - ``student_id``: a student sees the patients with an active assignment to them.
    - ``clinic_ids`` and ``student_ids``: a supervisor sees the patients sent to their clinics'
      queues and the patients assigned to the students of their courses and clinics.
    An empty scope sees nothing.
    """

    everything: bool = False
    student_id: int | None = None
    clinic_ids: frozenset[int] = field(default_factory=frozenset)
    student_ids: frozenset[int] = field(default_factory=frozenset)

    @property
    def is_empty(self) -> bool:
        return not (self.everything or self.student_id or self.clinic_ids or self.student_ids)
