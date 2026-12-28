"""Fixtures of the scheduling tests (P1.5b, P1.8).

Service tests use in-memory fakes of every port (``fakes``). Database, API and dashboard
tests use ``world``: an Endodontics clinic with three chairs and two sessions, a clinic of
another supervisor, students, a supervisor, the dean, a super admin and a management user.
"""

from dataclasses import dataclass, field
from datetime import UTC, date, datetime, time

import pytest
from django.conf import settings
from django.test import Client

from apps.academics.application.dtos import CourseDTO, CourseType, EnrollmentDTO, SupervisorScopeDTO
from apps.academics.testing import InMemoryAcademicsFacade
from apps.accounts.application.dtos import UserSummaryDTO
from apps.accounts.testing import InMemoryAccountsFacade
from apps.core.application.dtos import Actor
from apps.core.testing import FakeNotifier, FakeUnitOfWork, FixedClock, InMemoryAuditLogger
from apps.maintenance.testing import InMemoryMaintenanceFacade
from apps.scheduling.application.dtos import AttendanceMark, DistributionEntry
from apps.scheduling.application.facade import SchedulingFacadeService
from apps.scheduling.application.queries import (
    ChairBoardQuery,
    ChairsNowQuery,
    ClinicDayQuery,
    DistributionQuery,
    ScheduleQuery,
    SeatableStudentsQuery,
    SensorBridgeQuery,
)
from apps.scheduling.application.services import (
    EndFinishedOccupancies,
    FreeChair,
    GrantBoardAccess,
    MarkAttendance,
    MoveStudent,
    MoveStudentCommand,
    RevokeBoardAccess,
    SaveDistribution,
    SaveDistributionCommand,
    SeatStudent,
    SeatStudentCommand,
    SuggestDistribution,
    SuggestDistributionCommand,
    TellChairOut,
)
from apps.scheduling.testing.stores import (
    InMemoryBoardAccessRepository,
    InMemoryChairAssignmentRepository,
    InMemoryOccupancyRepository,
)
from apps.setup.application.dtos import (
    ChairDTO,
    ChairStatus,
    ClinicDTO,
    ClinicType,
    SessionDTO,
)
from apps.setup.testing import InMemorySetupFacade

PASSWORD = "Strong-Pass-2026"

ENDO, OTHER_CLINIC = 2, 9
CHAIR_A, CHAIR_B, CHAIR_BROKEN, OTHER_CHAIR = 10, 11, 12, 20
MORNING, LATE = 1, 2
DEAN_ID, ADMIN_ID, MANAGER_ID, RECEPTION_ID = 1, 2, 3, 4
SUPERVISOR_ID, OTHER_SUPERVISOR_ID = 30, 31
S1, S2, S3, S4, OUTSIDER = 40, 41, 42, 43, 44
COURSE, OTHER_COURSE = 7, 8

TODAY = date(2026, 12, 1)  # the day of IN_MORNING in Damascus
TOMORROW = date(2026, 12, 2)
YESTERDAY = date(2026, 11, 30)

SUPERVISOR = Actor(SUPERVISOR_ID, "supervisor")
OTHER_SUPERVISOR = Actor(OTHER_SUPERVISOR_ID, "supervisor")
DEAN = Actor(DEAN_ID, "dean")
ADMIN = Actor(ADMIN_ID, "super_admin")
MANAGER = Actor(MANAGER_ID, "management")

# 09:00 in Damascus (UTC+3) on 1 December 2026: the morning session (08:00 to 10:00) runs.
IN_MORNING = datetime(2026, 12, 1, 6, 0, tzinfo=UTC)
BETWEEN_SESSIONS = datetime(2026, 12, 1, 7, 15, tzinfo=UTC)  # 10:15 Damascus
MORNING_END = datetime(2026, 12, 1, 7, 0, tzinfo=UTC)  # 10:00 Damascus


def _user(pk, name, *roles, university_id=None):
    return UserSummaryDTO(pk, f"u{pk}", name, f"User {pk}", university_id, frozenset(roles))


