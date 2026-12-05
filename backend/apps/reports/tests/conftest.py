"""Fixtures of the reports tests: in-memory fakes of every facade reports reads, for the query
tests, and real rows for the dashboard tests (``world``)."""

from dataclasses import dataclass, field
from datetime import UTC, date, datetime, time, timedelta

import pytest

from apps.academics.application.dtos import CourseDTO, CourseType, SupervisorScopeDTO
from apps.academics.testing import InMemoryAcademicsFacade
from apps.accounts.application.dtos import UserSummaryDTO
from apps.accounts.testing import InMemoryAccountsFacade
from apps.core.application.dtos import Actor
from apps.core.testing import FixedClock
from apps.diagnosis.testing import InMemoryDiagnosisFacade
from apps.maintenance.testing import InMemoryMaintenanceFacade
from apps.patients.testing import InMemoryPatientsFacade
from apps.referrals.testing import InMemoryReferralsFacade
from apps.reports.application.queries import (
    ChairStatusReport,
    DailyClinicReport,
    HomeFigures,
    ReferralStatistics,
    ReportScope,
)
from apps.scheduling.testing import InMemorySchedulingFacade
from apps.setup.application.dtos import (
    ChairDTO,
    ChairStatus,
    ClinicDTO,
    ClinicType,
    FaultCategoryDTO,
    SessionDTO,
    TermDTO,
)
from apps.setup.testing import InMemorySetupFacade
from apps.workcards.testing import InMemoryWorkcardsFacade

NOW = datetime(2026, 12, 1, 7, 0, tzinfo=UTC)  # 09:00 in Damascus
TODAY = date(2026, 12, 1)
PASSWORD = "Strong-Pass-2026"
# Clinical texts reception must never see on any screen (DB-20).
SECRET_DIAGNOSIS = "SECRET-DIAGNOSIS-TEXT"
SECRET_COMMENT = "SECRET-STEP-COMMENT"

DIAG, ENDO, OTHER = 1, 2, 9  # clinics
CHAIR_A, CHAIR_B, OTHER_CHAIR = 10, 11, 90
MORNING_SESSION, NOON_SESSION = 20, 21
COURSE = 30
BROKEN, SCRATCH = 5, 6  # fault categories
STUDENT_ID, OTHER_STUDENT_ID, LATE_STUDENT_ID = 40, 41, 42
SUPERVISOR_ID, OUTSIDE_SUPERVISOR_ID, TECH_ID = 60, 61, 50

SUPERVISOR = Actor(SUPERVISOR_ID, "supervisor")
OUTSIDE_SUPERVISOR = Actor(OUTSIDE_SUPERVISOR_ID, "supervisor")
ADMIN = Actor(1, "super_admin")
DEAN = Actor(3, "dean")
MANAGEMENT = Actor(2, "management")
RECEPTION = Actor(4, "reception")
STUDENT = Actor(STUDENT_ID, "student")


def _setup() -> InMemorySetupFacade:
    s = InMemorySetupFacade()
    s.add_term(TermDTO(1, "2026/2027 - 1", date(2026, 10, 1), date(2027, 1, 31), True))
    s.add_clinic(ClinicDTO(DIAG, "1", "التشخيص", "Diagnosis", ClinicType.DIAGNOSIS, None))
    s.add_clinic(ClinicDTO(ENDO, "2", "اللبية", "Endo", ClinicType.TREATMENT, None))
    s.add_clinic(ClinicDTO(OTHER, "9", "أخرى", "Other", ClinicType.TREATMENT, None))
    s.add_chair(ChairDTO(CHAIR_A, ENDO, 1, ChairStatus.IN_SERVICE, label="A1"))
    s.add_chair(
        ChairDTO(CHAIR_B, ENDO, 2, ChairStatus.OUT_OF_SERVICE, status_reason="المضخة معطلة")
    )
    s.add_chair(ChairDTO(OTHER_CHAIR, OTHER, 1, ChairStatus.OUT_OF_SERVICE))
    s.add_session(SessionDTO(NOON_SESSION, "ظهرًا", "Noon", time(12), time(14), 2, ENDO))
    s.add_session(SessionDTO(MORNING_SESSION, "صباحًا", "Morning", time(8), time(10), 1, ENDO))
    s.add_fault_category(FaultCategoryDTO(BROKEN, "عطل", "Broken", True))
    s.add_fault_category(FaultCategoryDTO(SCRATCH, "خدش", "Scratch", False))
    return s


