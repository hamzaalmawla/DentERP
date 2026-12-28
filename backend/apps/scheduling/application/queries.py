"""Scheduling query services: reads that depend on the user apply the scope (design
section 8).

P1.5b: the live chair board (the dean and users the dean granted), the supervisor's chair
table for one clinic, and the students a supervisor may seat. P1.8: the distribution
planner, a clinic's day (chair-by-session grid with attendance) and a student's schedule.
None of them carries patient data.
"""

import hashlib
from collections.abc import Iterable, Mapping, Sequence
from datetime import date, timedelta

from apps.core.application.dtos import Actor
from apps.core.domain.errors import NotFoundError
from apps.scheduling.domain import roles
from apps.scheduling.domain.board import chair_state, local_now, session_running
from apps.scheduling.domain.distribution import days_between
from apps.scheduling.domain.seating import limit_passed
from apps.setup.application.dtos import SensorBridgeDTO

from .dtos import (
    BoardChairDTO,
    BoardClinicDTO,
    BoardDTO,
    BoardStudentDTO,
    ChairAssignmentDTO,
    ClinicDayDTO,
    DayCellDTO,
    DayStudentDTO,
    DistributionDTO,
    DistributionEntry,
    OccupancyDTO,
    PlanChairDTO,
    PlanCourseDTO,
    PlanSessionDTO,
    PlanStudentDTO,
    ScheduleEntryDTO,
    SeatableStudentDTO,
    SeatingWarningsDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    BoardAccessRepository,
    ChairAssignmentRepository,
    Clock,
    MaintenanceFacade,
    OccupancyRepository,
    SetupFacade,
)
from .services import (
    at_the_same_time,
    ensure_plan_access,
    ensure_supervisor_of,
    load_course_plan,
)

MAX_SEATABLE = 20


def can_view_board(user_id: int, accounts: AccountsFacade, access: BoardAccessRepository) -> bool:
    """The dean always; anyone else only with an active grant (DB-22, DB-24)."""
    return accounts.has_role(user_id, roles.DEAN) or access.active(user_id) is not None


