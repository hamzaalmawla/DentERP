"""What the referrals module gives other modules (P0.5 contract, P1.7). Frozen dataclasses
only."""

from dataclasses import dataclass
from datetime import datetime

from apps.referrals.domain.values import OPEN_STATUSES, ReferralStatus
from apps.setup.application.dtos import ClinicDTO

__all__ = [
    "OPEN_STATUSES",
    "CandidateDTO",
    "NamedReferralDTO",
    "PlanItemChoiceDTO",
    "ReferralChoicesDTO",
    "ReferralDTO",
    "ReferralStatus",
]


@dataclass(frozen=True, slots=True)
class ReferralDTO:
    """Plan items of one approved diagnosis sent from one clinic to a treatment clinic."""

    id: int
    patient_id: int
    from_clinic_id: int
    to_clinic_id: int
    referred_by_id: int
    status: ReferralStatus
    plan_item_ids: tuple[int, ...]
    sent_at: datetime
    assigned_student_id: int | None = None
    accepted_at: datetime | None = None
    completed_at: datetime | None = None
    # P1.7
    diagnosis_id: int | None = None
    procedure: str = ""
    note: str = ""
    accepted_by_id: int | None = None
    reject_reason: str = ""
    rejected_at: datetime | None = None
    assigned_at: datetime | None = None

    @property
    def is_open(self) -> bool:
        return self.status in OPEN_STATUSES

    def age_days(self, now: datetime) -> int:
        """Whole days since it was sent, until it closed (DB-13)."""
        end = self.completed_at or self.rejected_at or now
        return max((end - self.sent_at).days, 0)


@dataclass(frozen=True, slots=True)
class NamedReferralDTO(ReferralDTO):
    """P1.17: a referral with its patient's name and file number, as the API answers it.
    Empty strings when the patient cannot be read."""

    patient_name: str = ""
    patient_file_no: str = ""


@dataclass(frozen=True, slots=True)
class CandidateDTO:
    """A student the referral may be assigned to (BR-05), with their progress on the card of
    the course run in the receiving clinic."""

    student_id: int
    enrollment_id: int
    course_id: int
    completed_count: int
    required_count: int
    name_ar: str = ""
    name_en: str = ""
    university_id: str | None = None


@dataclass(frozen=True, slots=True)
class PlanItemChoiceDTO:
    """A treatment of an approved plan that can still be referred, as the dashboard lists it."""

    id: int
    name_ar: str
    name_en: str
    teeth: tuple[int, ...]
    note: str


@dataclass(frozen=True, slots=True)
class ReferralChoicesDTO:
    """What a new referral of a diagnosis is made from (DB-21): the plan items still planned and
    the treatment clinics of their departments."""

    diagnosis_id: int
    patient_id: int
    items: tuple[PlanItemChoiceDTO, ...]
    clinics: tuple[ClinicDTO, ...]
