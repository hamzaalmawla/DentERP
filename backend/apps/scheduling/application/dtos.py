"""What the scheduling module gives other modules and its adapters. Frozen dataclasses only."""

from dataclasses import dataclass
from datetime import date, datetime

from apps.scheduling.domain.values import ChairState, OccupancyEndReason

__all__ = [
    "BoardAccessDTO",
    "BoardChairDTO",
    "BoardClinicDTO",
    "BoardDTO",
    "BoardStudentDTO",
    "ChairAssignmentDTO",
    "ChairState",
    "NewOccupancy",
    "OccupancyDTO",
    "OccupancyEndReason",
    "SeatableStudentDTO",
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
class SeatableStudentDTO:
    """A student a supervisor may seat in the clinic (``GET /clinics/{id}/seatable-students/``).
    ``in_clinic_course`` is true for students of a course that runs in the clinic this term;
    ``chair_id`` is the chair they sit at now, if any."""

    id: int
    name_ar: str
    name_en: str
    university_id: str | None
    in_clinic_course: bool
    chair_id: int | None = None