class _ChairRows:
    """Builds a clinic's card: its session now and every active chair with its state."""

    def __init__(
        self,
        setup: SetupFacade,
        occupancies: OccupancyRepository,
        accounts: AccountsFacade,
        clock: Clock,
        assignments: ChairAssignmentRepository,
        maintenance: MaintenanceFacade,
    ) -> None:
        self._setup = setup
        self._occupancies = occupancies
        self._accounts = accounts
        self._clock = clock
        self._assignments = assignments
        self._maintenance = maintenance

    def clinics(self, clinic_ids: Sequence[int] | None) -> tuple[BoardClinicDTO, ...]:
        now = self._clock.now()
        clinics = (
            [self._setup.get_clinic(pk) for pk in clinic_ids]
            if clinic_ids is not None
            else list(self._setup.list_clinics())
        )
        open_ = {o.chair_id: o for o in self._occupancies.open_in_clinics([c.id for c in clinics])}
        users = self._accounts.get_users(
            sorted({pk for o in open_.values() for pk in (*o.student_ids, o.seated_by_id)})
        )
        return tuple(self._clinic(clinic, now, open_, users) for clinic in clinics)

    def _clinic(self, clinic, now, open_: Mapping[int, OccupancyDTO], users) -> BoardClinicDTO:
        session = session_running(self._setup.list_sessions(clinic.id), now)
        reserved = (
            self._reserved_chair_ids(clinic.id, local_now(now).date(), session.id)
            if session is not None
            else frozenset()
        )
        listed = self._setup.list_chairs(clinic.id)
        blocking = self._blocking([chair.id for chair in listed if not chair.in_service])
        chairs = tuple(
            self._chair(
                chair, open_.get(chair.id), chair.id in reserved, users, blocking.get(chair.id)
            )
            for chair in listed
        )
        return BoardClinicDTO(
            id=clinic.id,
            number=clinic.number,
            name_ar=clinic.name_ar,
            name_en=clinic.name_en,
            layout_rows=clinic.layout_rows,
            layout_cols=clinic.layout_cols,
            session_id=session.id if session else None,
            session_name_ar=session.name_ar if session else "",
            session_name_en=session.name_en if session else "",
            chairs=chairs,
        )

    def _reserved_chair_ids(self, clinic_id: int, day: date, session_id: int) -> frozenset[int]:
        """The "reserved" state: chairs planned in the distribution for this session (P1.8).
        A chair somebody sits at shows busy instead (``chair_state``)."""
        return frozenset(
            a.chair_id
            for a in self._assignments.in_range(clinic_id, day, day)
            if a.session_id == session_id
        )

    def _blocking(self, chair_ids: Sequence[int]) -> dict[int, tuple]:
        """P1.9: chair → (ticket, fault category) of its open blocking ticket (BR-12)."""
        if not chair_ids:
            return {}
        found = {}
        for chair_id, ticket in self._maintenance.blocking_tickets_of(chair_ids).items():
            try:
                category = self._setup.get_fault_category(ticket.category_id)
            except NotFoundError:
                category = None
            found[chair_id] = (ticket, category)
        return found

    @staticmethod
    def _chair(
        chair, occupancy: OccupancyDTO | None, reserved: bool, users, blocking=None
    ) -> BoardChairDTO:
        state = chair_state(
            in_service=chair.in_service, busy=occupancy is not None, reserved=reserved
        )
        fault = _fault(chair, blocking)
        students: tuple[BoardStudentDTO, ...] = ()
        seated_by = None
        if occupancy is not None:
            students = tuple(
                BoardStudentDTO(pk, user.full_name_ar, user.full_name_en, user.university_id)
                for pk in occupancy.student_ids
                if (user := users.get(pk)) is not None
            )
            seated_by = users.get(occupancy.seated_by_id)
        return BoardChairDTO(
            id=chair.id,
            number=chair.number,
            label=chair.label,
            display_name=chair.display_name,
            state=state,
            layout_row=chair.layout_row,
            layout_col=chair.layout_col,
            students=students,
            seated_at=occupancy.seated_at if occupancy else None,
            seated_by_name_ar=seated_by.full_name_ar if seated_by else "",
            seated_by_name_en=seated_by.full_name_en if seated_by else "",
            status_reason="" if chair.in_service else chair.status_reason,
            status_since=fault.pop(
                "status_since", None if chair.in_service else chair.status_since
            ),
            **fault,
        )


def _fault(chair, blocking) -> dict:
    """The blocking ticket's fields of an out-of-service chair (P1.9)."""
    if chair.in_service or blocking is None:
        return {}
    ticket, category = blocking
    return {
        "ticket_id": ticket.id,
        "fault_name_ar": category.name_ar if category else "",
        "fault_name_en": category.name_en if category else "",
        "status_since": ticket.opened_at,
    }


