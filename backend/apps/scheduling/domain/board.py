"""The rules of the live chair board and of seating (P1.5b): plain Python, no Django."""

from collections.abc import Sequence
from datetime import date, datetime, time, timedelta
from zoneinfo import ZoneInfo

from .values import ChairState

# The clinic's time zone: "now" for sessions is Damascus time (decisions.md, P1.4).
CLINIC_TIME_ZONE = ZoneInfo("Asia/Damascus")

# A chair that goes out of service concerns the students planned on it from now until this
# many days ahead (to be confirmed by the clinic).
CHAIR_OUT_NOTICE_DAYS = 7

MIN_STUDENTS_PER_CHAIR = 1
MAX_STUDENTS_PER_CHAIR = 3  # SRS: one to three students per chair


def local_now(now: datetime) -> datetime:
    return now.astimezone(CLINIC_TIME_ZONE)


def session_running(sessions: Sequence, now: datetime):
    """The session running now (start ≤ Damascus time < end), or ``None``. ``sessions`` are
    setup's ``SessionDTO`` (``start_time``, ``end_time``), in order."""
    moment = local_now(now).time()
    return next((s for s in sessions if s.start_time <= moment < s.end_time), None)


def session_end(day: date, end_time: time) -> datetime:
    """When a session of ``day`` ends, as an aware time in Damascus."""
    return datetime.combine(day, end_time, tzinfo=CLINIC_TIME_ZONE)


def is_soon(day: date, end_time: time, now: datetime) -> bool:
    """Whether a session of ``day`` is not over yet and at most ``CHAIR_OUT_NOTICE_DAYS`` days
    ahead."""
    last_day = local_now(now).date() + timedelta(days=CHAIR_OUT_NOTICE_DAYS)
    return day <= last_day and session_end(day, end_time) > now


def chair_state(*, in_service: bool, busy: bool, reserved: bool) -> ChairState:
    """The first match wins: out of service > busy > reserved > available."""
    if not in_service:
        return ChairState.OUT_OF_SERVICE
    if busy:
        return ChairState.BUSY
    if reserved:
        return ChairState.RESERVED
    return ChairState.AVAILABLE
