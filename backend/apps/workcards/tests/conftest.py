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
from apps.diagnosis.application.dtos import PlanItemDTO, PlanItemStatus
from apps.diagnosis.testing import InMemoryDiagnosisFacade
from apps.media.application.dtos import MediaDTO, MediaKind
from apps.media.testing import InMemoryMediaFacade
from apps.patients.application.dtos import PatientSummaryDTO, Sex
from apps.patients.testing import InMemoryPatientsFacade
from apps.referrals.application.dtos import ReferralDTO, ReferralStatus
from apps.referrals.testing import InMemoryReferralsFacade
from apps.setup.application.dtos import (
    CaseKind,
    CaseTypeDTO,
    ClinicDTO,
    ClinicType,
    TermDTO,
    TreatmentTypeDTO,
)
from apps.setup.testing import InMemorySetupFacade
from apps.workcards.application.facade import WorkcardsFacadeService
from apps.workcards.application.queries import WorkcardsQueries
from apps.workcards.application.services import (
    AddStepXrays,
    AddStepXraysCommand,
    ApproveStep,
    ApproveStepCommand,
    CompleteCase,
    CompleteCaseCommand,
    CreateCaseFromReferral,
    CreateWorkCard,
    ReturnStep,
    ReturnStepCommand,
    SubmitStep,
    SubmitStepCommand,
    TransferOpenCases,
)
from apps.workcards.testing import InMemoryWorkcardsStore

from .helpers import (
    ACCESS,
    ANTERIOR,
    COURSE_SUPERVISOR_ID,
    DIAG_CLINIC,
    DIAG_SUPERVISOR_ID,
    ENDO_CLINIC,
    ENDO_COURSE,
    ENROLLMENT,
    MOLAR,
    NUMERIC,
    OBTURATION,
    OTHER_CLINIC,
    OTHER_ENROLLMENT,
    OTHER_PHOTO,
    OTHER_STUDENT,
    OTHER_SUPERVISOR_ID,
    PASS_FAIL,
    PATIENT,
    PHOTO,
    PLAN_ITEM,
    REFERRAL,
    ROOT_CANAL,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    SUPERVISOR_ID,
    TERM,
    XRAY,
)

NOW = datetime(2026, 12, 1, 9, 0, tzinfo=UTC)


def _setup() -> InMemorySetupFacade:
    setup = InMemorySetupFacade()
    setup.add_term(TermDTO(TERM, "2026-2027 Fall", date(2026, 9, 14), date(2027, 1, 29), True))
    setup.add_clinic(
        ClinicDTO(DIAG_CLINIC, "1", "التشخيص", "Diagnosis", ClinicType.DIAGNOSIS, None)
    )
    setup.add_clinic(ClinicDTO(ENDO_CLINIC, "2", "اللبية", "Endo", ClinicType.TREATMENT, None))
    setup.add_case_type(CaseTypeDTO(ANTERIOR, "أمامية", "Anterior", CaseKind.CLINICAL))
    setup.add_case_type(CaseTypeDTO(MOLAR, "رحى", "Molar", CaseKind.CLINICAL))
    setup.add_treatment_type(TreatmentTypeDTO(ROOT_CANAL, "معالجة لبية", "Root canal", 7, ANTERIOR))
    return setup


