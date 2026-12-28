"""Scheduling use cases: one class per use case, built in ``container.py`` (design section 5).

P1.5b: seating students at chairs and freeing them (SV-15, BR-15), ending occupancies when
their session is over, and the dean's grants of the live chair board (DB-24). P1.8: the
chair distribution (suggest, save, move a student), attendance, and seating a planned
student marks them present.
"""

from collections import defaultdict
from collections.abc import Iterable, Iterator, Sequence
from dataclasses import dataclass
from datetime import date

from apps.core.application.dtos import Actor, NotificationTarget
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.scheduling.domain import roles
from apps.scheduling.domain.board import (
    MAX_STUDENTS_PER_CHAIR,
    MIN_STUDENTS_PER_CHAIR,
    is_soon,
    local_now,
    session_end,
    session_running,
)
from apps.scheduling.domain.distribution import (
    Placement,
    Slot,
    by_slot,
    check_overlaps,
    check_slot,
    days_between,
    hours_overlap,
    overlapping_sessions,
    suggest,
)
from apps.scheduling.domain.errors import (
    AttendanceInFutureError,
    ChairBusyError,
    ChairFullError,
    ChairNotBusyError,
    ChairNotInClinicError,
    ChairNotPlannableError,
    ChairOutOfServiceError,
    ChairTakenError,
    CourseNotInClinicError,
    DayInPastError,
    DeanOnlyError,
    NoSessionNowError,
    NotAnAdminError,
    NotAStudentError,
    NotEnrolledError,
    SessionNotInClinicError,
    StudentAlreadySeatedError,
    StudentElsewhereError,
    StudentsCountError,
    StudentTwiceError,
)

from .dtos import (
    AttendanceMark,
    BoardAccessDTO,
    ChairAssignmentDTO,
    DistributionEntry,
    NewOccupancy,
    OccupancyDTO,
    OccupancyEndReason,
    SavedDistributionDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AuditLogger,
    BoardAccessRepository,
    ChairAssignmentRepository,
    Clock,
    Notifier,
    OccupancyRepository,
    SetupFacade,
    UnitOfWork,
)

OCCUPANCY_MODEL = "scheduling.ChairOccupancy"
ASSIGNMENT_MODEL = "scheduling.ChairAssignment"
BOARD_ACCESS_MODEL = "scheduling.ChairBoardAccess"
SEAT = "seat"
FREE = "free"
SESSION_END = "session_end"
GRANT = "grant"
REVOKE = "revoke"
SAVE_DISTRIBUTION = "save_distribution"
MOVE = "move"
MARK_ATTENDANCE = "mark_attendance"


def ensure_supervisor_of(actor: Actor, clinic_id: int, academics: AcademicsFacade) -> None:
    """A supervisor with the clinic in scope (academics ``supervisor_clinic_ids``); anyone
    else is told the chair does not exist (design section 8)."""
    if actor.role != roles.SUPERVISOR or clinic_id not in academics.supervisor_clinic_ids(
        actor.user_id
    ):
        raise NotFoundError()


def ensure_plan_access(
    actor: Actor, clinic_id: int, academics: AcademicsFacade, *, change: bool
) -> None:
    """Who works on a clinic's distribution and attendance (design section 11): the super
    admin and the dean (``ADMIN_ROLES``) for every clinic, a supervisor for the clinics of
    their scope, management read-only (``permission_denied`` on a change). Anyone else, and
    a supervisor outside their scope, is told the clinic does not exist."""
    if actor.role in roles.ADMIN_ROLES:
        return
    if actor.role == roles.MANAGEMENT:
        if change:
            raise AccessDeniedError()
        return
    ensure_supervisor_of(actor, clinic_id, academics)


@dataclass(frozen=True, slots=True)
class SeatStudentCommand:
    chair_id: int
    student_ids: Sequence[int]


