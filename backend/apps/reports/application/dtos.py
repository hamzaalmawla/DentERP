"""What the reports module gives other modules (P0.5 contract) and its dashboard pages.
Frozen dataclasses only."""

from dataclasses import dataclass
from datetime import date, datetime

from apps.reports.domain.values import CheckResult, Text

__all__ = [
    "ChairStatusReportDTO",
    "ChairStatusRowDTO",
    "CheckResult",
    "ClinicRefDTO",
    "DailyClinicReportDTO",
    "DailyClinicRowDTO",
    "FaultDTO",
    "HomeFiguresDTO",
    "ReferralStatsDTO",
    "ReferralStatsRowDTO",
    "RoundSummaryDTO",
    "Text",
]


@dataclass(frozen=True, slots=True)
class HomeFiguresDTO:
    """The dashboard home cards (DB-16) for one actor. A figure outside the actor's role is
    ``None`` and its card is not shown (reception sees only patients and the queue)."""

    patients_today: int | None = None
    patients_this_term: int | None = None
    diagnosis_queue: int | None = None
    open_referrals: int | None = None
    approvals_waiting: int | None = None
    chairs_out_of_service: int | None = None


@dataclass(frozen=True, slots=True)
class ClinicRefDTO:
    """A clinic a report may be asked for, in the actor's scope."""

    id: int
    number: str
    name: Text
    type: str


# --- Daily clinic report (F8) ----------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class DailyClinicRowDTO:
    """One student on one chair in one session of the day, with their attendance and the
    steps approved for them that day in the clinic. A student who did steps without a place in
    the distribution has a row with no session or chair."""

    student_id: int
    student: Text
    university_id: str
    course: Text
    session: Text | None = None
    chair: str = ""
    present: bool | None = None  # None: not marked
    steps_done: int = 0


@dataclass(frozen=True, slots=True)
class DailyClinicReportDTO:
    clinic: ClinicRefDTO
    day: date
    rows: tuple[DailyClinicRowDTO, ...]
    students: int
    chairs: int
    sessions: int
    present: int
    absent: int
    steps_done: int


# --- Chair status report (F6/F18) ------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class FaultDTO:
    ticket_id: int
    category: Text
    status: str
    blocks_chair: bool


@dataclass(frozen=True, slots=True)
class ChairStatusRowDTO:
    """One chair of the clinic: what each round found and the faults reported that day."""

    chair_id: int
    chair: str
    morning: CheckResult
    afternoon: CheckResult
    notes: str
    faults: tuple[FaultDTO, ...]
    in_service: bool
    status_reason: str = ""


@dataclass(frozen=True, slots=True)
class RoundSummaryDTO:
    kind: str
    technician: Text
    submitted_at: datetime
    failed_checks: int
    late: bool = False


@dataclass(frozen=True, slots=True)
class ChairStatusReportDTO:
    clinic: ClinicRefDTO
    day: date
    rounds: tuple[RoundSummaryDTO, ...]
    rows: tuple[ChairStatusRowDTO, ...]
    faults_reported: int
    out_of_service: int


# --- Referral statistics ---------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class ReferralStatsRowDTO:
    """One clinic over the period: referrals it received, by status, and referrals it sent.
    ``average_days_to_accept`` is over the received referrals that were accepted."""

    clinic: ClinicRefDTO
    received: int
    sent: int
    by_status: tuple[tuple[str, int], ...]
    average_days_to_accept: float | None = None


@dataclass(frozen=True, slots=True)
class ReferralStatsDTO:
    from_day: date
    to_day: date
    statuses: tuple[str, ...]
    rows: tuple[ReferralStatsRowDTO, ...]