class ChairBoardQuery:
    """The live chair board (DB-22): every active clinic by number, its session now (or
    closed), and every active chair with its state. Only the dean and users with an active
    grant may read it; anyone else is told it does not exist."""

    def __init__(
        self,
        setup: SetupFacade,
        occupancies: OccupancyRepository,
        access: BoardAccessRepository,
        accounts: AccountsFacade,
        clock: Clock,
        assignments: ChairAssignmentRepository,
        maintenance: MaintenanceFacade,
    ) -> None:
        self._setup = setup
        self._occupancies = occupancies
        self._access = access
        self._accounts = accounts
        self._clock = clock
        self._assignments = assignments
        self._maintenance = maintenance
        self._rows = _ChairRows(setup, occupancies, accounts, clock, assignments, maintenance)

    def can_view(self, user_id: int) -> bool:
        return can_view_board(user_id, self._accounts, self._access)

    def _ensure_viewer(self, actor: Actor) -> None:
        if not self.can_view(actor.user_id):
            raise NotFoundError()

    def board(self, actor: Actor, clinic_id: int | None = None) -> BoardDTO:
        self._ensure_viewer(actor)
        clinic_ids = [clinic_id] if clinic_id is not None else None
        return BoardDTO(generated_at=self._clock.now(), clinics=self._rows.clinics(clinic_ids))

    def etag(self, actor: Actor) -> str:
        """Changes after a seat, a free, a status change, a layout change, a change of the
        distribution (P1.8), a change of the blocking tickets of out-of-service chairs (P1.9),
        and when a session starts or ends in any clinic."""
        self._ensure_viewer(actor)
        now = self._clock.now()
        clinics = list(self._setup.list_clinics())
        sessions = [
            (
                clinic.id,
                getattr(session_running(self._setup.list_sessions(clinic.id), now), "id", None),
            )
            for clinic in clinics
        ]
        out = [
            chair.id
            for clinic in clinics
            for chair in self._setup.list_chairs(clinic.id)
            if not chair.in_service
        ]
        blocking = (
            sorted(
                (chair_id, t.id, t.category_id)
                for chair_id, t in self._maintenance.blocking_tickets_of(out).items()
            )
            if out
            else []
        )
        key = repr(
            (
                self._occupancies.version(),
                self._assignments.version(),
                self._setup.chair_layout_version(),
                local_now(now).date().isoformat(),
                sessions,
                blocking,
            )
        )
        return hashlib.sha256(key.encode()).hexdigest()[:32]


class ChairsNowQuery:
    """The supervisor's chair table for one clinic of their scope (SV-15): the same chair rows
    as the board. Other clinics: 404."""

    def __init__(
        self,
        setup: SetupFacade,
        academics: AcademicsFacade,
        occupancies: OccupancyRepository,
        accounts: AccountsFacade,
        clock: Clock,
        assignments: ChairAssignmentRepository,
        maintenance: MaintenanceFacade,
    ) -> None:
        self._setup = setup
        self._academics = academics
        self._rows = _ChairRows(setup, occupancies, accounts, clock, assignments, maintenance)

    def chairs_now(self, actor: Actor, clinic_id: int) -> BoardClinicDTO:
        ensure_supervisor_of(actor, clinic_id, self._academics)
        return self._rows.clinics([clinic_id])[0]

    def chair(self, actor: Actor, chair_id: int) -> tuple[BoardClinicDTO, BoardChairDTO]:
        """One chair with its clinic, for the dashboard's page that seats students (DB-21)."""
        clinic = self.chairs_now(actor, self._setup.get_chair(chair_id).clinic_id)
        for chair in clinic.chairs:
            if chair.id == chair_id:
                return clinic, chair
        raise NotFoundError()  # not an active chair