class SeatStudent:
    """A supervisor gives a free chair to one to three students when they start work (SV-15,
    BR-15): during a session of the chair's clinic, an in-service chair (BR-12) that is not
    busy, students not seated elsewhere. Students planned in the distribution for this
    session of the clinic are marked present (P1.8). Notifications: none."""

    def __init__(
        self,
        occupancies: OccupancyRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
        assignments: ChairAssignmentRepository,
    ) -> None:
        self._assignments = assignments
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
            self._mark_planned_present(actor, occupancy)
        return occupancy

    def _mark_planned_present(self, actor: Actor, occupancy: OccupancyDTO) -> None:
        """Planned students of this session in this clinic came: present (decisions.md P1.8)."""
        planned = [
            a
            for a in self._assignments.of_students(
                occupancy.student_ids, occupancy.day, occupancy.day
            )
            if a.clinic_id == occupancy.clinic_id and a.session_id == occupancy.session_id
        ]
        for assignment in planned:
            if assignment.present:
                continue
            self._assignments.mark(
                assignment.id, True, by_user_id=actor.user_id, at=occupancy.seated_at
            )
            self._audit.log(
                MARK_ATTENDANCE,
                model=ASSIGNMENT_MODEL,
                object_id=assignment.id,
                changes={"present": True, "occupancy_id": occupancy.id},
            )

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


class TellChairOut:
    """A chair went out of service (BR-12, SYS-03): tells the students who sit there now or are
    planned on it soon (``domain.board.is_soon``), and the clinic's supervisors, who move them.
    The person who did it is not told. Nobody is moved and no seating ends here.

    Setup's ``SetChairStatus`` calls it after its commit, whoever took the chair out."""

    def __init__(
        self,
        occupancies: OccupancyRepository,
        assignments: ChairAssignmentRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        notifier: Notifier,
        clock: Clock,
    ) -> None:
        self._occupancies = occupancies
        self._assignments = assignments
        self._setup = setup
        self._academics = academics
        self._accounts = accounts
        self._notifier = notifier
        self._clock = clock

    def execute(self, chair_id: int, by_user_id: int | None) -> None:
        chair = self._setup.get_chair(chair_id)
        clinic = self._setup.get_clinic(chair.clinic_id)
        students = self._students(chair) - {by_user_id}
        supervisors = {
            user.id
            for user in self._accounts.users_with_role(roles.SUPERVISOR)
            if chair.clinic_id in self._academics.supervisor_clinic_ids(user.id)
        } - {by_user_id}
        params = {
            "chair_id": chair.id,
            "clinic_id": clinic.id,
            "chair": chair.label or str(chair.number),
            "clinic_name_ar": clinic.name_ar,
            "clinic_name_en": clinic.name_en,
        }
        target = NotificationTarget("chair", chair.id)
        if students:
            self._notifier.notify(
                sorted(students),
                "chair_out_student",
                "notifications.chair_out_student.title",
                "notifications.chair_out_student.body",
                params,
                target,
            )
        if supervisors:
            self._notifier.notify(
                sorted(supervisors),
                "chair_out_supervisor",
                "notifications.chair_out_supervisor.title",
                "notifications.chair_out_supervisor.body",
                {**params, "students": len(students)},
                target,
            )

    def _students(self, chair) -> set[int]:
        now = self._clock.now()
        ends = {s.id: s.end_time for s in self._setup.list_sessions(chair.clinic_id)}
        planned = {
            a.student_id
            for a in self._assignments.for_chair(chair.id, self._clock.today())
            if a.session_id in ends and is_soon(a.day, ends[a.session_id], now)
        }
        # Not ``open_on_chair``: it locks the row, and after the commit there is no transaction.
        seated = {
            pk
            for occupancy in self._occupancies.open_in_clinics([chair.clinic_id])
            if occupancy.chair_id == chair.id
            for pk in occupancy.student_ids
        }
        return planned | seated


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


# --- Distribution and attendance (P1.8) -----------------------------------------------------


@dataclass(frozen=True, slots=True)
class _CoursePlan:
    """What a course's distribution in a clinic is checked against."""

    course_id: int
    students_per_chair: int
    enrolled: tuple[int, ...]  # active students, by Arabic name
    chairs: dict  # chair id → setup ChairDTO (active chairs of the clinic)
    sessions: tuple  # setup SessionDTO, in order


def load_course_plan(
    clinic_id: int,
    course_id: int,
    setup: SetupFacade,
    academics: AcademicsFacade,
    accounts: AccountsFacade,
) -> _CoursePlan:
    setup.get_clinic(clinic_id)
    course = academics.get_course(course_id)
    if clinic_id not in course.clinic_ids:
        raise CourseNotInClinicError()
    enrolled_ids = sorted(
        {e.student_id for e in academics.enrollments_of_course(course.id, term_id=course.term_id)}
    )
    users = accounts.get_users(enrolled_ids)
    enrolled = sorted(
        (u for u in users.values() if roles.STUDENT in u.roles),
        key=lambda u: (u.full_name_ar, u.id),
    )
    return _CoursePlan(
        course_id=course.id,
        students_per_chair=course.students_per_chair,
        enrolled=tuple(u.id for u in enrolled),
        chairs={chair.id: chair for chair in setup.list_chairs(clinic_id)},
        sessions=tuple(setup.list_sessions(clinic_id)),
    )


