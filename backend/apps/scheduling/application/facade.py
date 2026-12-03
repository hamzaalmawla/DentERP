"""The scheduling module's public functions (docs/contracts.md).

Other modules call these, never scheduling's models or repositories. Every function takes and
returns ids and DTOs. P1.5b builds ``occupancies_on`` and ``can_view_board``; the distribution
functions stay ``NotImplementedError`` until P1.8.
"""

from collections.abc import Sequence
from datetime import date
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from .dtos import ChairAssignmentDTO, OccupancyDTO

if TYPE_CHECKING:  # the facade file imports only its DTOs and core at run time (P0.5)
    from .ports import AccountsFacade, BoardAccessRepository, OccupancyRepository


@runtime_checkable
class SchedulingFacade(Protocol):
    def assignments_on(self, clinic_id: int, day: date) -> Sequence[ChairAssignmentDTO]:
        """The clinic's distribution and attendance for the day, by session and chair (the
        F8 daily clinic report). P1.8."""
        ...

    def affected_assignments(
        self, chair_id: int, *, from_day: date
    ) -> Sequence[ChairAssignmentDTO]:
        """Assignments on the chair from ``from_day`` on, to show the supervisor when the
        chair goes out of service (BR-12). P1.8."""
        ...

    def occupancies_on(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        """P1.5b: who sat at which chair of the clinic on the day and when, open and ended,
        by seating time (F8, reports)."""
        ...

    def can_view_board(self, user_id: int) -> bool:
        """P1.5b: the dean, or a user with an active ``ChairBoardAccess`` grant (the
        dashboard hides Live chairs from everyone else)."""
        ...


class SchedulingFacadeService:
    """The scheduling facade the container hands out."""

    def __init__(
        self,
        *,
        occupancies: "OccupancyRepository",
        access: "BoardAccessRepository",
        accounts: "AccountsFacade",
    ) -> None:
        self._occupancies = occupancies
        self._access = access
        self._accounts = accounts

    def assignments_on(self, clinic_id: int, day: date) -> Sequence[ChairAssignmentDTO]:
        raise NotImplementedError

    def affected_assignments(
        self, chair_id: int, *, from_day: date
    ) -> Sequence[ChairAssignmentDTO]:
        raise NotImplementedError

    def occupancies_on(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        return tuple(self._occupancies.on_day(clinic_id, day))

    def can_view_board(self, user_id: int) -> bool:
        return self._accounts.has_role(user_id, "dean") or self._access.active(user_id) is not None
