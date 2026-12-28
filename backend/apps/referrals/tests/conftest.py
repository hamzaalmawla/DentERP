from dataclasses import dataclass, field
from datetime import UTC, date, datetime
from decimal import Decimal

import pytest

from apps.academics.application.dtos import (
    CaseRequirementDTO,
    CourseDTO,
    CourseType,
    EnrollmentDTO,
    GradingSchemeDTO,
    GradingType,
    StepTemplateDTO,
    SupervisorScopeDTO,
)
from apps.academics.testing import InMemoryAcademicsFacade
from apps.accounts.application.dtos import UserSummaryDTO
from apps.accounts.testing import InMemoryAccountsFacade
from apps.core.testing import FakeNotifier, FakeUnitOfWork, FixedClock, InMemoryAuditLogger
from apps.diagnosis.application.dtos import (
    DiagnosisStatus,
    DiagnosisSummaryDTO,
    PlanItemDTO,
    PlanItemStatus,
)
from apps.diagnosis.testing import InMemoryDiagnosisFacade
from apps.media.testing import InMemoryMediaFacade
from apps.patients.application.dtos import PatientSummaryDTO, Sex
from apps.patients.testing import InMemoryPatientsFacade
from apps.referrals.application.facade import ReferralsFacadeService
from apps.referrals.application.queries import ReferralChoices, ReferralsQueries
from apps.referrals.application.services import (
    AcceptReferral,
    AcceptReferralCommand,
    AssignReferral,
    AssignReferralCommand,
    CompleteReferral,
    CreateReferral,
    CreateReferralCommand,
    RejectReferral,
    RejectReferralCommand,
    StartTreatment,
)
from apps.referrals.testing import InMemoryReferralStore
from apps.setup.application.dtos import (
    CaseKind,
    CaseTypeDTO,
    ClinicDTO,
    ClinicType,
    DepartmentDTO,
    TermDTO,
    TreatmentTypeDTO,
)
from apps.setup.testing import InMemorySetupFacade
from apps.workcards.testing import CaseRequest, InMemoryWorkcardsFacade

from .helpers import (
    ACCESS,
    ANTERIOR,
    DIAG_CLINIC,
    DIAG_SUPERVISOR,
    DIAG_SUPERVISOR_ID,
    DIAGNOSIS,
    ENDO_CLINIC,
    ENDO_COURSE,
    ENDO_DEPT,
    ENDO_SUPERVISOR,
    ENDO_SUPERVISOR_ID,
    ENROLLMENT,
    NUMERIC,
    OBTURATION,
    OTHER_CLINIC,
    OTHER_COURSE,
    OTHER_ENROLLMENT,
    OTHER_STUDENT,
    OTHER_SUPERVISOR_ID,
    OUTSIDER,
    OUTSIDER_ENROLLMENT,
    PATIENT,
    PERIO_DEPT,
    PERIO_ITEM,
    PLAN_ITEM,
    ROOT_CANAL,
    SCALING,
    SECOND_ITEM,
    STUDENT,
    SUBMITTED_DIAGNOSIS,
    SUBMITTED_ITEM,
    TERM,
)

NOW = datetime(2026, 12, 1, 9, 0, tzinfo=UTC)


def _setup() -> InMemorySetupFacade:
    setup = InMemorySetupFacade()
    setup.add_term(TermDTO(TERM, "2026-2027 Fall", date(2026, 9, 14), date(2027, 1, 29), True))
    setup.add_department(DepartmentDTO(ENDO_DEPT, "اللبية", "Endodontics"))
    setup.add_department(DepartmentDTO(PERIO_DEPT, "النسج", "Periodontics"))
    setup.add_clinic(
        ClinicDTO(DIAG_CLINIC, "1", "التشخيص", "Diagnosis", ClinicType.DIAGNOSIS, None)
    )
    setup.add_clinic(ClinicDTO(ENDO_CLINIC, "2", "اللبية", "Endo", ClinicType.TREATMENT, ENDO_DEPT))
    setup.add_clinic(
        ClinicDTO(OTHER_CLINIC, "9", "النسج", "Perio", ClinicType.TREATMENT, PERIO_DEPT)
    )
    setup.add_case_type(CaseTypeDTO(ANTERIOR, "أمامية", "Anterior", CaseKind.CLINICAL))
    setup.add_treatment_type(
        TreatmentTypeDTO(ROOT_CANAL, "معالجة لبية", "Root canal", ENDO_DEPT, ANTERIOR)
    )
    setup.add_treatment_type(TreatmentTypeDTO(SCALING, "تقليح", "Scaling", PERIO_DEPT, ANTERIOR))
    return setup