def _accounts() -> InMemoryAccountsFacade:
    a = InMemoryAccountsFacade()
    a.add_user(UserSummaryDTO(STUDENT_ID, "s40", "سامر", "Samer", "2021001", frozenset()))
    a.add_user(UserSummaryDTO(OTHER_STUDENT_ID, "s41", "رنا", "Rana", "2021002", frozenset()))
    a.add_user(UserSummaryDTO(LATE_STUDENT_ID, "s42", "ليلى", "Layla", "2021003", frozenset()))
    a.add_user(UserSummaryDTO(TECH_ID, "t50", "فني", "Tech", None, frozenset({"technician"})))
    return a


def _academics() -> InMemoryAcademicsFacade:
    a = InMemoryAcademicsFacade(current_term_id=1)
    a.add_course(
        CourseDTO(COURSE, "ENDO4", "مداواة 4", "Endo 4", CourseType.CLINICAL, 1, 1, 2, False)
    )
    a.set_scope(SupervisorScopeDTO(SUPERVISOR_ID, clinic_ids=frozenset({ENDO})))
    a.set_scope(SupervisorScopeDTO(OUTSIDE_SUPERVISOR_ID, clinic_ids=frozenset({OTHER})))
    return a


@dataclass
class Fakes:
    setup: InMemorySetupFacade = field(default_factory=_setup)
    academics: InMemoryAcademicsFacade = field(default_factory=_academics)
    accounts: InMemoryAccountsFacade = field(default_factory=_accounts)
    patients: InMemoryPatientsFacade = field(default_factory=lambda: InMemoryPatientsFacade(NOW))
    referrals: InMemoryReferralsFacade = field(default_factory=lambda: InMemoryReferralsFacade(NOW))
    diagnosis: InMemoryDiagnosisFacade = field(default_factory=InMemoryDiagnosisFacade)
    workcards: InMemoryWorkcardsFacade = field(default_factory=InMemoryWorkcardsFacade)
    scheduling: InMemorySchedulingFacade = field(default_factory=InMemorySchedulingFacade)
    maintenance: InMemoryMaintenanceFacade = field(default_factory=InMemoryMaintenanceFacade)
    clock: FixedClock = field(default_factory=lambda: FixedClock(NOW))

    def scope(self) -> ReportScope:
        return ReportScope(self.setup, self.academics)

    def home(self) -> HomeFigures:
        return HomeFigures(
            self.scope(),
            self.setup,
            self.patients,
            self.referrals,
            self.diagnosis,
            self.workcards,
            self.clock,
        )

    def daily(self) -> DailyClinicReport:
        return DailyClinicReport(
            self.scope(),
            self.setup,
            self.scheduling,
            self.workcards,
            self.accounts,
            self.academics,
        )

    def chairs(self) -> ChairStatusReport:
        return ChairStatusReport(self.scope(), self.setup, self.maintenance, self.accounts)

    def referral_statistics(self) -> ReferralStatistics:
        return ReferralStatistics(self.scope(), self.setup, self.referrals, self.clock)


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()


# --- Dashboard tests: real rows ----------------------------------------------------------------


@pytest.fixture
def make_user(db):
    from apps.accounts.models import Role, User, UserRole

    def make(username: str, *roles: str, **values):
        values.setdefault("full_name_ar", f"مستخدم {username}")
        user = User.objects.create_user(username, PASSWORD, **values)
        for code in roles:
            UserRole.objects.create(user=user, role=Role.objects.get(code=code))
        return user

    return make