class SeatableStudentsQuery:
    """Students a supervisor may seat in a clinic of their scope: first the students planned
    in the distribution for the session running now (P1.8), then the students of courses
    that run in the clinic this term (academics), then, with a search text, other students
    by name or university ID (accounts). At most 20."""

    def __init__(
        self,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        occupancies: OccupancyRepository,
        assignments: ChairAssignmentRepository,
        clock: Clock,
    ) -> None:
        self._setup = setup
        self._academics = academics
        self._accounts = accounts
        self._occupancies = occupancies
        self._assignments = assignments
        self._clock = clock

    def _planned_now(self, clinic_id: int) -> dict[int, int]:
        """Student → chair for the session running now in the clinic."""
        now = self._clock.now()
        session = session_running(self._setup.list_sessions(clinic_id), now)
        if session is None:
            return {}
        day = local_now(now).date()
        return {
            a.student_id: a.chair_id
            for a in self._assignments.in_range(clinic_id, day, day)
            if a.session_id == session.id
        }

    def _per_chair(self, clinic_id: int) -> dict[int, int]:
        """Each student of a course that runs in the clinic this term → how many students that
        course allows at one chair, the largest number for a student of several courses."""
        try:
            limits = {
                c.id: c.students_per_chair for c in self._academics.courses_in_clinic(clinic_id)
            }
            eligible = self._academics.eligible_students(clinic_id)
        except NotFoundError:  # no current term
            return {}
        found: dict[int, int] = {}
        for e in eligible:
            found[e.student_id] = max(found.get(e.student_id, 0), limits.get(e.course_id, 0))
        return found

    def seatable(
        self, actor: Actor, clinic_id: int, query: str = "", *, keep: Sequence[int] = ()
    ) -> Sequence[SeatableStudentDTO]:
        """``keep``: students chosen already, listed first whatever the search text is."""
        ensure_supervisor_of(actor, clinic_id, self._academics)
        self._setup.get_clinic(clinic_id)
        query = query.strip()
        planned = self._planned_now(clinic_id)
        eligible = self._per_chair(clinic_id)
        users = self._accounts.get_users(sorted(set(eligible) | set(planned)))
        found_users = [
            user for user in users.values() if roles.STUDENT in user.roles and _matches(user, query)
        ]
        found_users.sort(key=lambda user: (user.id not in planned, user.full_name_ar, user.id))
        kept = [
            user for user in self._accounts.get_users(keep).values() if roles.STUDENT in user.roles
        ]
        kept_ids = {user.id for user in kept}
        found_users = kept + [user for user in found_users if user.id not in kept_ids]
        found = [(user, user.id in eligible) for user in found_users[:MAX_SEATABLE]]
        if query and len(found) < MAX_SEATABLE:
            seen = {user.id for user, _course in found}
            found += [
                (user, False)
                for user in self._accounts.search_users(
                    query, role=roles.STUDENT, limit=MAX_SEATABLE
                )
                if user.id not in seen
            ][: MAX_SEATABLE - len(found)]
        seated = _seated_chairs(self._occupancies.open_of_students([u.id for u, _c in found]))
        return tuple(
            SeatableStudentDTO(
                id=user.id,
                name_ar=user.full_name_ar,
                name_en=user.full_name_en,
                university_id=user.university_id,
                in_clinic_course=course,
                students_per_chair=eligible.get(user.id),
                chair_id=seated.get(user.id),
                planned_chair_id=planned.get(user.id),
            )
            for user, course in found
        )

    def warnings(
        self, actor: Actor, clinic_id: int, student_ids: Sequence[int]
    ) -> SeatingWarningsDTO:
        """What to tell the supervisor before these students are seated in the clinic."""
        ensure_supervisor_of(actor, clinic_id, self._academics)
        chosen = tuple(dict.fromkeys(student_ids))
        per_chair = self._per_chair(clinic_id)
        users = self._accounts.get_users([pk for pk in chosen if pk not in per_chair])
        return SeatingWarningsDTO(
            not_enrolled=tuple(users.values()),
            students_per_chair=limit_passed(per_chair.get(pk) for pk in chosen),
        )


def _matches(user, query: str) -> bool:
    if not query:
        return True
    q = query.casefold()
    return (
        q in user.full_name_ar.casefold()
        or q in user.full_name_en.casefold()
        or (user.university_id or "").casefold().startswith(q)
    )


def _seated_chairs(occupancies: Iterable[OccupancyDTO]) -> dict[int, int]:
    return {pk: o.chair_id for o in occupancies for pk in o.student_ids}


# --- Distribution, clinic day and schedule (P1.8) -------------------------------------------

SCHEDULE_DAYS = 14  # "my schedule for the coming days" (ST-12)


def _sessions(setup: SetupFacade, clinic_id: int) -> tuple[PlanSessionDTO, ...]:
    return tuple(
        PlanSessionDTO(s.id, s.name_ar, s.name_en, s.start_time, s.end_time)
        for s in setup.list_sessions(clinic_id)
    )