def _academics() -> InMemoryAcademicsFacade:
    academics = InMemoryAcademicsFacade(current_term_id=TERM)
    for course_id, code, clinic_id, department_id in (
        (ENDO_COURSE, "ENDO", ENDO_CLINIC, ENDO_DEPT),
        (OTHER_COURSE, "PERIO", OTHER_CLINIC, PERIO_DEPT),
    ):
        academics.add_course(
            CourseDTO(
                course_id,
                code,
                code,
                code,
                CourseType.CLINICAL,
                department_id,
                TERM,
                1,
                False,
                clinic_ids=(clinic_id,),
            )
        )
    academics.add_requirement(CaseRequirementDTO(ENDO_COURSE, ANTERIOR, 3))
    academics.add_scheme(
        GradingSchemeDTO(NUMERIC, GradingType.NUMERIC, Decimal("0"), Decimal("10"))
    )
    for template_id, order in ((ACCESS, 1), (OBTURATION, 2)):
        academics.add_template(
            StepTemplateDTO(
                template_id,
                ENDO_COURSE,
                ANTERIOR,
                order,
                f"خطوة {order}",
                "",
                NUMERIC,
                False,
                False,
            )
        )
    academics.add_enrollment(EnrollmentDTO(ENROLLMENT, STUDENT, ENDO_COURSE, TERM))
    academics.add_enrollment(EnrollmentDTO(OTHER_ENROLLMENT, OTHER_STUDENT, ENDO_COURSE, TERM))
    academics.add_enrollment(EnrollmentDTO(OUTSIDER_ENROLLMENT, OUTSIDER, OTHER_COURSE, TERM))
    academics.progress[ENROLLMENT] = 2
    academics.set_scope(SupervisorScopeDTO(DIAG_SUPERVISOR_ID, clinic_ids=frozenset({DIAG_CLINIC})))
    academics.set_scope(SupervisorScopeDTO(ENDO_SUPERVISOR_ID, clinic_ids=frozenset({ENDO_CLINIC})))
    academics.set_scope(
        SupervisorScopeDTO(OTHER_SUPERVISOR_ID, clinic_ids=frozenset({OTHER_CLINIC}))
    )
    return academics


def _accounts() -> InMemoryAccountsFacade:
    accounts = InMemoryAccountsFacade()
    for user_id, name in ((STUDENT, "أحمد"), (OTHER_STUDENT, "بشر"), (OUTSIDER, "جود")):
        accounts.add_user(
            UserSummaryDTO(user_id, str(user_id), name, "", str(user_id), frozenset({"student"}))
        )
    for user_id in (ENDO_SUPERVISOR_ID, OTHER_SUPERVISOR_ID, DIAG_SUPERVISOR_ID):
        accounts.add_user(
            UserSummaryDTO(user_id, f"dr{user_id}", "د.", "Dr", None, frozenset({"supervisor"}))
        )
    return accounts


def _diagnosis() -> InMemoryDiagnosisFacade:
    diagnosis = InMemoryDiagnosisFacade()
    diagnosis.add_diagnosis(
        DiagnosisSummaryDTO(DIAGNOSIS, PATIENT, STUDENT, DIAG_CLINIC, DiagnosisStatus.APPROVED, 1)
    )
    diagnosis.add_diagnosis(
        DiagnosisSummaryDTO(
            SUBMITTED_DIAGNOSIS, PATIENT, STUDENT, DIAG_CLINIC, DiagnosisStatus.SUBMITTED, 1
        )
    )
    planned = PlanItemStatus.PLANNED
    for item_id, diagnosis_id, treatment, department, tooth in (
        (PLAN_ITEM, DIAGNOSIS, ROOT_CANAL, ENDO_DEPT, 11),
        (SECOND_ITEM, DIAGNOSIS, ROOT_CANAL, ENDO_DEPT, 21),
        (PERIO_ITEM, DIAGNOSIS, SCALING, PERIO_DEPT, 31),
        (SUBMITTED_ITEM, SUBMITTED_DIAGNOSIS, ROOT_CANAL, ENDO_DEPT, 12),
    ):
        diagnosis.add_plan_item(
            PlanItemDTO(item_id, diagnosis_id, PATIENT, treatment, department, planned, (tooth,))
        )
    return diagnosis


def _patients() -> InMemoryPatientsFacade:
    patients = InMemoryPatientsFacade(now=NOW)
    patients.add_patient(PatientSummaryDTO(PATIENT, "2026-000003", "مريض", Sex.MALE))
    return patients


def _workcards(academics: InMemoryAcademicsFacade) -> InMemoryWorkcardsFacade:
    def lookup(enrollment_id):
        try:
            enrollment = academics.get_enrollment(enrollment_id)
        except Exception:
            return None
        return enrollment.student_id, enrollment.course_id

    workcards = InMemoryWorkcardsFacade(enrollment_lookup=lookup)
    for enrollment_id in (ENROLLMENT, OTHER_ENROLLMENT, OUTSIDER_ENROLLMENT):
        workcards.create_work_card(enrollment_id)
    return workcards