def _sessions_of(clinic_id: int, setup: SetupFacade) -> dict:
    """The clinic's sessions by id; none for a clinic that is no longer there."""
    try:
        return {s.id: s for s in setup.list_sessions(clinic_id)}
    except NotFoundError:
        return {}


def at_the_same_time(
    planned: Iterable[ChairAssignmentDTO], sessions: Sequence, setup: SetupFacade
) -> Iterator[tuple[ChairAssignmentDTO, int]]:
    """Each assignment, of any clinic, with each of ``sessions`` whose hours it overlaps on its
    day. An assignment in a session its clinic no longer has takes no time: no screen shows
    it, so nobody could clear it."""
    hours: dict[int, dict] = {}  # clinic id → session id → setup SessionDTO
    for a in planned:
        if a.clinic_id not in hours:
            hours[a.clinic_id] = _sessions_of(a.clinic_id, setup)
        theirs = hours[a.clinic_id].get(a.session_id)
        for session in sessions:
            if session.id == a.session_id or (theirs and hours_overlap(session, theirs)):
                yield a, session.id


@dataclass(frozen=True, slots=True)
class SuggestDistributionCommand:
    clinic_id: int
    course_id: int
    start: date
    end: date


class SuggestDistribution:
    """Suggests a fair distribution of a course's enrolled students over the in-service
    chairs and the sessions of a clinic for a date range (DB-12, US-20). Nothing is saved:
    the planner shows it, and ``SaveDistribution`` stores what the user keeps.

    Each session of each day from today on gets the chairs no other course holds then, each
    with up to the course's students per chair; out-of-service chairs are never used
    (BR-12); students planned elsewhere at overlapping hours, in any
    clinic, are skipped."""

    def __init__(
        self,
        assignments: ChairAssignmentRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        clock: Clock,
    ) -> None:
        self._assignments = assignments
        self._setup = setup
        self._academics = academics
        self._accounts = accounts
        self._clock = clock

    def execute(
        self, actor: Actor, command: SuggestDistributionCommand
    ) -> tuple[DistributionEntry, ...]:
        ensure_plan_access(actor, command.clinic_id, self._academics, change=True)
        days = days_between(command.start, command.end)
        plan = load_course_plan(
            command.clinic_id, command.course_id, self._setup, self._academics, self._accounts
        )
        today = self._clock.today()
        slots = [Slot(day, s.id) for day in days if day >= today for s in plan.sessions]
        in_service = [
            c.id for c in sorted(plan.chairs.values(), key=lambda c: c.number) if c.in_service
        ]
        taken: dict[Slot, set[int]] = defaultdict(set)
        for a in self._assignments.in_range(command.clinic_id, command.start, command.end):
            if a.course_id != plan.course_id:
                taken[Slot(a.day, a.session_id)].add(a.chair_id)
        busy: dict[Slot, set[int]] = defaultdict(set)
        elsewhere = (
            a
            for a in self._assignments.of_students(plan.enrolled, command.start, command.end)
            if (a.clinic_id, a.course_id) != (command.clinic_id, plan.course_id)
        )
        for a, session_id in at_the_same_time(elsewhere, plan.sessions, self._setup):
            busy[Slot(a.day, session_id)].add(a.student_id)
        placements = suggest(
            slots,
            {slot: [c for c in in_service if c not in taken[slot]] for slot in slots},
            plan.enrolled,
            busy,
            plan.students_per_chair,
            overlapping_sessions(plan.sessions),
        )
        return tuple(
            DistributionEntry(p.day, p.session_id, p.chair_id, p.student_id) for p in placements
        )


@dataclass(frozen=True, slots=True)
class SaveDistributionCommand:
    """The course's distribution in the clinic for some sessions of some days: for every
    slot in ``slots`` (and every slot an entry names), the course's assignments become
    exactly the entries of that slot. A slot with no entries is cleared."""

    clinic_id: int
    course_id: int
    slots: tuple[tuple[date, int], ...]
    entries: tuple[DistributionEntry, ...]