def _chairs(setup: SetupFacade, clinic_id: int) -> tuple[PlanChairDTO, ...]:
    return tuple(
        PlanChairDTO(c.id, c.number, c.display_name, c.in_service)
        for c in sorted(setup.list_chairs(clinic_id), key=lambda c: c.number)
    )


def _course(course) -> PlanCourseDTO:
    return PlanCourseDTO(
        course.id, course.code, course.name_ar, course.name_en, course.students_per_chair
    )


def _courses_in(academics: AcademicsFacade, clinic_id: int) -> tuple[PlanCourseDTO, ...]:
    try:
        courses = academics.courses_in_clinic(clinic_id)
    except NotFoundError:  # no current term
        courses = ()
    return tuple(_course(c) for c in sorted(courses, key=lambda c: (c.code, c.id)))


class DistributionQuery:
    """The distribution planner (DB-12): a clinic's chairs and sessions over a date range,
    a course's saved assignments, the chairs other courses hold, the course's students
    planned elsewhere, and the clinic's assignments on out-of-service chairs from today on
    (BR-12). Super admin and dean: every clinic; supervisors: their clinics; management:
    read-only."""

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

    def can_change(self, actor: Actor) -> bool:
        return actor.role != roles.MANAGEMENT

    def clinics(self, actor: Actor):
        """The clinics the actor plans or reads (setup ``ClinicDTO``), by number: every
        clinic for the super admin, the dean and management; a supervisor's own clinics."""
        clinics = self._setup.list_clinics()
        if actor.role in roles.ADMIN_ROLES or actor.role == roles.MANAGEMENT:
            return tuple(clinics)
        if actor.role == roles.SUPERVISOR:
            mine = self._academics.supervisor_clinic_ids(actor.user_id)
            return tuple(c for c in clinics if c.id in mine)
        return ()

    def courses(self, actor: Actor, clinic_id: int) -> tuple[PlanCourseDTO, ...]:
        """The courses that run in the clinic this term."""
        ensure_plan_access(actor, clinic_id, self._academics, change=False)
        return _courses_in(self._academics, clinic_id)

    def today(self) -> date:
        return self._clock.today()

    def plan(
        self, actor: Actor, clinic_id: int, course_id: int | None, start: date, end: date
    ) -> DistributionDTO:
        ensure_plan_access(actor, clinic_id, self._academics, change=False)
        days = days_between(start, end)
        clinic = self._setup.get_clinic(clinic_id)
        courses = _courses_in(self._academics, clinic_id)
        rows = self._assignments.in_range(clinic_id, start, end)
        course = students = None
        entries: tuple[DistributionEntry, ...] = ()
        busy: tuple[tuple[date, int, int], ...] = ()
        if course_id is not None:
            plan = load_course_plan(
                clinic_id, course_id, self._setup, self._academics, self._accounts
            )
            course = _course(self._academics.get_course(course_id))
            users = self._accounts.get_users(plan.enrolled)
            students = tuple(
                PlanStudentDTO(pk, u.full_name_ar, u.full_name_en, u.university_id)
                for pk in plan.enrolled
                if (u := users.get(pk)) is not None
            )
            entries = tuple(
                DistributionEntry(a.day, a.session_id, a.chair_id, a.student_id)
                for a in rows
                if a.course_id == course_id
            )
            elsewhere = (
                a
                for a in self._assignments.of_students(plan.enrolled, start, end)
                if (a.clinic_id, a.course_id) != (clinic_id, course_id)
            )
            busy_then = at_the_same_time(elsewhere, plan.sessions, self._setup)
            busy = tuple(sorted({(a.day, s, a.student_id) for a, s in busy_then}))
        chairs = _chairs(self._setup, clinic_id)
        out_of_service = {c.id for c in chairs if not c.in_service}
        today = self._clock.today()
        affected = tuple(
            a
            for chair_id in sorted(out_of_service)
            for a in self._assignments.for_chair(chair_id, today)
        )
        affected = tuple(sorted(affected, key=lambda a: (a.day, a.session_id, a.chair_id)))
        affected_users = self._accounts.get_users(sorted({a.student_id for a in affected}))
        return DistributionDTO(
            clinic_id=clinic.id,
            clinic_number=clinic.number,
            clinic_name_ar=clinic.name_ar,
            clinic_name_en=clinic.name_en,
            start=start,
            end=end,
            days=tuple(days),
            sessions=_sessions(self._setup, clinic_id),
            chairs=chairs,
            courses=courses,
            course=course,
            students=students or (),
            entries=entries,
            taken=tuple(
                (a.day, a.session_id, a.chair_id, a.course_id)
                for a in rows
                if a.course_id != course_id
            ),
            busy=busy,
            affected=affected,
            can_change=self.can_change(actor),
            affected_students=tuple(
                PlanStudentDTO(u.id, u.full_name_ar, u.full_name_en, u.university_id)
                for u in affected_users.values()
            ),
        )

    def affected_assignments(self, actor: Actor, chair_id: int) -> tuple[ChairAssignmentDTO, ...]:
        """The assignments on a chair from today on, to move when it goes out of service
        (BR-12)."""
        chair = self._setup.get_chair(chair_id)
        ensure_plan_access(actor, chair.clinic_id, self._academics, change=False)
        return tuple(self._assignments.for_chair(chair_id, self._clock.today()))