@dataclass
class Fakes:
    setup: InMemorySetupFacade = field(default_factory=InMemorySetupFacade)
    academics: InMemoryAcademicsFacade = field(
        default_factory=lambda: InMemoryAcademicsFacade(current_term_id=1)
    )
    accounts: InMemoryAccountsFacade = field(default_factory=InMemoryAccountsFacade)
    occupancies: InMemoryOccupancyRepository = field(default_factory=InMemoryOccupancyRepository)
    access: InMemoryBoardAccessRepository = field(default_factory=InMemoryBoardAccessRepository)
    assignments: InMemoryChairAssignmentRepository = field(
        default_factory=lambda: InMemoryChairAssignmentRepository({MORNING: 1, LATE: 2})
    )
    clock: FixedClock = field(default_factory=lambda: FixedClock(IN_MORNING))
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)
    maintenance: InMemoryMaintenanceFacade = field(default_factory=InMemoryMaintenanceFacade)
    notifier: FakeNotifier = field(default_factory=FakeNotifier)

    def __post_init__(self) -> None:
        s = self.setup
        s.add_clinic(ClinicDTO(ENDO, "2", "اللبية", "Endo", ClinicType.TREATMENT, None))
        s.add_clinic(ClinicDTO(OTHER_CLINIC, "9", "أخرى", "Other", ClinicType.TREATMENT, None))
        s.add_chair(
            ChairDTO(
                CHAIR_A, ENDO, 1, ChairStatus.IN_SERVICE, label="A1", layout_row=1, layout_col=1
            )
        )
        s.add_chair(ChairDTO(CHAIR_B, ENDO, 2, ChairStatus.IN_SERVICE))
        s.add_chair(
            ChairDTO(
                CHAIR_BROKEN,
                ENDO,
                3,
                ChairStatus.OUT_OF_SERVICE,
                status_reason="Suction pump",
                status_since=datetime(2026, 11, 30, 8, tzinfo=UTC),
            )
        )
        s.add_chair(ChairDTO(OTHER_CHAIR, OTHER_CLINIC, 1, ChairStatus.IN_SERVICE))
        for clinic in (ENDO, OTHER_CLINIC):
            s.add_session(
                SessionDTO(
                    MORNING if clinic == ENDO else 3,
                    "الأولى",
                    "First",
                    time(8),
                    time(10),
                    1,
                    clinic_id=clinic,
                )
            )
            s.add_session(
                SessionDTO(
                    LATE if clinic == ENDO else 4,
                    "الثانية",
                    "Second",
                    time(10, 30),
                    time(12, 30),
                    2,
                    clinic_id=clinic,
                )
            )
        a = self.academics
        a.add_course(
            CourseDTO(
                COURSE,
                "ENDO",
                "لبية",
                "Endo",
                CourseType.CLINICAL,
                7,
                1,
                2,
                False,
                clinic_ids=(ENDO,),
            )
        )
        # A second course in the same clinic, one student per chair, with S4 only.
        a.add_course(
            CourseDTO(
                OTHER_COURSE,
                "PERIO",
                "لثة",
                "Perio",
                CourseType.CLINICAL,
                7,
                1,
                1,
                False,
                clinic_ids=(ENDO,),
            )
        )
        for n, student in enumerate((S1, S2, S3)):
            a.add_enrollment(EnrollmentDTO(100 + n, student, COURSE, 1))
        a.add_enrollment(EnrollmentDTO(110, S4, OTHER_COURSE, 1))
        a.set_scope(SupervisorScopeDTO(SUPERVISOR_ID, clinic_ids=frozenset({ENDO})))
        a.set_scope(SupervisorScopeDTO(OTHER_SUPERVISOR_ID, clinic_ids=frozenset({OTHER_CLINIC})))
        u = self.accounts
        u.add_user(_user(DEAN_ID, "العميد", "dean"))
        u.add_user(_user(ADMIN_ID, "المدير", "super_admin"))
        u.add_user(_user(MANAGER_ID, "الإدارة", "management"))
        u.add_user(_user(RECEPTION_ID, "الاستقبال", "reception"))
        u.add_user(_user(SUPERVISOR_ID, "د. مشرف", "supervisor"))
        u.add_user(_user(OTHER_SUPERVISOR_ID, "د. آخر", "supervisor"))
        u.add_user(_user(S1, "أحمد", "student", university_id="2021001"))
        u.add_user(_user(S2, "بشرى", "student", university_id="2021002"))
        u.add_user(_user(S3, "جود", "student", university_id="2021003"))
        u.add_user(_user(S4, "دانة", "student", university_id="2021004"))
        u.add_user(_user(OUTSIDER, "هادي", "student", university_id="2022009"))

    # --- Services and queries ---------------------------------------------------------

    def seat_service(self) -> SeatStudent:
        return SeatStudent(
            self.occupancies,
            self.setup,
            self.academics,
            self.accounts,
            self.clock,
            self.audit,
            self.uow,
            self.assignments,
        )

    def seat(self, chair_id=CHAIR_A, student_ids=(S1,), actor=SUPERVISOR):
        return self.seat_service().execute(actor, SeatStudentCommand(chair_id, list(student_ids)))

    def free(self, chair_id=CHAIR_A, actor=SUPERVISOR):
        return FreeChair(
            self.occupancies, self.setup, self.academics, self.clock, self.audit, self.uow
        ).execute(actor, chair_id)

    def end_finished(self) -> int:
        return EndFinishedOccupancies(self.occupancies, self.clock, self.audit, self.uow).execute()

    def grant(self, user_id, actor=DEAN):
        return GrantBoardAccess(
            self.access, self.accounts, self.clock, self.audit, self.uow
        ).execute(actor, user_id)

    def revoke(self, user_id, actor=DEAN):
        return RevokeBoardAccess(self.access, self.audit, self.uow).execute(actor, user_id)

    def board_query(self) -> ChairBoardQuery:
        return ChairBoardQuery(
            self.setup,
            self.occupancies,
            self.access,
            self.accounts,
            self.clock,
            self.assignments,
            self.maintenance,
        )

    def chairs_now(self) -> ChairsNowQuery:
        return ChairsNowQuery(
            self.setup,
            self.academics,
            self.occupancies,
            self.accounts,
            self.clock,
            self.assignments,
            self.maintenance,
        )

    def seatable(self) -> SeatableStudentsQuery:
        return SeatableStudentsQuery(
            self.setup,
            self.academics,
            self.accounts,
            self.occupancies,
            self.assignments,
            self.clock,
        )

    def facade(self) -> SchedulingFacadeService:
        return SchedulingFacadeService(
            occupancies=self.occupancies,
            access=self.access,
            accounts=self.accounts,
            assignments=self.assignments,
            sensors=self.sensor_bridges(),
            tell_chair_out=TellChairOut(
                self.occupancies,
                self.assignments,
                self.setup,
                self.academics,
                self.accounts,
                self.notifier,
                self.clock,
            ),
        )

    # --- Distribution and attendance (P1.8) --------------------------------------------

    def suggest(self, start=TODAY, end=TOMORROW, course=COURSE, clinic=ENDO, actor=ADMIN):
        return SuggestDistribution(
            self.assignments, self.setup, self.academics, self.accounts, self.clock
        ).execute(actor, SuggestDistributionCommand(clinic, course, start, end))

    def save(self, entries, slots=(), course=COURSE, clinic=ENDO, actor=ADMIN):
        return SaveDistribution(
            self.assignments,
            self.setup,
            self.academics,
            self.accounts,
            self.clock,
            self.audit,
            self.uow,
        ).execute(
            actor,
            SaveDistributionCommand(
                clinic,
                course,
                tuple(slots),
                tuple(DistributionEntry(*entry) for entry in entries),
            ),
        )

    def move(self, assignment_id, chair_id, actor=SUPERVISOR):
        return MoveStudent(
            self.assignments, self.setup, self.academics, self.clock, self.audit, self.uow
        ).execute(actor, MoveStudentCommand(assignment_id, chair_id))

    def mark(self, marks, actor=SUPERVISOR):
        return MarkAttendance(
            self.assignments, self.academics, self.clock, self.audit, self.uow
        ).execute(actor, [AttendanceMark(pk, present) for pk, present in marks])

    def distribution(self) -> DistributionQuery:
        return DistributionQuery(
            self.assignments, self.setup, self.academics, self.accounts, self.clock
        )

    def clinic_day(self) -> ClinicDayQuery:
        return ClinicDayQuery(self.assignments, self.setup, self.academics, self.accounts)

    def schedule(self) -> ScheduleQuery:
        return ScheduleQuery(self.assignments, self.setup, self.academics, self.clock)

    def sensor_bridges(self) -> SensorBridgeQuery:
        return SensorBridgeQuery(self.setup, self.academics, self.occupancies, self.clock)


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()


