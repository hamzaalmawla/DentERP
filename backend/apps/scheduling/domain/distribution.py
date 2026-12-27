"""The rules of the chair distribution (P1.8, DB-12, BR-12): plain Python, no Django.

A *slot* is one session of one day. A *placement* puts one student on one chair in a slot.
The distribution of a course in a clinic holds, per slot: one course per chair, at most the
course's students per chair on a chair, a student once, and never an out-of-service chair.
Each clinic (or clinic type) has its own sessions, so whether a student is somewhere else
then is a question of hours, never of the session's id (``hours_overlap``).
"""

from collections import Counter, defaultdict
from collections.abc import Collection, Iterable, Mapping, Sequence
from dataclasses import dataclass
from datetime import date, timedelta

from .errors import ChairFullError, DateRangeError, StudentTwiceError

# The longest range the planner works on at once (a month of clinic days).
MAX_RANGE_DAYS = 31


@dataclass(frozen=True, slots=True, order=True)
class Slot:
    day: date
    session_id: int


@dataclass(frozen=True, slots=True, order=True)
class Placement:
    day: date
    session_id: int
    chair_id: int
    student_id: int

    @property
    def slot(self) -> Slot:
        return Slot(self.day, self.session_id)


def days_between(start: date, end: date, max_days: int = MAX_RANGE_DAYS) -> list[date]:
    """Every day from ``start`` to ``end``, both included. ``date_range_invalid`` when the
    end is before the start or the range is longer than ``max_days``."""
    count = (end - start).days + 1
    if count < 1 or count > max_days:
        raise DateRangeError(max_days)
    return [start + timedelta(days=n) for n in range(count)]


def hours_overlap(one, other) -> bool:
    """Whether two sessions (``start_time``, ``end_time``) share any time. One that starts
    when the other ends does not."""
    return one.start_time < other.end_time and other.start_time < one.end_time


def overlapping_sessions(sessions: Sequence) -> dict[int, frozenset[int]]:
    """For each session of a clinic, the ids of its other sessions at overlapping hours."""
    return {
        s.id: frozenset(o.id for o in sessions if o.id != s.id and hours_overlap(s, o))
        for s in sessions
    }


def check_overlaps(
    placements: Iterable[Placement], overlaps: Mapping[int, Collection[int]]
) -> None:
    """A student is not placed in two overlapping sessions of a day (``student_twice``)."""
    placed = {(p.day, p.session_id, p.student_id) for p in placements}
    for day, session_id, student_id in sorted(placed):
        if any((day, other, student_id) in placed for other in overlaps.get(session_id, ())):
            raise StudentTwiceError(student_id, day, session_id)


def check_slot(placements: Sequence[Placement], students_per_chair: int) -> None:
    """One slot of one course: a student once (``student_twice``) and at most
    ``students_per_chair`` students on a chair (``chair_full``)."""
    seen: set[int] = set()
    for placement in placements:
        if placement.student_id in seen:
            raise StudentTwiceError(placement.student_id, placement.day, placement.session_id)
        seen.add(placement.student_id)
    for chair_id, count in Counter(p.chair_id for p in placements).items():
        if count > students_per_chair:
            raise ChairFullError(chair_id, students_per_chair)


def suggest(
    slots: Sequence[Slot],
    chairs: Mapping[Slot, Sequence[int]],
    students: Sequence[int],
    busy: Mapping[Slot, Iterable[int]],
    students_per_chair: int,
    overlaps: Mapping[int, Collection[int]] | None = None,
) -> list[Placement]:
    """A fair suggestion for one course (DB-12, US-20).

    ``chairs`` are the course's free in-service chairs per slot, in order; ``students`` the
    enrolled students, in order; ``busy`` the students already planned elsewhere in a slot;
    ``overlaps`` the clinic's own sessions at overlapping hours, by session.
    Slots are filled in order. Each slot takes the students with the fewest placements so
    far, and among them the ones who waited longest (round-robin), so across the date range
    everyone gets the same number of sessions, give or take one. Chairs are filled in order,
    each with up to ``students_per_chair`` students.
    """
    per_chair = max(1, students_per_chair)
    given: Counter[int] = Counter()
    last_slot: dict[int, int] = {}
    placed: dict[Slot, set[int]] = defaultdict(set)
    order = {student: n for n, student in enumerate(dict.fromkeys(students))}
    result: list[Placement] = []
    for index, slot in enumerate(sorted(slots)):
        slot_chairs = list(chairs.get(slot, ()))
        taken = set(busy.get(slot, ()))
        for other in (overlaps or {}).get(slot.session_id, ()):
            taken |= placed[Slot(slot.day, other)]
        candidates = [s for s in order if s not in taken]
        candidates.sort(key=lambda s: (given[s], last_slot.get(s, -1), order[s]))
        chosen = candidates[: len(slot_chairs) * per_chair]
        for n, student in enumerate(chosen):
            chair_id = slot_chairs[n // per_chair]
            result.append(Placement(slot.day, slot.session_id, chair_id, student))
            placed[slot].add(student)
            given[student] += 1
            last_slot[student] = index
    return result


def by_slot(placements: Iterable[Placement]) -> dict[Slot, list[Placement]]:
    grouped: dict[Slot, list[Placement]] = defaultdict(list)
    for placement in placements:
        grouped[placement.slot].append(placement)
    return dict(grouped)