@dataclass
class Fakes:
    store: InMemoryReferralStore = field(default_factory=InMemoryReferralStore)
    setup: InMemorySetupFacade = field(default_factory=_setup)
    academics: InMemoryAcademicsFacade = field(default_factory=_academics)
    accounts: InMemoryAccountsFacade = field(default_factory=_accounts)
    diagnosis: InMemoryDiagnosisFacade = field(default_factory=_diagnosis)
    patients: InMemoryPatientsFacade = field(default_factory=_patients)
    media: InMemoryMediaFacade = field(default_factory=InMemoryMediaFacade)
    notifier: FakeNotifier = field(default_factory=FakeNotifier)
    clock: FixedClock = field(default_factory=lambda: FixedClock(NOW))
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)
    workcards: InMemoryWorkcardsFacade = None

    def __post_init__(self) -> None:
        if self.workcards is None:
            self.workcards = _workcards(self.academics)

    # Services ----------------------------------------------------------------------------

    def create_service(self) -> CreateReferral:
        return CreateReferral(
            self.store,
            self.diagnosis,
            self.setup,
            self.academics,
            self.accounts,
            self.notifier,
            self.clock,
            self.audit,
            self.uow,
        )

    def accept_service(self) -> AcceptReferral:
        return AcceptReferral(
            self.store, self.academics, self.notifier, self.clock, self.audit, self.uow
        )

    def reject_service(self) -> RejectReferral:
        return RejectReferral(
            self.store,
            self.academics,
            self.diagnosis,
            self.notifier,
            self.clock,
            self.audit,
            self.uow,
        )

    def assign_service(self, workcards=None) -> AssignReferral:
        return AssignReferral(
            self.store,
            self.academics,
            workcards or self.workcards,
            self.patients,
            self.notifier,
            self.clock,
            self.audit,
            self.uow,
        )

    def facade(self) -> ReferralsFacadeService:
        """Its own unit of work: workcards' services call it inside theirs."""
        return ReferralsFacadeService(
            referrals=self.store,
            start=StartTreatment(self.store, self.audit, FakeUnitOfWork()),
            complete=CompleteReferral(self.store, self.clock, self.audit, FakeUnitOfWork()),
        )

    def queries(self) -> ReferralsQueries:
        return ReferralsQueries(self.store, self.academics, self.accounts, patients=self.patients)

    # Shortcuts ---------------------------------------------------------------------------

    def choices(self) -> ReferralChoices:
        return ReferralChoices(self.diagnosis, self.setup, self.academics)

    def create(self, items=(PLAN_ITEM,), to_clinic=ENDO_CLINIC, diagnosis=DIAGNOSIS, actor=None):
        return self.create_service().execute(
            actor or DIAG_SUPERVISOR,
            CreateReferralCommand(diagnosis, tuple(items), to_clinic, "معالجة لبية", "عاجل"),
        )

    def accept(self, referral_id, actor=ENDO_SUPERVISOR):
        return self.accept_service().execute(actor, AcceptReferralCommand(referral_id))

    def reject(self, referral_id, reason="لا يوجد مكان", actor=ENDO_SUPERVISOR):
        return self.reject_service().execute(actor, RejectReferralCommand(referral_id, reason))

    def assign(self, referral_id, student_id=STUDENT, actor=ENDO_SUPERVISOR):
        self.workcards.referrals.setdefault(
            referral_id, CaseRequest(PATIENT, ANTERIOR, ENDO_CLINIC, 11)
        )
        return self.assign_service().execute(actor, AssignReferralCommand(referral_id, student_id))

    def accepted(self):
        referral = self.create()
        return self.accept(referral.id)


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()


# --- Database, API and dashboard tests -----------------------------------------------------


@pytest.fixture
def make_user(db):
    from apps.accounts.models import Role, User, UserRole

    from .helpers import PASSWORD

    def make(username: str, *roles: str, **values):
        values.setdefault("full_name_ar", f"مستخدم {username}")
        user = User.objects.create_user(username, PASSWORD, **values)
        for code in roles:
            UserRole.objects.create(user=user, role=Role.objects.get(code=code))
        return user

    return make


@pytest.fixture
def api_as():
    from apps.accounts.testing.api import bearer, login

    from .helpers import PASSWORD

    def make(user, language: str = "en"):
        response = login(user.username, PASSWORD)
        assert response.status_code == 200, response.json()
        return bearer(response.json()["access"], language=language)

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
    """Real rows: the current term; a diagnosis clinic, the endodontics clinic and a
    periodontics clinic; the endodontics course with two steps (no photo needed); two students
    enrolled in it and one in periodontics; a supervisor of each clinic; management; a patient
    with an approved diagnosis whose plan has two endodontic items and one periodontic item."""

    term: object
    diag_clinic: object
    endo_clinic: object
    perio_clinic: object
    course: object
    case_type: object
    student: object
    other_student: object
    outsider: object
    diag_supervisor: object
    endo_supervisor: object
    perio_supervisor: object
    management: object
    patient: object
    diagnosis: object
    items: list  # two endodontic plan items, then the periodontic one