# --- Database, API and dashboard tests ----------------------------------------------------


@dataclass
class World:
    clinic: object
    other_clinic: object
    chairs: list
    other_chair: object
    broken: object
    supervisor: object
    other_supervisor: object
    students: list
    dean: object
    admin: object
    manager: object
    course: object = None


@pytest.fixture
def make_user(db):
    from apps.accounts.models import Role, User, UserRole

    def make(username: str, *roles: str, **fields):
        fields.setdefault("full_name_ar", f"مستخدم {username}")
        user = User.objects.create_user(username, PASSWORD, **fields)
        for code in roles:
            # get_or_create: a transactional test before this one may have emptied the table.
            role, _new = Role.objects.get_or_create(
                code=code, defaults={"name_ar": code, "name_en": code}
            )
            UserRole.objects.create(user=user, role=role)
        return user

    return make


@pytest.fixture
def world(make_user) -> World:
    from apps.academics.models import Course, CourseClinic, Enrollment, SupervisorScope
    from apps.setup.models import Chair, Clinic, Department, Session, Term

    term = Term.objects.create(
        name="2026-2027 Fall",
        start_date=date(2026, 9, 14),
        end_date=date(2027, 1, 29),
        is_current=True,
    )
    department = Department.objects.create(name_ar="اللبية", name_en="Endodontics")
    clinic = Clinic.objects.create(number="2", name_ar="اللبية", name_en="Endo", type="treatment")
    other = Clinic.objects.create(number="9", name_ar="أخرى", name_en="Other", type="treatment")
    chairs = [
        Chair.objects.create(clinic=clinic, number=n, label=f"A{n}", layout_row=1, layout_col=n)
        for n in (1, 2)
    ]
    broken = Chair.objects.create(clinic=clinic, number=3, status="out_of_service")
    other_chair = Chair.objects.create(clinic=other, number=1)
    for target in (clinic, other):
        Session.objects.create(
            clinic=target,
            name_ar="الأولى",
            name_en="First",
            start_time=time(8),
            end_time=time(10),
            order=1,
        )
        Session.objects.create(
            clinic=target,
            name_ar="الثانية",
            name_en="Second",
            start_time=time(10, 30),
            end_time=time(12, 30),
            order=2,
        )
    course = Course.objects.create(
        code="ENDO",
        name_ar="لبية",
        name_en="Endo",
        type="clinical",
        department=department,
        term=term,
        students_per_chair=2,
    )
    CourseClinic.objects.create(course=course, clinic=clinic)
    supervisor = make_user("sup", "supervisor", full_name_ar="د. مشرف")
    other_supervisor = make_user("sup2", "supervisor")
    SupervisorScope.objects.create(supervisor=supervisor, clinic=clinic)
    SupervisorScope.objects.create(supervisor=other_supervisor, clinic=other)
    students = [
        make_user(f"s{n}", "student", full_name_ar=f"طالب {n}", university_id=f"20210{n}")
        for n in range(1, 5)
    ]
    for student in students[:3]:
        Enrollment.objects.create(student=student, course=course, term=term)
    return World(
        clinic=clinic,
        other_clinic=other,
        chairs=chairs,
        other_chair=other_chair,
        broken=broken,
        supervisor=supervisor,
        other_supervisor=other_supervisor,
        students=students,
        dean=make_user("dean", "dean", full_name_ar="العميد"),
        admin=make_user("admin", "super_admin"),
        manager=make_user("manager", "management"),
        course=course,
    )


@pytest.fixture
def api_as():
    from apps.accounts.testing.api import bearer, login

    def make(user, language: str = "en"):
        response = login(user.username, PASSWORD)
        assert response.status_code == 200, response.json()
        return bearer(response.json()["access"], language=language)

    return make


@pytest.fixture
def dashboard_as():
    def make(user, language: str = "en"):
        client = Client()
        client.cookies[settings.LANGUAGE_COOKIE_NAME] = language
        client.force_login(user)
        return client

    return make


@pytest.fixture
def at_damascus(monkeypatch):
    """Freeze the real clock of the containers at a moment (UTC aware)."""
    from apps.core import container as core
    from apps.core.testing import FixedClock as Clock

    def freeze(moment: datetime) -> Clock:
        clock = Clock(moment)
        monkeypatch.setattr(core, "clock", lambda: clock)
        return clock

    return freeze
