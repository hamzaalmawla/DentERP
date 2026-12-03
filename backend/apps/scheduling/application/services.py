"""Scheduling use cases: one class per use case, built in ``container.py`` (design section 5).

P1.5b: seating students at chairs and freeing them (SV-15, BR-15), ending occupancies when
their session is over, and the dean's grants of the live chair board (DB-24). P1.8 adds the
distribution and attendance.
"""

from collections.abc import Sequence
from dataclasses import dataclass

from apps.core.application.dtos import Actor
from apps.core.domain.errors import NotFoundError
from apps.scheduling.domain import roles
from apps.scheduling.domain.board import (
    MAX_STUDENTS_PER_CHAIR,
    MIN_STUDENTS_PER_CHAIR,
    local_now,
    session_end,
    session_running,
)
from apps.scheduling.domain.errors import (
    ChairBusyError,
    ChairNotBusyError,
    ChairOutOfServiceError,
    DeanOnlyError,
    NoSessionNowError,
    NotAnAdminError,
    NotAStudentError,
    StudentAlreadySeatedError,
    StudentsCountError,
)

from .dtos import BoardAccessDTO, NewOccupancy, OccupancyDTO, OccupancyEndReason
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AuditLogger,
    BoardAccessRepository,
    Clock,
    OccupancyRepository,
    SetupFacade,
    UnitOfWork,
)

OCCUPANCY_MODEL = "scheduling.ChairOccupancy"
BOARD_ACCESS_MODEL = "scheduling.ChairBoardAccess"
SEAT = "seat"
FREE = "free"
SESSION_END = "session_end"
GRANT = "grant"
REVOKE = "revoke"


def ensure_supervisor_of(actor: Actor, clinic_id: int, academics: AcademicsFacade) -> None:
    """A supervisor with the clinic in scope (academics ``supervisor_clinic_ids``); anyone
    else is told the chair does not exist (design section 8)."""
    if actor.role != roles.SUPERVISOR or clinic_id not in academics.supervisor_clinic_ids(
        actor.user_id
    ):
        raise NotFoundError()


@dataclass(frozen=True, slots=True)
class SeatStudentCommand:
    chair_id: int
    student_ids: Sequence[int]


class SeatStudent:
    """A supervisor gives a free chair to one to three students when they start work (SV-15,
    BR-15): during a session of the chair's clinic, an in-service chair (BR-12) that is not
    busy, students not seated elsewhere. Notifications: none (P1.5b)."""

    def __init__(
        self,
        occupancies: OccupancyRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._occupancies = occupancies
        self._setup = setup
        self._academics = academics
        self._accounts = accounts
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SeatStudentCommand) -> OccupancyDTO:
        chair = self._setup.get_chair(command.chair_id)
        ensure_supervisor_of(actor, chair.clinic_id, self._academics)
        now = self._clock.now()
        session = session_running(self._setup.list_sessions(chair.clinic_id), now)
        if session is None:
            raise NoSessionNowError()
        if not chair.in_service:
            raise ChairOutOfServiceError()
        student_ids = self._valid_students(command.student_ids)
        with self._uow:
            self._occupancies.lock_for_seating(chair.id, student_ids)
            # Read again under the lock: the chair may have gone out of service meanwhile.
            if not self._setup.get_chair(chair.id).in_service:
                raise ChairOutOfServiceError()
            if self._occupancies.open_on_chair(chair.id) is not None:
                raise ChairBusyError()
            for occupancy in self._occupancies.open_of_students(student_ids):
                seated = next(s for s in student_ids if s in occupancy.student_ids)
                raise StudentAlreadySeatedError(seated, occupancy.chair_id)
            day = local_now(now).date()
            occupancy = self._occupancies.create(
                NewOccupancy(
                    chair_id=chair.id,
                    clinic_id=chair.clinic_id,
                    day=day,
                    session_id=session.id,
                    student_ids=student_ids,
                    seated_by_id=actor.user_id,
                    seated_at=now,
                    ends_at=session_end(day, session.end_time),
                )
            )
            self._audit.log(
                SEAT,
                model=OCCUPANCY_MODEL,
                object_id=occupancy.id,
                changes={
                    "chair_id": chair.id,
                    "session_id": session.id,
                    "student_ids": list(student_ids),
                },
            )
        return occupancy

    def _valid_students(self, student_ids: Sequence[int]) -> tuple[int, ...]:
        ids = tuple(dict.fromkeys(student_ids))
        if not MIN_STUDENTS_PER_CHAIR <= len(ids) <= MAX_STUDENTS_PER_CHAIR:
            raise StudentsCountError()
        users = self._accounts.get_users(ids)
        for student_id in ids:
            user = users.get(student_id)
            if user is None or roles.STUDENT not in user.roles:
                raise NotAStudentError(student_id)
        return ids