class ClinicDayQuery:
    """A clinic's chair-by-session grid for a day, with the students and their attendance
    (SV-11, US-21): supervisors for their clinics; on the dashboard also the super admin,
    the dean and (read-only) management."""

    def __init__(
        self,
        assignments: ChairAssignmentRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
    ) -> None:
        self._assignments = assignments
        self._setup = setup
        self._academics = academics
        self._accounts = accounts

    def day(self, actor: Actor, clinic_id: int, day: date) -> ClinicDayDTO:
        ensure_plan_access(actor, clinic_id, self._academics, change=False)
        clinic = self._setup.get_clinic(clinic_id)
        rows = self._assignments.in_range(clinic_id, day, day)
        users = self._accounts.get_users(sorted({a.student_id for a in rows}))
        cells: dict[tuple[int, int, int], list[DayStudentDTO]] = {}
        for a in rows:
            user = users.get(a.student_id)
            cells.setdefault((a.session_id, a.chair_id, a.course_id), []).append(
                DayStudentDTO(
                    assignment_id=a.id,
                    student_id=a.student_id,
                    name_ar=user.full_name_ar if user else "",
                    name_en=user.full_name_en if user else "",
                    university_id=user.university_id if user else None,
                    present=a.present,
                )
            )
        courses = {c.id: c for c in _courses_in(self._academics, clinic_id)}
        for a in rows:
            if a.course_id not in courses:
                courses[a.course_id] = _course(self._academics.get_course(a.course_id))
        return ClinicDayDTO(
            clinic_id=clinic.id,
            clinic_number=clinic.number,
            clinic_name_ar=clinic.name_ar,
            clinic_name_en=clinic.name_en,
            day=day,
            sessions=_sessions(self._setup, clinic_id),
            chairs=_chairs(self._setup, clinic_id),
            courses=tuple(courses.values()),
            cells=tuple(
                DayCellDTO(session_id, chair_id, course_id, tuple(students))
                for (session_id, chair_id, course_id), students in cells.items()
            ),
        )


