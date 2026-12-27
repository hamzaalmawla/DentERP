"""In-memory fakes of the scheduling repository ports, for scheduling's own service tests.

They keep the same rules as the ORM adapters: one open occupancy per chair (``create``
raises ``chair_busy``), a student once per date and session (``replace_slot`` raises
``student_twice``), and rows are never deleted.
"""

import itertools
from collections.abc import Sequence
from dataclasses import replace
from datetime import date, datetime

from apps.scheduling.application.dtos import (
    BoardAccessDTO,
    ChairAssignmentDTO,
    NewOccupancy,
    OccupancyDTO,
    OccupancyEndReason,
    SavedDistributionDTO,
)
from apps.scheduling.domain.errors import ChairBusyError, StudentTwiceError


class InMemoryOccupancyRepository:
    def __init__(self) -> None:
        self.rows: dict[int, OccupancyDTO] = {}
        self.locks: list[tuple[int, tuple[int, ...]]] = []
        self._ids = itertools.count(1)
        self._changes = 0

    def lock_for_seating(self, chair_id: int, student_ids: Sequence[int]) -> None:
        self.locks.append((chair_id, tuple(sorted(student_ids))))

    def _open(self) -> list[OccupancyDTO]:
        return sorted((o for o in self.rows.values() if o.is_open), key=lambda o: o.id)

    def open_on_chair(self, chair_id: int) -> OccupancyDTO | None:
        return next((o for o in self._open() if o.chair_id == chair_id), None)

    def open_of_students(self, student_ids: Sequence[int]) -> Sequence[OccupancyDTO]:
        wanted = set(student_ids)
        return [o for o in self._open() if wanted & set(o.student_ids)]

    def open_in_clinics(self, clinic_ids: Sequence[int] | None = None) -> Sequence[OccupancyDTO]:
        return [o for o in self._open() if clinic_ids is None or o.clinic_id in clinic_ids]

    def create(self, occupancy: NewOccupancy) -> OccupancyDTO:
        if self.open_on_chair(occupancy.chair_id) is not None:
            raise ChairBusyError()
        row = OccupancyDTO(
            id=next(self._ids),
            chair_id=occupancy.chair_id,
            clinic_id=occupancy.clinic_id,
            day=occupancy.day,
            session_id=occupancy.session_id,
            student_ids=tuple(occupancy.student_ids),
            seated_by_id=occupancy.seated_by_id,
            seated_at=occupancy.seated_at,
            ends_at=occupancy.ends_at,
        )
        self.rows[row.id] = row
        self._changes += 1
        return row

    def close(
        self,
        occupancy_id: int,
        *,
        by_user_id: int | None,
        at: datetime,
        reason: OccupancyEndReason,
    ) -> OccupancyDTO:
        row = self.rows[occupancy_id] = replace(
            self.rows[occupancy_id],
            freed_by_id=by_user_id,
            freed_at=at,
            end_reason=OccupancyEndReason(reason),
        )
        self._changes += 1
        return row

    def finished(self, now: datetime) -> Sequence[OccupancyDTO]:
        return [o for o in self._open() if o.ends_at <= now]

    def on_day(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        return sorted(
            (o for o in self.rows.values() if o.clinic_id == clinic_id and o.day == day),
            key=lambda o: (o.seated_at, o.id),
        )

    def version(self) -> str:
        return str(self._changes)


class InMemoryBoardAccessRepository:
    def __init__(self) -> None:
        self.rows: dict[int, tuple[BoardAccessDTO, bool]] = {}
        self._ids = itertools.count(1)
        self._changes = 0

    def active(self, user_id: int) -> BoardAccessDTO | None:
        return next(
            (grant for grant, live in self.rows.values() if live and grant.user_id == user_id),
            None,
        )

    def list_active(self) -> Sequence[BoardAccessDTO]:
        grants = [grant for grant, live in self.rows.values() if live]
        return sorted(grants, key=lambda g: (g.granted_at, g.id), reverse=True)

    def grant(self, user_id: int, *, by_user_id: int, at: datetime) -> BoardAccessDTO:
        grant = BoardAccessDTO(next(self._ids), user_id, by_user_id, at)
        self.rows[grant.id] = (grant, True)
        self._changes += 1
        return grant

    def revoke(self, grant_id: int) -> None:
        self.rows[grant_id] = (self.rows[grant_id][0], False)
        self._changes += 1

    def version(self) -> str:
        return str(self._changes)


class InMemoryChairAssignmentRepository:
    """``session_order`` maps a session id to its order, so reads sort as the ORM does."""

    def __init__(self, session_order: dict[int, int] | None = None) -> None:
        self.rows: dict[int, tuple[ChairAssignmentDTO, bool]] = {}
        self.session_order = session_order or {}
        self.locked: list[int | str] = []
        self.marked_by: dict[int, tuple[int, datetime]] = {}
        self._ids = itertools.count(1)
        self._changes = 0

    def add(self, assignment: ChairAssignmentDTO) -> ChairAssignmentDTO:
        """Test set-up: store an assignment as it is (its ``id`` is kept)."""
        self.rows[assignment.id] = (assignment, True)
        self._ids = itertools.count(max(self.rows) + 1)
        self._changes += 1
        return assignment

    def _active(self) -> list[ChairAssignmentDTO]:
        rows = [a for a, live in self.rows.values() if live]
        return sorted(
            rows,
            key=lambda a: (
                a.day,
                self.session_order.get(a.session_id, 0),
                a.session_id,
                a.chair_id,
                a.id,
            ),
        )

    def lock_clinic(self, clinic_id: int) -> None:
        self.locked.append(clinic_id)

    def lock_all(self) -> None:
        self.locked.append("all")

    def get(self, assignment_id: int) -> ChairAssignmentDTO | None:
        found = self.rows.get(assignment_id)
        return found[0] if found and found[1] else None

    def in_range(self, clinic_id: int, start: date, end: date) -> Sequence[ChairAssignmentDTO]:
        return [a for a in self._active() if a.clinic_id == clinic_id and start <= a.day <= end]

    def of_students(
        self, student_ids: Sequence[int], start: date, end: date
    ) -> Sequence[ChairAssignmentDTO]:
        wanted = set(student_ids)
        return [a for a in self._active() if a.student_id in wanted and start <= a.day <= end]

    def in_clinics_on(self, clinic_ids: Sequence[int], day: date) -> Sequence[ChairAssignmentDTO]:
        return [a for a in self._active() if a.clinic_id in clinic_ids and a.day == day]

    def for_chair(self, chair_id: int, from_day: date) -> Sequence[ChairAssignmentDTO]:
        return [a for a in self._active() if a.chair_id == chair_id and a.day >= from_day]

    def replace_slot(
        self,
        clinic_id: int,
        course_id: int,
        day: date,
        session_id: int,
        placements: Sequence[tuple[int, int]],
    ) -> SavedDistributionDTO:
        wanted = {student_id: chair_id for chair_id, student_id in placements}
        added = removed = kept = 0
        for row in self._active():
            if (row.clinic_id, row.course_id, row.day, row.session_id) != (
                clinic_id,
                course_id,
                day,
                session_id,
            ):
                continue
            chair_id = wanted.pop(row.student_id, None)
            if chair_id is None:
                self.rows[row.id] = (row, False)
                removed += 1
            else:
                self.rows[row.id] = (replace(row, chair_id=chair_id), True)
                kept += 1
        for student_id, chair_id in wanted.items():
            if any(
                a.student_id == student_id and (a.day, a.session_id) == (day, session_id)
                for a in self._active()
            ):
                raise StudentTwiceError(student_id, day, session_id)
            row = ChairAssignmentDTO(
                next(self._ids), day, session_id, clinic_id, chair_id, course_id, student_id
            )
            self.rows[row.id] = (row, True)
            added += 1
        self._changes += 1
        return SavedDistributionDTO(added=added, removed=removed, kept=kept)

    def move(self, assignment_id: int, chair_id: int) -> ChairAssignmentDTO:
        row = replace(self.rows[assignment_id][0], chair_id=chair_id)
        self.rows[assignment_id] = (row, True)
        self._changes += 1
        return row

    def mark(
        self, assignment_id: int, present: bool, *, by_user_id: int, at: datetime
    ) -> ChairAssignmentDTO:
        row = replace(self.rows[assignment_id][0], present=present)
        self.rows[assignment_id] = (row, self.rows[assignment_id][1])
        self.marked_by[assignment_id] = (by_user_id, at)
        return row

    def version(self) -> str:
        return str(self._changes)