class SaveDistribution:
    """Saves a course's distribution per date and session (DB-12, US-20): only today and
    later days, sessions and chairs of the clinic, in-service chairs only (BR-12), enrolled
    students only, at most the course's students per chair on a chair, one course per chair
    in a session, a student in one place at a time in any clinic. One transaction, audited."""

    def __init__(
        self,
        assignments: ChairAssignmentRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._assignments = assignments
        self._setup = setup
        self._academics = academics
        self._accounts = accounts
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SaveDistributionCommand) -> SavedDistributionDTO:
        ensure_plan_access(actor, command.clinic_id, self._academics, change=True)
        plan = load_course_plan(
            command.clinic_id, command.course_id, self._setup, self._academics, self._accounts
        )
        placements = [
            Placement(e.day, e.session_id, e.chair_id, e.student_id) for e in command.entries
        ]
        grouped = by_slot(placements)
        slots = sorted({Slot(d, s) for d, s in command.slots} | set(grouped))
        if not slots:
            return SavedDistributionDTO(0, 0, 0)
        self._check(plan, slots, placements, grouped)
        start, end = slots[0].day, slots[-1].day
        with self._uow:
            self._assignments.lock_all()
            self._assignments.lock_clinic(command.clinic_id)
            self._check_chairs(command.clinic_id, plan, start, end, placements)
            self._check_students(command.clinic_id, plan, slots, placements)
            added = removed = kept = 0
            for slot in slots:
                saved = self._assignments.replace_slot(
                    command.clinic_id,
                    plan.course_id,
                    slot.day,
                    slot.session_id,
                    [(p.chair_id, p.student_id) for p in grouped.get(slot, ())],
                )
                added, removed, kept = (
                    added + saved.added,
                    removed + saved.removed,
                    kept + saved.kept,
                )
            self._audit.log(
                SAVE_DISTRIBUTION,
                model=ASSIGNMENT_MODEL,
                changes={
                    "clinic_id": command.clinic_id,
                    "course_id": plan.course_id,
                    "slots": [[s.day.isoformat(), s.session_id] for s in slots],
                    "added": added,
                    "removed": removed,
                },
            )
        return SavedDistributionDTO(added=added, removed=removed, kept=kept)

    def _check(self, plan: _CoursePlan, slots, placements, grouped) -> None:
        today = self._clock.today()
        session_ids = {s.id for s in plan.sessions}
        for slot in slots:
            if slot.day < today:
                raise DayInPastError(slot.day)
            if slot.session_id not in session_ids:
                raise SessionNotInClinicError(slot.session_id)
        enrolled = set(plan.enrolled)
        for p in placements:
            chair = plan.chairs.get(p.chair_id)
            if chair is None:
                raise ChairNotInClinicError(p.chair_id)
            if not chair.in_service:
                raise ChairNotPlannableError(p.chair_id)
            if p.student_id not in enrolled:
                raise NotEnrolledError(p.student_id)
        for slot_placements in grouped.values():
            check_slot(slot_placements, plan.students_per_chair)
        check_overlaps(placements, overlapping_sessions(plan.sessions))

    def _check_chairs(self, clinic_id, plan, start, end, placements) -> None:
        """The chairs other courses hold, read under the lock."""
        taken = {
            (a.day, a.session_id, a.chair_id)
            for a in self._assignments.in_range(clinic_id, start, end)
            if a.course_id != plan.course_id
        }
        for p in placements:
            if (p.day, p.session_id, p.chair_id) in taken:
                raise ChairTakenError(p.chair_id, p.day, p.session_id)

    def _check_students(self, clinic_id, plan, slots, placements) -> None:
        """Where the same students already are, in any clinic, read under the lock. The slots
        being saved are left out: this save replaces them."""
        if not placements:
            return
        days = [p.day for p in placements]
        replaced = {(clinic_id, plan.course_id, slot.day, slot.session_id) for slot in slots}
        planned = (
            a
            for a in self._assignments.of_students(
                sorted({p.student_id for p in placements}), min(days), max(days)
            )
            if (a.clinic_id, a.course_id, a.day, a.session_id) not in replaced
        )
        elsewhere = {
            (a.day, session_id, a.student_id): a
            for a, session_id in at_the_same_time(planned, plan.sessions, self._setup)
        }
        for p in placements:
            there = elsewhere.get((p.day, p.session_id, p.student_id))
            if there is not None:
                raise self._elsewhere_error(p, there)

    def _elsewhere_error(self, placement: Placement, there: ChairAssignmentDTO):
        """Says where the student is; without the place when it is not known."""
        student_id, day, session_id = placement.student_id, placement.day, placement.session_id
        session = _sessions_of(there.clinic_id, self._setup).get(there.session_id)
        student = self._accounts.get_users([student_id]).get(student_id)
        if session is None or student is None or not student.university_id:
            return StudentTwiceError(student_id, day, session_id)
        return StudentElsewhereError(
            student_id,
            day,
            session_id,
            university_id=student.university_id,
            clinic_number=self._setup.get_clinic(there.clinic_id).number,
            start_time=session.start_time,
            end_time=session.end_time,
        )