@pytest.fixture
def world(make_user) -> World:
    from apps.academics.models import (
        CaseRequirement,
        Course,
        CourseClinic,
        Enrollment,
        GradingScheme,
        StepTemplate,
        SupervisorScope,
    )
    from apps.diagnosis.models import Diagnosis, PlanItem
    from apps.patients.models import Patient
    from apps.setup.models import CaseType, Clinic, Department, Term, TreatmentType

    term = Term.objects.create(
        name="2026-2027 Fall",
        start_date=date(2026, 9, 14),
        end_date=date(2027, 1, 29),
        is_current=True,
    )
    endo = Department.objects.create(name_ar="اللبية", name_en="Endodontics")
    perio = Department.objects.create(name_ar="النسج", name_en="Periodontics")
    diag_clinic = Clinic.objects.create(
        number="1", name_ar="التشخيص", name_en="Diagnosis", type="diagnosis"
    )
    endo_clinic = Clinic.objects.create(
        number="2", name_ar="اللبية", name_en="Endo", type="treatment", department=endo
    )
    perio_clinic = Clinic.objects.create(
        number="3", name_ar="النسج", name_en="Perio", type="treatment", department=perio
    )
    case_type = CaseType.objects.create(name_ar="أمامية", name_en="Anterior", kind="clinical")
    root_canal = TreatmentType.objects.create(
        name_ar="معالجة لبية", name_en="Root canal", department=endo, case_type=case_type
    )
    scaling = TreatmentType.objects.create(
        name_ar="تقليح", name_en="Scaling", department=perio, case_type=case_type
    )
    numeric = GradingScheme.objects.create(
        name_ar="رقمي", type="numeric", min_value=Decimal("0"), max_value=Decimal("10")
    )
    courses = {}
    for code, department, clinic in (("ENDO", endo, endo_clinic), ("PERIO", perio, perio_clinic)):
        course = Course.objects.create(
            code=code, name_ar=code, name_en=code, type="clinical", department=department, term=term
        )
        CourseClinic.objects.create(course=course, clinic=clinic)
        courses[code] = course
    course = courses["ENDO"]
    CaseRequirement.objects.create(course=course, case_type=case_type, required_count=3)
    for order, name in ((1, "فتح"), (2, "حشو")):
        StepTemplate.objects.create(
            course=course, case_type=case_type, order=order, name_ar=name, grading_scheme=numeric
        )
    student = make_user("2021001", "student", full_name_en="First student")
    other_student = make_user("2021002", "student")
    outsider = make_user("2021003", "student")
    Enrollment.objects.create(student=student, course=course, term=term)
    Enrollment.objects.create(student=other_student, course=course, term=term)
    Enrollment.objects.create(student=outsider, course=courses["PERIO"], term=term)
    diag_supervisor = make_user("dr.dana", "supervisor", full_name_en="Dr Dana")
    endo_supervisor = make_user("dr.sami", "supervisor", full_name_en="Dr Sami")
    perio_supervisor = make_user("dr.rana", "supervisor")
    for supervisor, clinic in (
        (diag_supervisor, diag_clinic),
        (endo_supervisor, endo_clinic),
        (perio_supervisor, perio_clinic),
    ):
        SupervisorScope.objects.create(supervisor=supervisor, clinic=clinic)
    patient = Patient.objects.create(file_no="2026-000001", full_name="مريض أول", sex="male")
    diagnosis = Diagnosis.objects.create(
        patient=patient,
        student=student,
        supervisor=diag_supervisor,
        clinic=diag_clinic,
        status="approved",
    )
    items = [
        PlanItem.objects.create(
            diagnosis=diagnosis, treatment_type=t, department=t.department, teeth=[tooth]
        )
        for t, tooth in ((root_canal, 11), (root_canal, 21), (scaling, 31))
    ]
    return World(
        term=term,
        diag_clinic=diag_clinic,
        endo_clinic=endo_clinic,
        perio_clinic=perio_clinic,
        course=course,
        case_type=case_type,
        student=student,
        other_student=other_student,
        outsider=outsider,
        diag_supervisor=diag_supervisor,
        endo_supervisor=endo_supervisor,
        perio_supervisor=perio_supervisor,
        management=make_user("management", "management"),
        patient=patient,
        diagnosis=diagnosis,
        items=items,
    )