def _academics(any_order: bool = False) -> InMemoryAcademicsFacade:
    academics = InMemoryAcademicsFacade(current_term_id=TERM)
    academics.add_course(
        CourseDTO(
            ENDO_COURSE,
            "ENDO",
            "لبية",
            "Endo",
            CourseType.CLINICAL,
            7,
            TERM,
            1,
            any_order,
            clinic_ids=(ENDO_CLINIC,),
        )
    )
    academics.add_requirement(CaseRequirementDTO(ENDO_COURSE, ANTERIOR, 3))
    academics.add_scheme(
        GradingSchemeDTO(NUMERIC, GradingType.NUMERIC, Decimal("0"), Decimal("10"))
    )
    academics.add_scheme(GradingSchemeDTO(PASS_FAIL, GradingType.PASS_FAIL))
    academics.add_template(
        StepTemplateDTO(ACCESS, ENDO_COURSE, None, 1, "فتح الحجرة", "Access", NUMERIC, True, False)
    )
    academics.add_template(
        StepTemplateDTO(
            OBTURATION, ENDO_COURSE, ANTERIOR, 2, "حشو", "Obturation", PASS_FAIL, False, True
        )
    )
    academics.add_enrollment(EnrollmentDTO(ENROLLMENT, STUDENT, ENDO_COURSE, TERM))
    academics.add_enrollment(EnrollmentDTO(OTHER_ENROLLMENT, OTHER_STUDENT, ENDO_COURSE, TERM))
    academics.set_scope(SupervisorScopeDTO(SUPERVISOR_ID, clinic_ids=frozenset({ENDO_CLINIC})))
    academics.set_scope(
        SupervisorScopeDTO(OTHER_SUPERVISOR_ID, clinic_ids=frozenset({OTHER_CLINIC}))
    )
    academics.set_scope(
        SupervisorScopeDTO(COURSE_SUPERVISOR_ID, course_ids=frozenset({ENDO_COURSE}))
    )
    academics.set_scope(SupervisorScopeDTO(DIAG_SUPERVISOR_ID, clinic_ids=frozenset({DIAG_CLINIC})))
    return academics


def _accounts() -> InMemoryAccountsFacade:
    accounts = InMemoryAccountsFacade()
    for user_id in (STUDENT, OTHER_STUDENT):
        accounts.add_user(
            UserSummaryDTO(
                user_id, str(user_id), "طالب", "Student", str(user_id), frozenset({"student"})
            )
        )
    for user_id in (SUPERVISOR_ID, OTHER_SUPERVISOR_ID, COURSE_SUPERVISOR_ID, DIAG_SUPERVISOR_ID):
        accounts.add_user(
            UserSummaryDTO(user_id, f"dr{user_id}", "د.", "Dr", None, frozenset({"supervisor"}))
        )
    return accounts


def _patients() -> InMemoryPatientsFacade:
    patients = InMemoryPatientsFacade()
    patients.add_patient(PatientSummaryDTO(PATIENT, "2026-000003", "مريض", Sex.MALE))
    return patients


def _diagnosis() -> InMemoryDiagnosisFacade:
    diagnosis = InMemoryDiagnosisFacade()
    diagnosis.add_plan_item(
        PlanItemDTO(PLAN_ITEM, 1, PATIENT, ROOT_CANAL, 7, PlanItemStatus.REFERRED, teeth=(11,))
    )
    return diagnosis


def _referrals() -> InMemoryReferralsFacade:
    referrals = InMemoryReferralsFacade(now=NOW)
    referrals.add_referral(
        ReferralDTO(
            REFERRAL,
            patient_id=PATIENT,
            from_clinic_id=DIAG_CLINIC,
            to_clinic_id=ENDO_CLINIC,
            referred_by_id=DIAG_SUPERVISOR_ID,
            status=ReferralStatus.ASSIGNED,
            plan_item_ids=(PLAN_ITEM,),
            sent_at=NOW,
            assigned_student_id=STUDENT,
        )
    )
    return referrals


def _media() -> InMemoryMediaFacade:
    media = InMemoryMediaFacade()
    media.add_media(MediaDTO(PHOTO, MediaKind.PHOTO, STUDENT, patient_id=PATIENT))
    media.add_media(MediaDTO(XRAY, MediaKind.XRAY, STUDENT, patient_id=PATIENT))
    media.add_media(MediaDTO(OTHER_PHOTO, MediaKind.PHOTO, STUDENT, patient_id=PATIENT))
    return media


