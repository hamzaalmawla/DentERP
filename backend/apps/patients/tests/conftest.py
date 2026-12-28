from dataclasses import dataclass, field
from datetime import date

import pytest
from django.conf import settings
from django.test import Client

from apps.academics.application.dtos import (
    CourseDTO,
    CourseType,
    EnrollmentDTO,
    SupervisorScopeDTO,
)
from apps.academics.testing import InMemoryAcademicsFacade
from apps.accounts.application.dtos import UserSummaryDTO
from apps.accounts.models import Role, User, UserRole
from apps.accounts.testing import InMemoryAccountsFacade
from apps.accounts.testing.api import bearer, login
from apps.core.testing import FakeNotifier, FakeUnitOfWork, FixedClock, InMemoryAuditLogger
from apps.diagnosis.testing import InMemoryDiagnosisFacade
from apps.patients.application.facade import PatientsFacadeService
from apps.patients.application.queries import (
    PatientQueries,
    QueueQueries,
    ResolveScope,
    StudentChoices,
)
from apps.patients.application.services import (
    AssignFromQueue,
    CancelQueueEntry,
    EditPatientDetails,
    RegisterPatient,
    RegisterPatientCommand,
    SendToDiagnosisQueue,
    SendToQueueCommand,
    TransferPatient,
)
from apps.patients.testing import InMemoryPatientsStore
from apps.setup.application.dtos import ClinicDTO, ClinicType, TermDTO
from apps.setup.testing import InMemorySetupFacade
from apps.workcards.testing import InMemoryWorkcardsFacade

from .helpers import (
    ADMIN,
    DIAG_COURSE,
    DIAG_SUPERVISOR,
    DIAGNOSIS_CLINIC,
    ENDO_CLINIC,
    ENDO_COURSE,
    ENDO_STUDENT,
    ENDO_SUPERVISOR,
    LONE_STUDENT,
    OTHER_DIAGNOSIS_CLINIC,
    PASSWORD,
    RECEPTION,
    STUDENT,
    TERM,
    details,
)

# --- Service tests: every port is an in-memory fake -----------------------------------


def _setup() -> InMemorySetupFacade:
    setup = InMemorySetupFacade()
    setup.add_term(TermDTO(TERM, "2026-2027 Fall", date(2026, 9, 14), date(2027, 1, 29), True))
    for clinic in (
        ClinicDTO(DIAGNOSIS_CLINIC, "1", "التشخيص", "Diagnosis", ClinicType.DIAGNOSIS, None),
        ClinicDTO(ENDO_CLINIC, "2", "اللبية", "Endodontics", ClinicType.TREATMENT, None),
        ClinicDTO(
            OTHER_DIAGNOSIS_CLINIC, "3", "تشخيص 2", "Diagnosis 2", ClinicType.DIAGNOSIS, None
        ),
    ):
        setup.add_clinic(clinic)
    return setup


def _course(course_id, code, clinic_id) -> CourseDTO:
    return CourseDTO(
        course_id, code, code, code, CourseType.CLINICAL, 1, TERM, 1, False, clinic_ids=(clinic_id,)
    )


def _academics() -> InMemoryAcademicsFacade:
    academics = InMemoryAcademicsFacade(current_term_id=TERM)
    academics.add_course(_course(DIAG_COURSE, "DIAG", DIAGNOSIS_CLINIC))
    academics.add_course(_course(ENDO_COURSE, "ENDO", ENDO_CLINIC))
    academics.add_enrollment(EnrollmentDTO(1, STUDENT, DIAG_COURSE, TERM))
    academics.add_enrollment(EnrollmentDTO(2, ENDO_STUDENT, ENDO_COURSE, TERM))
    # One supervisor by clinic, one by course.
    academics.set_scope(
        SupervisorScopeDTO(DIAG_SUPERVISOR, clinic_ids=frozenset({DIAGNOSIS_CLINIC}))
    )
    academics.set_scope(SupervisorScopeDTO(ENDO_SUPERVISOR, course_ids=frozenset({ENDO_COURSE})))
    return academics


def _accounts() -> InMemoryAccountsFacade:
    accounts = InMemoryAccountsFacade()
    for user_id, name in ((STUDENT, "سامر"), (ENDO_STUDENT, "رنا"), (LONE_STUDENT, "علي")):
        accounts.add_user(
            UserSummaryDTO(user_id, str(user_id), name, name, str(user_id), frozenset({"student"}))
        )
    accounts.add_user(
        UserSummaryDTO(DIAG_SUPERVISOR, "dr", "د. سامي", "Dr Sami", None, frozenset({"supervisor"}))
    )
    return accounts