class ScheduleQuery:
    """``GET /schedule/`` (ST-12): a student's own chairs and sessions from a day on, for the
    coming two weeks; a supervisor's clinics for that one day."""

    def __init__(
        self,
        assignments: ChairAssignmentRepository,
        setup: SetupFacade,
        academics: AcademicsFacade,
        clock: Clock,
    ) -> None:
        self._assignments = assignments
        self._setup = setup
        self._academics = academics
        self._clock = clock

    def schedule(self, actor: Actor, start: date | None = None) -> tuple[ScheduleEntryDTO, ...]:
        start = start or self._clock.today()
        if actor.role == roles.STUDENT:
            rows = self._assignments.of_students(
                [actor.user_id], start, start + timedelta(days=SCHEDULE_DAYS - 1)
            )
        elif actor.role == roles.SUPERVISOR:
            clinic_ids = sorted(self._academics.supervisor_clinic_ids(actor.user_id))
            rows = self._assignments.in_clinics_on(clinic_ids, start) if clinic_ids else []
        else:
            rows = []
        return self._entries(rows)

    def _entries(self, rows: Sequence[ChairAssignmentDTO]) -> tuple[ScheduleEntryDTO, ...]:
        """Each clinic, chair, session list and course is read once."""
        clinics, chairs, sessions, courses = {}, {}, {}, {}
        result = []
        for a in rows:
            if a.clinic_id not in clinics:
                clinics[a.clinic_id] = self._setup.get_clinic(a.clinic_id)
                sessions.update({s.id: s for s in self._setup.list_sessions(a.clinic_id)})
            if a.chair_id not in chairs:
                chairs[a.chair_id] = self._setup.get_chair(a.chair_id)
            if a.course_id not in courses:
                courses[a.course_id] = self._academics.get_course(a.course_id)
            clinic, chair, course = clinics[a.clinic_id], chairs[a.chair_id], courses[a.course_id]
            session = sessions.get(a.session_id)
            result.append(
                ScheduleEntryDTO(
                    assignment_id=a.id,
                    day=a.day,
                    session_id=a.session_id,
                    session_name_ar=session.name_ar if session else "",
                    session_name_en=session.name_en if session else "",
                    start_time=session.start_time if session else None,
                    end_time=session.end_time if session else None,
                    clinic_id=clinic.id,
                    clinic_number=clinic.number,
                    clinic_name_ar=clinic.name_ar,
                    clinic_name_en=clinic.name_en,
                    chair_id=chair.id,
                    chair_display_name=chair.display_name,
                    course_id=course.id,
                    course_code=course.code,
                    course_name_ar=course.name_ar,
                    course_name_en=course.name_en,
                    student_id=a.student_id,
                    present=a.present,
                )
            )
        return tuple(result)


# --- X-ray sensor bridges (ST-16, SV-16) -----------------------------------------------------


class SensorBridgeQuery:
    """``GET /sensor-bridges/``: the X-ray sensor bridges the user may connect to, with their
    pairing codes. A student gets the bridge of the clinic they are seated in now (an open
    occupancy whose session has not ended; at most one); a supervisor gets the bridges of
    every clinic in their scope (academics ``supervisor_clinic_ids``). Anyone else, and a
    student who is not seated, gets none. Clinics without a sensor are left out."""

    def __init__(
        self,
        setup: SetupFacade,
        academics: AcademicsFacade,
        occupancies: OccupancyRepository,
        clock: Clock,
    ) -> None:
        self._setup = setup
        self._academics = academics
        self._occupancies = occupancies
        self._clock = clock

    def my_bridges(self, actor: Actor) -> tuple[SensorBridgeDTO, ...]:
        return tuple(self._setup.sensor_bridges(sorted(self.clinic_ids(actor))))

    def clinic_ids(self, actor: Actor) -> frozenset[int]:
        """BR-16: the clinics whose sensor images the user may see, with a sensor or not."""
        return frozenset(self._clinic_ids(actor))

    def _clinic_ids(self, actor: Actor) -> set[int]:
        if actor.role == roles.STUDENT:
            now = self._clock.now()
            return {
                o.clinic_id
                for o in self._occupancies.open_of_students([actor.user_id])
                if o.is_open and o.ends_at > now
            }
        if actor.role == roles.SUPERVISOR:
            return set(self._academics.supervisor_clinic_ids(actor.user_id))
        return set()
