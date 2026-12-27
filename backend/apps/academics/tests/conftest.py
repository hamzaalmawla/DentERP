from dataclasses import dataclass, field
from datetime import date

import pytest
from django.conf import settings
from django.test import Client

from apps.academics.application.facade import AcademicsFacadeService
from apps.academics.application.queries import GetStudentImport, ListOpenStudentImports
from apps.academics.application.services import (
    CloseStudentImport,
    ContinueStudentImport,
    ForgetImportPasswords,
    ImportEnrollments,
    ImportStudents,
    RunStudentImportBatch,
    SaveRecord,
    SaveRecordCommand,
    SeedAcademics,
    SetRecordActive,
    StartStudentImport,
)
from apps.academics.domain.records import Table
from apps.academics.testing import (
    FakeStudentImportQueue,
    InMemoryAcademicsStore,
    InMemoryStudentImportRepository,
    StaticSeedSource,
)
from apps.accounts.application.dtos import UserSummaryDTO
from apps.accounts.models import Role, User, UserRole
from apps.accounts.testing import InMemoryAccountsFacade
from apps.core.testing import FakeUnitOfWork, FixedClock, InMemoryAuditLogger
from apps.setup.application.dtos import (
    CaseKind,
    CaseTypeDTO,
    ClinicDTO,
    ClinicType,
    DepartmentDTO,
    TermDTO,
)
from apps.setup.testing import InMemorySetupFacade
from apps.workcards.testing import InMemoryWorkcardsFacade

from .helpers import (
    ADMIN,
    ANTERIOR,
    DIAGNOSIS_CLINIC,
    ENDO_CLINIC,
    ENDO_DEPARTMENT,
    MOLAR,
    OLD_TERM,
    PASSWORD,
    STUDENT,
    STUDENT_2,
    SUPERVISOR,
    TERM,
)

# --- Service tests: every port is an in-memory fake -----------------------------------


def _setup() -> InMemorySetupFacade:
    setup = InMemorySetupFacade()
    setup.add_term(TermDTO(TERM, "2026-2027 Fall", date(2026, 9, 14), date(2027, 1, 29), True))
    setup.add_term(
        TermDTO(OLD_TERM, "2025-2026 Spring", date(2026, 2, 1), date(2026, 6, 30), False)
    )
    setup.add_department(DepartmentDTO(ENDO_DEPARTMENT, "مداواة الأسنان اللبية", "Endodontics"))
    setup.add_department(DepartmentDTO(ENDO_DEPARTMENT + 1, "التشخيص", "Oral Diagnosis"))
    setup.add_clinic(
        ClinicDTO(
            DIAGNOSIS_CLINIC, "1", "عيادة التشخيص", "Diagnosis clinic", ClinicType.DIAGNOSIS, 2
        )
    )
    setup.add_clinic(
        ClinicDTO(ENDO_CLINIC, "2", "عيادة اللبية", "Endodontics clinic", ClinicType.TREATMENT, 1)
    )
    setup.add_case_type(
        CaseTypeDTO(ANTERIOR, "معالجة لبية أمامية", "Anterior root canal", CaseKind.CLINICAL)
    )
    setup.add_case_type(
        CaseTypeDTO(MOLAR, "معالجة لبية رحى", "Molar root canal", CaseKind.CLINICAL)
    )
    return setup


def _accounts() -> InMemoryAccountsFacade:
    accounts = InMemoryAccountsFacade()
    accounts.add_user(
        UserSummaryDTO(
            STUDENT, "2021001", "طالب أول", "First student", "2021001", frozenset({"student"})
        )
    )
    accounts.add_user(
        UserSummaryDTO(
            STUDENT_2, "2021002", "طالب ثان", "Second student", "2021002", frozenset({"student"})
        )
    )
    accounts.add_user(
        UserSummaryDTO(SUPERVISOR, "dr.sami", "د. سامي", "Dr Sami", None, frozenset({"supervisor"}))
    )
    return accounts


@dataclass
class Fakes:
    store: InMemoryAcademicsStore = field(default_factory=InMemoryAcademicsStore)
    setup: InMemorySetupFacade = field(default_factory=_setup)
    accounts: InMemoryAccountsFacade = field(default_factory=_accounts)
    workcards: InMemoryWorkcardsFacade = field(default_factory=InMemoryWorkcardsFacade)
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)
    clock: FixedClock = field(default_factory=FixedClock)
    queue: FakeStudentImportQueue = field(default_factory=FakeStudentImportQueue)

    def __post_init__(self) -> None:
        # Enrolling a student makes a card: the fake reads the enrollment from the store.
        def lookup(enrollment_id: int):
            enrollment = self.store.enrollments.get(enrollment_id)
            return (enrollment.student_id, enrollment.course_id) if enrollment else None

        self.workcards.enrollment_lookup = lookup
        self.imports = InMemoryStudentImportRepository(self.clock)

    def save_record(self) -> SaveRecord:
        return SaveRecord(
            self.store.records, self.setup, self.accounts, self.workcards, self.audit, self.uow
        )

    def set_record_active(self) -> SetRecordActive:
        return SetRecordActive(self.store.records, self.setup, self.audit, self.uow)

    def import_students(self) -> ImportStudents:
        return ImportStudents(self.accounts)

    def start_student_import(self) -> StartStudentImport:
        return StartStudentImport(self.imports, self.queue, self.audit, self.uow)

    def run_student_import_batch(self) -> RunStudentImportBatch:
        return RunStudentImportBatch(self.imports, self.import_students(), self.queue, self.uow)

    def continue_student_import(self) -> ContinueStudentImport:
        return ContinueStudentImport(self.imports, self.queue, self.clock, self.uow)

    def close_student_import(self) -> CloseStudentImport:
        return CloseStudentImport(self.imports, self.audit, self.uow)

    def forget_import_passwords(self) -> ForgetImportPasswords:
        return ForgetImportPasswords(self.imports, self.clock)

    def get_student_import(self) -> GetStudentImport:
        return GetStudentImport(self.imports, self.accounts, self.clock)

    def open_student_imports(self) -> ListOpenStudentImports:
        return ListOpenStudentImports(self.imports, self.clock)

    def import_enrollments(self) -> ImportEnrollments:
        s = self.store
        return ImportEnrollments(
            s.records, s.courses, self.setup, self.accounts, self.workcards, self.audit, self.uow
        )

    def seed(self, data) -> SeedAcademics:
        return SeedAcademics(
            self.store.records,
            self.setup,
            self.accounts,
            self.workcards,
            StaticSeedSource(data),
            self.audit,
            self.uow,
        )

    def facade(self) -> AcademicsFacadeService:
        s = self.store
        return AcademicsFacadeService(
            courses=s.courses,
            schemes=s.schemes,
            enrollments=s.enrollments,
            scopes=s.scopes,
            setup=self.setup,
            workcards=self.workcards,
        )

    def save(self, table: Table, record_id: int | None = None, **values) -> int:
        """Save through the service as the administrator; returns the id."""
        return self.save_record().execute(ADMIN, SaveRecordCommand(table, values, record_id)).id


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()


# --- Database and dashboard tests -----------------------------------------------------------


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
def dashboard(make_user):
    """A dashboard session in English: ``dashboard("super_admin")`` → client."""

    def make(role: str = "super_admin") -> Client:
        user = make_user(f"dash_{role}", role)
        client = Client()
        client.cookies[settings.LANGUAGE_COOKIE_NAME] = "en"
        client.force_login(user)
        client.user = user
        return client

    return make