@dataclass
class Fakes:
    store: InMemoryPatientsStore = field(default_factory=InMemoryPatientsStore)
    setup: InMemorySetupFacade = field(default_factory=_setup)
    academics: InMemoryAcademicsFacade = field(default_factory=_academics)
    accounts: InMemoryAccountsFacade = field(default_factory=_accounts)
    diagnosis: InMemoryDiagnosisFacade = field(default_factory=InMemoryDiagnosisFacade)
    workcards: InMemoryWorkcardsFacade = field(default_factory=InMemoryWorkcardsFacade)
    clock: FixedClock = field(default_factory=FixedClock)
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)
    notifier: FakeNotifier = field(default_factory=FakeNotifier)

    def scopes(self) -> ResolveScope:
        return ResolveScope(self.academics)

    def register(self) -> RegisterPatient:
        s = self.store
        return RegisterPatient(s.patients, s.numbers, self.clock, self.audit, self.uow)

    def edit(self) -> EditPatientDetails:
        return EditPatientDetails(self.store.patients, self.clock, self.audit, self.uow)

    def send(self) -> SendToDiagnosisQueue:
        s = self.store
        return SendToDiagnosisQueue(
            s.patients, s.queue, self.setup, self.clock, self.audit, self.uow
        )

    def assign(self) -> AssignFromQueue:
        s = self.store
        return AssignFromQueue(
            s.queue,
            s.assignments,
            self.scopes(),
            self.academics,
            self.accounts,
            self.clock,
            self.audit,
            self.uow,
            self.notifier,
        )

    def cancel(self) -> CancelQueueEntry:
        return CancelQueueEntry(self.store.queue, self.scopes(), self.clock, self.audit, self.uow)

    def transfer(self) -> TransferPatient:
        s = self.store
        return TransferPatient(
            s.patients,
            s.assignments,
            s.transfers,
            self.scopes(),
            self.accounts,
            self.workcards,
            self.diagnosis,
            self.clock,
            self.audit,
            self.uow,
            self.notifier,
        )

    def queries(self) -> PatientQueries:
        s = self.store
        return PatientQueries(
            s.patients, s.assignments, self.scopes(), self.diagnosis, accounts=self.accounts
        )

    def student_choices(self) -> StudentChoices:
        return StudentChoices(self.store.assignments, self.scopes(), self.academics, self.accounts)

    def queue_queries(self) -> QueueQueries:
        return QueueQueries(self.store.queue, self.scopes(), self.clock)

    def facade(self) -> PatientsFacadeService:
        s = self.store
        return PatientsFacadeService(
            patients=s.patients,
            assignments=s.assignments,
            queue=s.queue,
            queries=self.queries(),
            clock=self.clock,
            audit=self.audit,
            uow=self.uow,
        )

    # Shortcuts ---------------------------------------------------------------------------

    def patient(self, **values) -> int:
        """Register a patient as reception; returns the id."""
        return self.register().execute(RECEPTION, RegisterPatientCommand(details(**values))).id

    def queued(self, clinic_id: int = DIAGNOSIS_CLINIC, **values) -> tuple[int, int]:
        """A registered patient waiting in a queue: (patient id, entry id)."""
        patient_id = self.patient(**values)
        entry = self.send().execute(ADMIN, SendToQueueCommand(patient_id, clinic_id))
        return patient_id, entry.id


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()


# --- Database, API and dashboard tests -----------------------------------------------------


@pytest.fixture
def make_user(db):
    def make(username: str, *roles: str, **values) -> User:
        values.setdefault("full_name_ar", f"مستخدم {username}")
        user = User.objects.create_user(username, PASSWORD, **values)
        for code in roles:
            UserRole.objects.create(user=user, role=Role.objects.get(code=code))
        return user

    return make


@pytest.fixture
def api_as():
    """An API client for an existing user, logged in with real tokens."""

    def make(user: User, language: str = "en"):
        response = login(user.username, PASSWORD)
        assert response.status_code == 200, response.json()
        return bearer(response.json()["access"], language=language)

    return make


@pytest.fixture
def dashboard_as():
    """A dashboard session for an existing user (English unless told)."""

    def make(user: User, language: str = "en") -> Client:
        client = Client()
        client.cookies[settings.LANGUAGE_COOKIE_NAME] = language
        client.force_login(user)
        client.user = user
        return client

    return make


@dataclass
class World:
    """Real rows: a current term, two diagnosis clinics and the Endodontics clinic, the
    Diagnosis course in diagnosis clinic 1 with an enrolled student, a supervisor of that
    clinic, a supervisor of the other diagnosis clinic, reception and management."""

    term: object
    clinic: object
    other_clinic: object
    endo_clinic: object
    student: User
    other_student: User
    supervisor: User
    other_supervisor: User
    reception: User
    management: User
    admin: User


@pytest.fixture
def world(make_user) -> World:
    from apps.academics.models import Course, CourseClinic, Enrollment, SupervisorScope
    from apps.setup.models import Clinic, Department, Term

    term = Term.objects.create(
        name="2026-2027 Fall",
        start_date=date(2026, 9, 14),
        end_date=date(2027, 1, 29),
        is_current=True,
    )
    department = Department.objects.create(name_ar="التشخيص", name_en="Oral Diagnosis")
    clinic = Clinic.objects.create(number="1", name_ar="تشخيص", name_en="Diag", type="diagnosis")
    other = Clinic.objects.create(number="3", name_ar="تشخيص 2", name_en="Diag 2", type="diagnosis")
    endo = Clinic.objects.create(number="2", name_ar="لبية", name_en="Endo", type="treatment")
    course = Course.objects.create(
        code="DIAG",
        name_ar="تشخيص",
        name_en="Diagnosis",
        type="clinical",
        department=department,
        term=term,
    )
    CourseClinic.objects.create(course=course, clinic=clinic)
    student = make_user("2021001", "student", full_name_en="First student")
    other_student = make_user("2021002", "student", full_name_en="Second student")
    Enrollment.objects.create(student=student, course=course, term=term)
    Enrollment.objects.create(student=other_student, course=course, term=term)
    supervisor = make_user("dr.sami", "supervisor")
    other_supervisor = make_user("dr.rana", "supervisor")
    SupervisorScope.objects.create(supervisor=supervisor, clinic=clinic)
    SupervisorScope.objects.create(supervisor=other_supervisor, clinic=other)
    return World(
        term=term,
        clinic=clinic,
        other_clinic=other,
        endo_clinic=endo,
        student=student,
        other_student=other_student,
        supervisor=supervisor,
        other_supervisor=other_supervisor,
        reception=make_user("reception", "reception"),
        management=make_user("management", "management"),
        admin=make_user("admin", "super_admin"),
    )


def actor_of(user: User, role: str):
    from apps.core.application.dtos import Actor

    return Actor(user.pk, role)