class FreeChair:
    """The supervisor frees a chair when the students finish (SV-15)."""

    def __init__(
        self,
        occupancies: OccupancyRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._occupancies = occupancies
        self._setup = setup
        self._academics = academics
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, chair_id: int) -> OccupancyDTO:
        chair = self._setup.get_chair(chair_id)
        ensure_supervisor_of(actor, chair.clinic_id, self._academics)
        with self._uow:
            occupancy = self._occupancies.open_on_chair(chair.id)
            if occupancy is None:
                raise ChairNotBusyError()
            occupancy = self._occupancies.close(
                occupancy.id,
                by_user_id=actor.user_id,
                at=self._clock.now(),
                reason=OccupancyEndReason.FREED,
            )
            self._audit.log(
                FREE,
                model=OCCUPANCY_MODEL,
                object_id=occupancy.id,
                changes={"chair_id": chair.id, "end_reason": str(OccupancyEndReason.FREED)},
            )
        return occupancy


class EndFinishedOccupancies:
    """Ends every open occupancy whose session is over (Celery beat, every minute), reason
    ``session_end``, by the system. Safe to run twice: an ended occupancy is not open any
    more."""

    def __init__(
        self, occupancies: OccupancyRepository, clock: Clock, audit: AuditLogger, uow: UnitOfWork
    ) -> None:
        self._occupancies = occupancies
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self) -> int:
        now = self._clock.now()
        with self._uow:
            finished = self._occupancies.finished(now)
            for occupancy in finished:
                self._occupancies.close(
                    occupancy.id, by_user_id=None, at=now, reason=OccupancyEndReason.SESSION_END
                )
                self._audit.log(
                    SESSION_END,
                    model=OCCUPANCY_MODEL,
                    object_id=occupancy.id,
                    changes={
                        "chair_id": occupancy.chair_id,
                        "end_reason": str(OccupancyEndReason.SESSION_END),
                    },
                    user_id=None,
                )
        return len(finished)


def _ensure_dean(actor: Actor) -> None:
    if actor.role != roles.DEAN:
        raise DeanOnlyError()


class GrantBoardAccess:
    """The dean gives a super admin or management user access to the live chair board
    (DB-24). Giving it again to a user who has it changes nothing."""

    def __init__(
        self,
        access: BoardAccessRepository,
        accounts: AccountsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._access = access
        self._accounts = accounts
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, user_id: int) -> BoardAccessDTO:
        _ensure_dean(actor)
        if not any(self._accounts.has_role(user_id, role) for role in roles.BOARD_GRANTABLE):
            raise NotAnAdminError()
        with self._uow:
            existing = self._access.active(user_id)
            if existing is not None:
                return existing
            grant = self._access.grant(user_id, by_user_id=actor.user_id, at=self._clock.now())
            self._audit.log(
                GRANT, model=BOARD_ACCESS_MODEL, object_id=grant.id, changes={"user_id": user_id}
            )
        return grant


class RevokeBoardAccess:
    """The dean removes a user's access to the live chair board (DB-24). The grant is
    deactivated, never deleted; a user without one is left as they are."""

    def __init__(self, access: BoardAccessRepository, audit: AuditLogger, uow: UnitOfWork) -> None:
        self._access = access
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, user_id: int) -> None:
        _ensure_dean(actor)
        with self._uow:
            grant = self._access.active(user_id)
            if grant is None:
                return
            self._access.revoke(grant.id)
            self._audit.log(
                REVOKE,
                model=BOARD_ACCESS_MODEL,
                object_id=grant.id,
                changes={"user_id": user_id},
            )