@dataclass(frozen=True, slots=True)
class MoveStudentCommand:
    assignment_id: int
    chair_id: int


class MoveStudent:
    """Moves a planned student to another chair of the same clinic for that one session
    (SV-11, "adjust the distribution"): today or later, an in-service chair (BR-12) that no
    other course holds then and that has room for the course's students per chair."""

    def __init__(
        self,
        assignments: ChairAssignmentRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._assignments = assignments
        self._setup = setup
        self._academics = academics
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: MoveStudentCommand) -> ChairAssignmentDTO:
        assignment = self._assignments.get(command.assignment_id)
        if assignment is None:
            raise NotFoundError()
        ensure_plan_access(actor, assignment.clinic_id, self._academics, change=True)
        if assignment.day < self._clock.today():
            raise DayInPastError(assignment.day)
        try:
            chair = self._setup.get_chair(command.chair_id)
        except NotFoundError:
            raise ChairNotInClinicError(command.chair_id) from None
        if chair.clinic_id != assignment.clinic_id:
            raise ChairNotInClinicError(chair.id)
        if not chair.in_service:
            raise ChairNotPlannableError(chair.id)
        if chair.id == assignment.chair_id:
            return assignment
        with self._uow:
            self._assignments.lock_clinic(assignment.clinic_id)
            on_chair = [
                a
                for a in self._assignments.in_range(
                    assignment.clinic_id, assignment.day, assignment.day
                )
                if a.session_id == assignment.session_id and a.chair_id == chair.id
            ]
            if any(a.course_id != assignment.course_id for a in on_chair):
                raise ChairTakenError(chair.id, assignment.day, assignment.session_id)
            per_chair = self._academics.students_per_chair(assignment.course_id)
            if len(on_chair) >= per_chair:
                raise ChairFullError(chair.id, per_chair)
            moved = self._assignments.move(assignment.id, chair.id)
            self._audit.log(
                MOVE,
                model=ASSIGNMENT_MODEL,
                object_id=assignment.id,
                changes={"chair_id": [assignment.chair_id, chair.id]},
            )
        return moved


class MarkAttendance:
    """Marks students present or absent, in bulk (SV-11, US-21): a supervisor for the
    clinics of their scope, the super admin and the dean for every clinic. Only on the day
    of the session or after it. A mark can be changed; each change is audited."""

    def __init__(
        self,
        assignments: ChairAssignmentRepository,
        academics: AcademicsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._assignments = assignments
        self._academics = academics
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(
        self, actor: Actor, marks: Sequence[AttendanceMark]
    ) -> tuple[ChairAssignmentDTO, ...]:
        found = []
        for mark in marks:
            assignment = self._assignments.get(mark.assignment_id)
            if assignment is None:
                raise NotFoundError()
            ensure_plan_access(actor, assignment.clinic_id, self._academics, change=True)
            found.append((assignment, mark.present))
        today = self._clock.today()
        if any(assignment.day > today for assignment, _present in found):
            raise AttendanceInFutureError()
        now = self._clock.now()
        result = []
        with self._uow:
            for assignment, present in found:
                if assignment.present is present:
                    result.append(assignment)
                    continue
                result.append(
                    self._assignments.mark(assignment.id, present, by_user_id=actor.user_id, at=now)
                )
                self._audit.log(
                    MARK_ATTENDANCE,
                    model=ASSIGNMENT_MODEL,
                    object_id=assignment.id,
                    changes={"present": [assignment.present, present]},
                )
        return tuple(result)
