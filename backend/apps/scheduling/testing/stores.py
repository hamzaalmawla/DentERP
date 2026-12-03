"""In-memory fakes of the scheduling repository ports, for scheduling's own service tests.

They keep the same rules as the ORM adapters: one open occupancy per chair (``create``
raises ``chair_busy``), occupancies and grants are never deleted.
"""

import itertools
from collections.abc import Sequence
from dataclasses import replace
from datetime import date, datetime

from apps.scheduling.application.dtos import (
    BoardAccessDTO,
    NewOccupancy,
    OccupancyDTO,
    OccupancyEndReason,
)
from apps.scheduling.domain.errors import ChairBusyError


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
