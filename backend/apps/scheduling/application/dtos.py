"""What the scheduling module gives other modules and its adapters. Frozen dataclasses only."""

from dataclasses import dataclass
from datetime import date, datetime, time

from apps.accounts.application.dtos import UserSummaryDTO
from apps.scheduling.domain.values import ChairState, OccupancyEndReason

__all__ = [
    "AttendanceMark",
    "BoardAccessDTO",
    "BoardChairDTO",
    "BoardClinicDTO",
    "BoardDTO",
    "BoardStudentDTO",
    "ChairAssignmentDTO",
    "ChairState",
    "ClinicDayDTO",
    "DayCellDTO",
    "DayStudentDTO",
    "DistributionDTO",
    "DistributionEntry",
    "NewOccupancy",
    "OccupancyDTO",
    "OccupancyEndReason",
    "PlanChairDTO",
    "PlanCourseDTO",
    "PlanSessionDTO",
    "PlanStudentDTO",
    "SavedDistributionDTO",
    "ScheduleEntryDTO",
    "SeatableStudentDTO",
    "SeatingWarningsDTO",
]


@dataclass(frozen=True, slots=True)
class ChairAssignmentDTO:
    """A student on a chair for one session of one day. ``present`` is ``None`` until the
    supervisor marks attendance."""

    id: int
    day: date
    session_id: int
    clinic_id: int
    chair_id: int
    course_id: int
    student_id: int
    present: bool | None = None


# --- Distribution and attendance (P1.8) -----------------------------------------------------


@dataclass(frozen=True, slots=True)
class DistributionEntry:
    """One student on one chair in one session of one day: an item of a suggestion and of
    what ``SaveDistribution`` stores."""

    day: date
    session_id: int
    chair_id: int
    student_id: int


@dataclass(frozen=True, slots=True)
class SavedDistributionDTO:
    added: int
    removed: int
    kept: int


@dataclass(frozen=True, slots=True)
class AttendanceMark:
    assignment_id: int
    present: bool


@dataclass(frozen=True, slots=True)
class PlanSessionDTO:
    id: int
    name_ar: str
    name_en: str
    start_time: time
    end_time: time


@dataclass(frozen=True, slots=True)
class PlanChairDTO:
    id: int
    number: int
    display_name: str
    in_service: bool


@dataclass(frozen=True, slots=True)
class PlanCourseDTO:
    id: int
    code: str
    name_ar: str
    name_en: str
    students_per_chair: int


@dataclass(frozen=True, slots=True)
class PlanStudentDTO:
    id: int
    name_ar: str
    name_en: str
    university_id: str | None = None


@dataclass(frozen=True, slots=True)
class DistributionDTO:
    """What the distribution planner shows for a clinic, a course and a date range.

    ``entries`` are the course's saved assignments; ``taken`` the chairs other courses hold
    per slot (chair → course); ``busy`` the course's students planned elsewhere,
    in any clinic, at the hours of a slot;
    ``affected`` every assignment of the clinic on an out-of-service chair from today on
    (BR-12), for the supervisor to move."""

    clinic_id: int
    clinic_number: str
    clinic_name_ar: str
    clinic_name_en: str
    start: date
    end: date
    days: tuple[date, ...]
    sessions: tuple[PlanSessionDTO, ...]
    chairs: tuple[PlanChairDTO, ...]
    courses: tuple[PlanCourseDTO, ...]
    course: PlanCourseDTO | None
    students: tuple[PlanStudentDTO, ...]
    entries: tuple[DistributionEntry, ...]
    taken: tuple[tuple[date, int, int, int], ...]  # (day, session_id, chair_id, course_id)
    busy: tuple[tuple[date, int, int], ...]  # (day, session_id, student_id)
    affected: tuple[ChairAssignmentDTO, ...]
    can_change: bool
    # Names of the students in ``affected``.
    affected_students: tuple[PlanStudentDTO, ...] = ()


@dataclass(frozen=True, slots=True)
class DayStudentDTO:
    assignment_id: int
    student_id: int
    name_ar: str
    name_en: str
    university_id: str | None
    present: bool | None


@dataclass(frozen=True, slots=True)
class DayCellDTO:
    """The students of one course on one chair in one session."""

    session_id: int
    chair_id: int
    course_id: int
    students: tuple[DayStudentDTO, ...]


@dataclass(frozen=True, slots=True)
class ClinicDayDTO:
    """A clinic's chair-by-session grid of a day with the students and their attendance
    (SV-11, ``GET /clinics/{id}/today/``)."""

    clinic_id: int
    clinic_number: str
    clinic_name_ar: str
    clinic_name_en: str
    day: date
    sessions: tuple[PlanSessionDTO, ...]
    chairs: tuple[PlanChairDTO, ...]
    courses: tuple[PlanCourseDTO, ...]
    cells: tuple[DayCellDTO, ...]


