"""The scheduling module's public functions (docs/contracts.md).

Other modules call these, never scheduling's models or repositories. Every function takes and
returns ids and DTOs. P1.5b built ``occupancies_on`` and ``can_view_board``; P1.8 builds the
distribution functions.
"""

from collections.abc import Sequence
from datetime import date
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.application.dtos import Actor

from .dtos import ChairAssignmentDTO, OccupancyDTO

if TYPE_CHECKING:  # the facade file imports only its DTOs and core at run time (P0.5)
    from .ports import (
        AccountsFacade,
        BoardAccessRepository,
        ChairAssignmentRepository,
        OccupancyRepository,
    )
    from .queries import SensorBridgeQuery
    from .services import TellChairOut


@runtime_checkable
class SchedulingFacade(Protocol):
    def assignments_on(self, clinic_id: int, day: date) -> Sequence[ChairAssignmentDTO]:
        """P1.8: the clinic's distribution and attendance for the day, by session and chair
        (the F8 daily clinic report). ``present`` is ``None`` until attendance is marked."""
        ...

    def affected_assignments(
        self, chair_id: int, *, from_day: date
    ) -> Sequence[ChairAssignmentDTO]:
        """P1.8: assignments on the chair from ``from_day`` on, by day and session, to show
        the supervisor when the chair goes out of service (BR-12)."""
        ...

    def occupancies_on(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        """P1.5b: who sat at which chair of the clinic on the day and when, open and ended,
        by seating time (F8, reports)."""
        ...

    def can_view_board(self, user_id: int) -> bool:
        """P1.5b: the dean, or a user with an active ``ChairBoardAccess`` grant (the
        dashboard hides Live chairs from everyone else)."""
        ...

    def sensor_clinic_ids(self, actor: Actor) -> frozenset[int]:
        """BR-16: the clinics whose sensor images the user may see now: the clinic a student is
        seated in, a supervisor's clinics, none for anyone else."""
        ...

    def tell_chair_out(self, chair_id: int, *, by_user_id: int | None) -> None:
        """BR-12, SYS-03: the chair just went out of service; tells the students sitting there or
        planned on it in the next days, and the clinic's supervisors, except the person who did
        it. Setup calls it after its commit."""
        ...


class SchedulingFacadeService:
    """The scheduling facade the container hands out."""

    def __init__(
        self,
        *,
        occupancies: "OccupancyRepository",
        access: "BoardAccessRepository",
        accounts: "AccountsFacade",
        assignments: "ChairAssignmentRepository",
        sensors: "SensorBridgeQuery",
        tell_chair_out: "TellChairOut",
    ) -> None:
        self._tell_chair_out = tell_chair_out
        self._sensors = sensors
        self._assignments = assignments
        self._occupancies = occupancies
        self._access = access
        self._accounts = accounts

    def assignments_on(self, clinic_id: int, day: date) -> Sequence[ChairAssignmentDTO]:
        return tuple(self._assignments.in_range(clinic_id, day, day))

    def affected_assignments(
        self, chair_id: int, *, from_day: date
    ) -> Sequence[ChairAssignmentDTO]:
        return tuple(self._assignments.for_chair(chair_id, from_day))

    def occupancies_on(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        return tuple(self._occupancies.on_day(clinic_id, day))

    def can_view_board(self, user_id: int) -> bool:
        return self._accounts.has_role(user_id, "dean") or self._access.active(user_id) is not None

    def sensor_clinic_ids(self, actor: Actor) -> frozenset[int]:
        return self._sensors.clinic_ids(actor)

    def tell_chair_out(self, chair_id: int, *, by_user_id: int | None) -> None:
        self._tell_chair_out.execute(chair_id, by_user_id)