@dataclass
class Fakes:
    store: InMemoryWorkcardsStore = field(default_factory=InMemoryWorkcardsStore)
    setup: InMemorySetupFacade = field(default_factory=_setup)
    academics: InMemoryAcademicsFacade = field(default_factory=_academics)
    accounts: InMemoryAccountsFacade = field(default_factory=_accounts)
    patients: InMemoryPatientsFacade = field(default_factory=_patients)
    diagnosis: InMemoryDiagnosisFacade = field(default_factory=_diagnosis)
    referrals: InMemoryReferralsFacade = field(default_factory=_referrals)
    media: InMemoryMediaFacade = field(default_factory=_media)
    notifier: FakeNotifier = field(default_factory=FakeNotifier)
    clock: FixedClock = field(default_factory=lambda: FixedClock(NOW))
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)

    # Services ----------------------------------------------------------------------------

    def create_card(self) -> CreateWorkCard:
        return CreateWorkCard(self.store.cards, self.academics, self.audit, self.uow)

    def create_case_service(self) -> CreateCaseFromReferral:
        s = self.store
        return CreateCaseFromReferral(
            s.cards,
            s.cases,
            s.steps,
            self.referrals,
            self.diagnosis,
            self.academics,
            self.setup,
            self.create_card(),
            self.audit,
            self.uow,
        )

    def transfer_service(self) -> TransferOpenCases:
        s = self.store
        return TransferOpenCases(
            s.cards, s.cases, self.academics, self.create_card(), self.audit, self.uow
        )

    def submit_service(self) -> SubmitStep:
        s = self.store
        return SubmitStep(
            s.cases,
            s.steps,
            self.academics,
            self.accounts,
            self.media,
            self.referrals,
            self.notifier,
            self.clock,
            self.audit,
            self.uow,
        )

    def approve_service(self) -> ApproveStep:
        s = self.store
        return ApproveStep(
            s.cases, s.steps, self.academics, self.notifier, self.clock, self.audit, self.uow
        )

    def return_service(self) -> ReturnStep:
        s = self.store
        return ReturnStep(
            s.cases, s.steps, self.academics, self.notifier, self.clock, self.audit, self.uow
        )

    def complete_service(self) -> CompleteCase:
        s = self.store
        return CompleteCase(
            s.cases,
            s.steps,
            self.academics,
            self.accounts,
            self.referrals,
            self.diagnosis,
            self.patients,
            self.notifier,
            self.clock,
            self.audit,
            self.uow,
        )

    def queries(self) -> WorkcardsQueries:
        s = self.store
        return WorkcardsQueries(
            s.cards,
            s.cases,
            s.steps,
            self.academics,
            self.diagnosis,
            self.media,
            self.setup,
            patients=self.patients,
            accounts=self.accounts,
        )

    def facade(self) -> WorkcardsFacadeService:
        return WorkcardsFacadeService(
            cases=self.store.cases,
            create_card=self.create_card(),
            create_case=self.create_case_service(),
            transfer=self.transfer_service(),
            queries=self.queries(),
        )

    # Shortcuts ---------------------------------------------------------------------------

    def case(self, referral_id=REFERRAL, student_id=STUDENT):
        return self.create_case_service().execute(referral_id, student_id)

    def steps(self, case_id):
        return self.store.steps.of_case(case_id)

    def submit(self, step_id, media_ids=(), note="تم", actor=STUDENT_ACTOR):
        return self.submit_service().execute(actor, SubmitStepCommand(step_id, note, media_ids))

    def approve(self, step_id, value=None, code=None, actor=SUPERVISOR, comment=""):
        return self.approve_service().execute(
            actor, ApproveStepCommand(step_id, value, code, comment)
        )

    def return_(self, step_id, comment="أعد الصورة", actor=SUPERVISOR):
        return self.return_service().execute(actor, ReturnStepCommand(step_id, comment))

    def add_xrays(self, step_id, *media_ids, actor=SUPERVISOR):
        s = self.store
        return AddStepXrays(
            s.cases, s.steps, self.academics, self.media, self.audit, self.uow
        ).execute(actor, AddStepXraysCommand(step_id, media_ids))

    def complete(self, case_id, actor=SUPERVISOR):
        return self.complete_service().execute(actor, CompleteCaseCommand(case_id))

    def all_approved(self):
        """A case whose two steps are approved."""
        case = self.case()
        first, second = self.steps(case.id)
        self.submit(first.id, (PHOTO,))
        self.approve(first.id, value=Decimal("8"))
        self.submit(second.id, (XRAY,))
        self.approve(second.id, code="pass")
        return case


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
    """Real rows: the current term, the endodontics clinic and course with two steps (a photo,
    then an X-ray), a student enrolled with their work card, a supervisor of the clinic and one
    of another clinic, management, a patient and an open case with its steps."""

    term: object
    clinic: object
    course: object
    case_type: object
    student: object
    other_student: object
    supervisor: object
    other_supervisor: object
    management: object
    patient: object
    card: object
    case: object
    steps: list

    def photo(self, kind: str = "photo", by=None):
        from apps.media.models import MediaFile

        return MediaFile.objects.create(
            kind=kind,
            uploaded_by=by or self.student,
            patient=self.patient,
            file=f"media/{kind}.jpg",
            content_type="image/jpeg",
            size=10,
            width=1,
            height=1,
            idempotency_key=f"{kind}-{MediaFile.all_objects.count()}",
        )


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
    from apps.patients.models import Patient
    from apps.setup.models import CaseType, Clinic, Department, Term
    from apps.workcards import container
    from apps.workcards.infrastructure.repositories import OrmCaseRepository, OrmStepRepository

    term = Term.objects.create(
        name="2026-2027 Fall",
        start_date=date(2026, 9, 14),
        end_date=date(2027, 1, 29),
        is_current=True,
    )
    department = Department.objects.create(name_ar="اللبية", name_en="Endodontics")
    clinic = Clinic.objects.create(number="2", name_ar="اللبية", name_en="Endo", type="treatment")
    other = Clinic.objects.create(number="9", name_ar="أخرى", name_en="Other", type="treatment")
    course = Course.objects.create(
        code="ENDO",
        name_ar="لبية",
        name_en="Endo",
        type="clinical",
        department=department,
        term=term,
    )
    CourseClinic.objects.create(course=course, clinic=clinic)
    case_type = CaseType.objects.create(name_ar="أمامية", name_en="Anterior", kind="clinical")
    CaseRequirement.objects.create(course=course, case_type=case_type, required_count=3)
    numeric = GradingScheme.objects.create(
        name_ar="رقمي", type="numeric", min_value=Decimal("0"), max_value=Decimal("10")
    )
    StepTemplate.objects.create(
        course=course,
        order=1,
        name_ar="فتح",
        name_en="Access",
        grading_scheme=numeric,
        photo_required=True,
    )
    StepTemplate.objects.create(
        course=course,
        case_type=case_type,
        order=2,
        name_ar="حشو",
        name_en="Obturation",
        grading_scheme=numeric,
        xray_required=True,
    )
    student = make_user("2021001", "student", full_name_en="First student")
    other_student = make_user("2021002", "student")
    enrollment = Enrollment.objects.create(student=student, course=course, term=term)
    Enrollment.objects.create(student=other_student, course=course, term=term)
    supervisor = make_user("dr.sami", "supervisor", full_name_en="Dr Sami")
    other_supervisor = make_user("dr.rana", "supervisor")
    SupervisorScope.objects.create(supervisor=supervisor, clinic=clinic)
    SupervisorScope.objects.create(supervisor=other_supervisor, clinic=other)
    patient = Patient.objects.create(file_no="2026-000001", full_name="مريض أول", sex="male")
    card = container.facade().create_work_card(enrollment.pk)
    case = OrmCaseRepository().create(
        {
            "work_card_id": card.id,
            "case_type_id": case_type.pk,
            "patient_id": patient.pk,
            "clinic_id": clinic.pk,
            "tooth": 11,
            "exercise_no": 1,
            "status": "open",
        }
    )
    from apps.academics import container as academics

    templates = academics.facade().step_templates(course.pk, case_type.pk)
    steps = list(OrmStepRepository().create_from(case.id, templates))
    return World(
        term=term,
        clinic=clinic,
        course=course,
        case_type=case_type,
        student=student,
        other_student=other_student,
        supervisor=supervisor,
        other_supervisor=other_supervisor,
        management=make_user("management", "management"),
        patient=patient,
        card=card,
        case=case,
        steps=steps,
    )