@pytest.fixture
def dashboard_as():
    from django.conf import settings
    from django.test import Client

    def make(user, language: str = "en"):
        client = Client()
        client.cookies[settings.LANGUAGE_COOKIE_NAME] = language
        client.force_login(user)
        return client

    return make


@dataclass
class World:
    """Real rows on TODAY: a diagnosis clinic and an endodontics clinic (chairs A1 and 2, chair
    2 out of service) and another clinic; a morning session; a course run in the endodontics
    clinic with two students planned on A1 (one present, one absent) and one approved step;
    a morning round that found chair 2 dirty and a fault ticket on chair 2; two patients
    registered today and one waiting in the diagnosis queue; one open referral to the
    endodontics clinic. Users: dean, super admin, management, reception, a supervisor of the
    endodontics clinic, a supervisor of the other clinic, a technician."""

    diag: object
    clinic: object
    other_clinic: object
    chair_a: object
    chair_b: object
    session: object
    course: object
    student: object
    other_student: object
    step: object
    ticket: object
    dean: object
    admin: object
    management: object
    reception: object
    supervisor: object
    outside_supervisor: object
    tech: object
    patient: object


@pytest.fixture
def world(make_user, settings) -> World:
    from decimal import Decimal

    from django.utils import timezone

    from apps.academics import container as academics
    from apps.academics.models import (
        Course,
        CourseClinic,
        Enrollment,
        GradingScheme,
        StepTemplate,
        SupervisorScope,
    )
    from apps.maintenance.models import ChairCheck, Round, Ticket
    from apps.patients.models import DiagnosisQueueEntry, Patient
    from apps.referrals.models import Referral
    from apps.scheduling.models import Attendance, ChairAssignment
    from apps.setup.models import (
        CaseType,
        Chair,
        ChecklistItem,
        Clinic,
        Department,
        FaultCategory,
        Session,
        Term,
    )
    from apps.workcards import container as workcards
    from apps.workcards.infrastructure.repositories import OrmCaseRepository, OrmStepRepository
    from apps.workcards.models import StepRecord

    now = timezone.now()
    today = timezone.localdate()
    term = Term.objects.create(
        name="Term",
        start_date=today - timedelta(days=30),
        end_date=today + timedelta(days=60),
        is_current=True,
    )
    department = Department.objects.create(name_ar="اللبية", name_en="Endodontics")
    diag = Clinic.objects.create(
        number="1", name_ar="التشخيص", name_en="Diagnosis", type="diagnosis"
    )
    clinic = Clinic.objects.create(number="2", name_ar="اللبية", name_en="Endo", type="treatment")
    other = Clinic.objects.create(number="9", name_ar="أخرى", name_en="Other", type="treatment")
    chair_a = Chair.objects.create(clinic=clinic, number=1, label="A1")
    chair_b = Chair.objects.create(clinic=clinic, number=2, status="out_of_service")
    Chair.objects.create(clinic=other, number=1)
    session = Session.objects.create(
        clinic=clinic, name_ar="صباحية", name_en="Morning", start_time=time(8), end_time=time(10)
    )
    course = Course.objects.create(
        code="ENDO4",
        name_ar="مداواة 4",
        name_en="Endo 4",
        type="clinical",
        department=department,
        term=term,
    )
    CourseClinic.objects.create(course=course, clinic=clinic)
    case_type = CaseType.objects.create(name_ar="أمامية", name_en="Anterior", kind="clinical")
    scheme = GradingScheme.objects.create(
        name_ar="رقمي", type="numeric", min_value=Decimal("0"), max_value=Decimal("10")
    )
    StepTemplate.objects.create(
        course=course, order=1, name_ar="فتح", name_en="Access", grading_scheme=scheme
    )
    student = make_user("2021001", "student", full_name_en="Samer", university_id="2021001")
    other_student = make_user("2021002", "student", full_name_en="Rana", university_id="2021002")
    enrollment = Enrollment.objects.create(student=student, course=course, term=term)
    Enrollment.objects.create(student=other_student, course=course, term=term)
    supervisor = make_user("dr.sami", "supervisor", full_name_en="Dr Sami")
    outside = make_user("dr.rana", "supervisor")
    SupervisorScope.objects.create(supervisor=supervisor, clinic=clinic)
    SupervisorScope.objects.create(supervisor=outside, clinic=other)
    tech = make_user("tech", "technician", full_name_en="Tech")
    patient = Patient.objects.create(file_no="2026-000001", full_name="مريض أول", sex="male")
    Patient.objects.create(file_no="2026-000002", full_name="مريض ثان", sex="female")
    DiagnosisQueueEntry.objects.create(patient=patient, clinic=diag)

    for pupil, present in ((student, True), (other_student, False)):
        assignment = ChairAssignment.objects.create(
            clinic_id=clinic.pk,
            chair_id=chair_a.pk,
            date=today,
            session_id=session.pk,
            course_id=course.pk,
            student=pupil,
        )
        Attendance.objects.create(
            chair_assignment=assignment, present=present, marked_by=supervisor, marked_at=now
        )

    card = workcards.facade().create_work_card(enrollment.pk)
    case = OrmCaseRepository().create(
        {
            "work_card_id": card.id,
            "case_type_id": case_type.pk,
            "patient_id": patient.pk,
            "clinic_id": clinic.pk,
            "exercise_no": 1,
            "status": "open",
        }
    )
    templates = academics.facade().step_templates(course.pk, case_type.pk)
    (step,) = OrmStepRepository().create_from(case.id, templates)
    StepRecord.objects.filter(pk=step.id).update(
        status="approved",
        student=student,
        submitted_at=now,
        supervisor=supervisor,
        approved_at=now,
        grade_value=Decimal("8"),
        comment=SECRET_COMMENT,
    )

    item = ChecklistItem.objects.create(name_ar="نظافة", name_en="Clean")
    broken = FaultCategory.objects.create(name_ar="عطل", name_en="Broken", blocks_chair=True)
    round_ = Round.objects.create(
        clinic_id=clinic.pk, day=today, kind="morning", by=tech, submitted_at=now
    )
    ChairCheck.objects.create(round=round_, chair_id=chair_a.pk, item_id=item.pk, ok=True)
    check = ChairCheck.objects.create(
        round=round_, chair_id=chair_b.pk, item_id=item.pk, ok=False, note="متسخ"
    )
    ticket = Ticket.objects.create(
        clinic_id=clinic.pk,
        chair_id=chair_b.pk,
        category_id=broken.pk,
        blocks_chair=True,
        status="open",
        description="المضخة",
        opened_by=tech,
        opened_at=now,
        chair_check=check,
    )
    from apps.diagnosis.models import Diagnosis

    diagnosis = Diagnosis.objects.create(
        patient_id=patient.pk,
        student=student,
        supervisor=supervisor,
        clinic_id=diag.pk,
        status="approved",
        approved_at=now,
        diagnosis_text=SECRET_DIAGNOSIS,
    )
    Referral.objects.create(
        diagnosis_id=diagnosis.pk,
        patient_id=patient.pk,
        from_clinic_id=diag.pk,
        to_clinic_id=clinic.pk,
        referred_by=supervisor,
        status="sent",
        sent_at=now,
    )
    return World(
        diag=diag,
        clinic=clinic,
        other_clinic=other,
        chair_a=chair_a,
        chair_b=chair_b,
        session=session,
        course=course,
        student=student,
        other_student=other_student,
        step=step,
        ticket=ticket,
        dean=make_user("dean", "dean"),
        admin=make_user("admin", "super_admin"),
        management=make_user("management", "management"),
        reception=make_user("reception", "reception"),
        supervisor=supervisor,
        outside_supervisor=outside,
        tech=tech,
        patient=patient,
    )
