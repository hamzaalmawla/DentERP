"""In-memory fake of the scheduling facade, for other modules' service tests.

scheduling = InMemorySchedulingFacade()
scheduling.add_assignment(ChairAssignmentDTO(1, day, session_id=1, clinic_id=2,
                                             chair_id=10, course_id=1, student_id=40))
"""

from collections.abc import Sequence
from datetime import date

from apps.scheduling.application.dtos import ChairAssignmentDTO, OccupancyDTO


class InMemorySchedulingFacade:
    def __init__(self) -> None:
        self.assignments: list[ChairAssignmentDTO] = []
        self.occupancies: list[OccupancyDTO] = []
        # Users who may read the live chair board (the dean and granted users).
        self.board_viewers: set[int] = set()

    def add_occupancy(self, occupancy: OccupancyDTO) -> OccupancyDTO:
        self.occupancies.append(occupancy)
        return occupancy

    def add_assignment(self, assignment: ChairAssignmentDTO) -> ChairAssignmentDTO:
        self.assignments.append(assignment)
        return assignment

    # --- SchedulingFacade ---------------------------------------------------------------

    def assignments_on(self, clinic_id: int, day: date) -> Sequence[ChairAssignmentDTO]:
        return tuple(
            sorted(
                (a for a in self.assignments if a.clinic_id == clinic_id and a.day == day),
                key=lambda a: (a.session_id, a.chair_id, a.student_id),
            )
        )

    def affected_assignments(
        self, chair_id: int, *, from_day: date
    ) -> Sequence[ChairAssignmentDTO]:
        return tuple(
            sorted(
                (a for a in self.assignments if a.chair_id == chair_id and a.day >= from_day),
                key=lambda a: (a.day, a.session_id),
            )
        )

    def occupancies_on(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        return tuple(
            sorted(
                (o for o in self.occupancies if o.clinic_id == clinic_id and o.day == day),
                key=lambda o: (o.seated_at, o.id),
            )
        )

    def can_view_board(self, user_id: int) -> bool:
        return user_id in self.board_viewers
