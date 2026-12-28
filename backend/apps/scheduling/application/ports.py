"""Ports of the scheduling module.

Repository ports return DTOs; the ORM adapters live in ``infrastructure/``. Other modules are
reached through their facades only. P1.5b built occupancy and board access; P1.8 adds the
distribution and attendance (``ChairAssignmentRepository``).
"""

from collections.abc import Sequence
from datetime import date, datetime
from typing import Protocol, runtime_checkable

from apps.academics.application.facade import AcademicsFacade
from apps.accounts.application.facade import AccountsFacade
from apps.core.application.ports import AuditLogger, Clock, Notifier, UnitOfWork
from apps.maintenance.application.facade import MaintenanceFacade
from apps.setup.application.facade import SetupFacade

from .dtos import (
    BoardAccessDTO,
    ChairAssignmentDTO,
    NewOccupancy,
    OccupancyDTO,
    OccupancyEndReason,
    SavedDistributionDTO,
)

__all__ = [
    "AcademicsFacade",  # courses, enrolled students, students per chair, supervisor scope
    "AccountsFacade",  # names, roles (has_role), student search
    "AuditLogger",
    "BoardAccessRepository",
    "ChairAssignmentRepository",
    "Clock",
    "MaintenanceFacade",  # P1.9: the open blocking ticket of an out-of-service chair
    "Notifier",
    "OccupancyRepository",
    "SetupFacade",  # clinics, chairs, layout, sessions, chair_layout_version
    "UnitOfWork",
]


@runtime_checkable
class OccupancyRepository(Protocol):
    """Chair occupancies with their students (P1.5b)."""

    def lock_for_seating(self, chair_id: int, student_ids: Sequence[int]) -> None:
        """Hold, until the transaction ends, a lock on the chair and on each student, so two
        supervisors seating the same chair or the same student run one after the other."""
        ...

    def open_on_chair(self, chair_id: int) -> OccupancyDTO | None:
        """The chair's open occupancy, its row locked."""
        ...

    def open_of_students(self, student_ids: Sequence[int]) -> Sequence[OccupancyDTO]:
        """Open occupancies holding any of these students."""
        ...

    def open_in_clinics(self, clinic_ids: Sequence[int] | None = None) -> Sequence[OccupancyDTO]:
        """Open occupancies of these clinics (of every clinic for ``None``)."""
        ...

    def create(self, occupancy: NewOccupancy) -> OccupancyDTO:
        """Store an open occupancy. ``ChairBusyError`` when the chair already has one (the
        unique index decides between two writers)."""
        ...

    def close(
        self,
        occupancy_id: int,
        *,
        by_user_id: int | None,
        at: datetime,
        reason: OccupancyEndReason,
    ) -> OccupancyDTO: ...

    def finished(self, now: datetime) -> Sequence[OccupancyDTO]:
        """Open occupancies whose session ended at or before ``now``, their rows locked
        (rows another transaction holds are skipped)."""
        ...

    def on_day(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        """The clinic's occupancies of the day, open and ended, by seating time."""
        ...

    def version(self) -> str:
        """Text that changes whenever an occupancy is opened or closed."""
        ...


@runtime_checkable
class BoardAccessRepository(Protocol):
    """Grants of the live chair board (P1.5b, DB-24)."""

    def active(self, user_id: int) -> BoardAccessDTO | None: ...

    def list_active(self) -> Sequence[BoardAccessDTO]:
        """Active grants, newest first."""
        ...

    def grant(self, user_id: int, *, by_user_id: int, at: datetime) -> BoardAccessDTO: ...

    def revoke(self, grant_id: int) -> None:
        """Deactivate the grant (never deleted)."""
        ...

    def version(self) -> str:
        """Text that changes whenever a grant is given or removed."""
        ...


@runtime_checkable
class ChairAssignmentRepository(Protocol):
    """Chair assignments (the distribution) with their attendance (P1.8). Every read returns
    active assignments only, by day, session order and chair number."""

    def lock_clinic(self, clinic_id: int) -> None:
        """Hold, until the transaction ends, a lock on the clinic's distribution, so two
        saves of one clinic run one after the other."""
        ...

    def lock_all(self) -> None:
        """Hold, until the transaction ends, a lock every save of a distribution takes, whatever
        its clinic, so two clinics cannot plan the same student at the same moment. Take it
        before ``lock_clinic``."""
        ...

    def get(self, assignment_id: int) -> ChairAssignmentDTO | None: ...

    def in_range(self, clinic_id: int, start: date, end: date) -> Sequence[ChairAssignmentDTO]:
        """The clinic's assignments from ``start`` to ``end`` (both included)."""
        ...

    def of_students(
        self, student_ids: Sequence[int], start: date, end: date
    ) -> Sequence[ChairAssignmentDTO]:
        """These students' assignments in any clinic from ``start`` to ``end``."""
        ...

    def in_clinics_on(
        self, clinic_ids: Sequence[int], day: date
    ) -> Sequence[ChairAssignmentDTO]: ...

    def for_chair(self, chair_id: int, from_day: date) -> Sequence[ChairAssignmentDTO]: ...

    def replace_slot(
        self,
        clinic_id: int,
        course_id: int,
        day: date,
        session_id: int,
        placements: Sequence[tuple[int, int]],
    ) -> SavedDistributionDTO:
        """Make the course's assignments in the clinic for one session of one day exactly
        ``placements`` ((chair_id, student_id)). A student who stays keeps their row and its
        attendance (moved to the new chair if it changed); others are deactivated.
        ``student_twice`` when a student is already planned in that session elsewhere (the
        unique index decides between two writers)."""
        ...

    def move(self, assignment_id: int, chair_id: int) -> ChairAssignmentDTO: ...

    def mark(
        self, assignment_id: int, present: bool, *, by_user_id: int, at: datetime
    ) -> ChairAssignmentDTO:
        """Store the assignment's attendance (one row per assignment, changed in place)."""
        ...

    def version(self) -> str:
        """Text that changes whenever the distribution changes."""
        ...