@dataclass(frozen=True, slots=True)
class ScheduleEntryDTO:
    """One session on a chair, as ``GET /schedule/`` shows it (ST-12)."""

    assignment_id: int
    day: date
    session_id: int
    session_name_ar: str
    session_name_en: str
    start_time: time | None
    end_time: time | None
    clinic_id: int
    clinic_number: str
    clinic_name_ar: str
    clinic_name_en: str
    chair_id: int
    chair_display_name: str
    course_id: int
    course_code: str
    course_name_ar: str
    course_name_en: str
    student_id: int
    present: bool | None = None


# --- Occupancy and the live chair board (P1.5b) -------------------------------------------


@dataclass(frozen=True, slots=True)
class OccupancyDTO:
    """Students seated at a chair by a supervisor during a session (SV-15, BR-15). Open while
    ``freed_at`` is ``None``; ``ends_at`` is the end of its session."""

    id: int
    chair_id: int
    clinic_id: int
    day: date
    session_id: int
    student_ids: tuple[int, ...]
    seated_by_id: int
    seated_at: datetime
    ends_at: datetime
    freed_by_id: int | None = None
    freed_at: datetime | None = None
    end_reason: OccupancyEndReason | None = None

    @property
    def is_open(self) -> bool:
        return self.freed_at is None


@dataclass(frozen=True, slots=True)
class NewOccupancy:
    """What ``SeatStudent`` stores."""

    chair_id: int
    clinic_id: int
    day: date
    session_id: int
    student_ids: tuple[int, ...]
    seated_by_id: int
    seated_at: datetime
    ends_at: datetime


@dataclass(frozen=True, slots=True)
class BoardStudentDTO:
    id: int
    name_ar: str
    name_en: str
    university_id: str | None = None


@dataclass(frozen=True, slots=True)
class BoardChairDTO:
    """One chair as the live chair board and the supervisor's chair table show it. No patient
    data."""

    id: int
    number: int
    label: str
    display_name: str
    state: ChairState
    layout_row: int | None
    layout_col: int | None
    students: tuple[BoardStudentDTO, ...] = ()
    seated_at: datetime | None = None
    seated_by_name_ar: str = ""
    seated_by_name_en: str = ""
    status_reason: str = ""
    status_since: datetime | None = None
    # P1.9: on an out-of-service chair, the open blocking ticket that keeps it out (BR-12):
    # its id and its fault category's name. ``status_since`` is then the ticket's time.
    ticket_id: int | None = None
    fault_name_ar: str = ""
    fault_name_en: str = ""


@dataclass(frozen=True, slots=True)
class BoardClinicDTO:
    id: int
    number: str
    name_ar: str
    name_en: str
    layout_rows: int
    layout_cols: int
    # The session running now; ``closed`` when there is none.
    session_id: int | None
    session_name_ar: str
    session_name_en: str
    chairs: tuple[BoardChairDTO, ...]

    @property
    def closed(self) -> bool:
        return self.session_id is None

    def count(self, state: ChairState) -> int:
        return sum(chair.state == state for chair in self.chairs)


@dataclass(frozen=True, slots=True)
class BoardDTO:
    generated_at: datetime
    clinics: tuple[BoardClinicDTO, ...]


@dataclass(frozen=True, slots=True)
class BoardAccessDTO:
    """An active grant of the live chair board to a user (DB-24)."""

    id: int
    user_id: int
    granted_by_id: int
    granted_at: datetime


@dataclass(frozen=True, slots=True)
class SeatingWarningsDTO:
    """What the supervisor should know before seating the chosen students (BR-15): those without
    a course in the clinic, and the course's number of students when more are chosen."""

    not_enrolled: tuple[UserSummaryDTO, ...]
    students_per_chair: int | None

    @property
    def any(self) -> bool:
        return bool(self.not_enrolled) or self.students_per_chair is not None


@dataclass(frozen=True, slots=True)
class SeatableStudentDTO:
    """A student a supervisor may seat in the clinic (``GET /clinics/{id}/seatable-students/``).
    ``in_clinic_course`` is true for students of a course that runs in the clinic this term;
    ``chair_id`` is the chair they sit at now, if any. Students planned for the session running
    now come first (P1.8)."""

    id: int
    name_ar: str
    name_en: str
    university_id: str | None
    in_clinic_course: bool
    # How many students the student's course in the clinic allows at one chair (the largest of
    # several courses); ``None`` without a course there. Only for a warning: BR-15 allows 3.
    students_per_chair: int | None = None
    chair_id: int | None = None
    # P1.8: the chair the student is planned on for the session running now, if any.
    planned_chair_id: int | None = None
