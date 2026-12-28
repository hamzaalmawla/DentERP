from dataclasses import dataclass, field
from datetime import date

import pytest

from apps.academics.application.dtos import CourseDTO, CourseType, SupervisorScopeDTO
from apps.academics.testing import InMemoryAcademicsFacade
from apps.accounts.application.dtos import UserSummaryDTO
from apps.accounts.testing import InMemoryAccountsFacade
from apps.core.testing import FakeNotifier, FakeUnitOfWork, FixedClock, InMemoryAuditLogger
from apps.diagnosis.application.dtos import (
    F1Changes,
    HistoryAnswer,
    PlanEntry,
    SoftTissueFinding,
)
from apps.diagnosis.application.facade import DiagnosisFacadeService
from apps.diagnosis.application.queries import (
    DiagnosesToReferQueries,
    DiagnosisQueries,
    DiagnosisReviewerQueries,
)
from apps.diagnosis.application.services import (
    AddDiagnosisXrays,
    AddDiagnosisXraysCommand,
    ApproveDiagnosis,
    CreateDiagnosis,
    CreateDiagnosisCommand,
    ReturnDiagnosis,
    ReviewCommand,
    SubmitDiagnosis,
    SubmitDiagnosisCommand,
    UpdateDraft,
    UpdateDraftCommand,
)
from apps.diagnosis.testing import InMemoryDiagnosisStore
from apps.media.testing import InMemoryMediaFacade
from apps.patients.application.dtos import AssignmentPurpose, PatientSummaryDTO, Sex
from apps.patients.testing import InMemoryPatientsFacade
from apps.setup.application.dtos import (
    AnswerType,
    ClinicDTO,
    ClinicType,
    IndexDefinitionDTO,
    IndexKind,
    MedicalHistoryItemDTO,
    SoftTissueSiteDTO,
    Surface,
    TermDTO,
    ToothCodeDTO,
    TreatmentTypeDTO,
)
from apps.setup.testing import InMemorySetupFacade

from .helpers import (
    ANTICOAGULANT,
    CALCULUS_16,
    CARIES,
    CLINIC,
    COURSE_SUPERVISOR_ID,
    DIAG_COURSE,
    ENDO_DEPARTMENT,
    LIPS,
    MEDICATIONS,
    MISSING,
    OTHER_CLINIC,
    OTHER_PATIENT,
    OTHER_STUDENT,
    OTHER_SUPERVISOR_ID,
    PATIENT,
    ROOT_CANAL,
    SMOKING,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    SUPERVISOR_ID,
    TERM,
    TONGUE,
)


def _setup() -> InMemorySetupFacade:
    setup = InMemorySetupFacade()
    setup.add_term(TermDTO(TERM, "2026-2027 Fall", date(2026, 9, 14), date(2027, 1, 29), True))
    setup.add_clinic(ClinicDTO(CLINIC, "1", "التشخيص", "Diagnosis", ClinicType.DIAGNOSIS, None))
    setup.add_clinic(
        ClinicDTO(OTHER_CLINIC, "3", "تشخيص 2", "Diagnosis 2", ClinicType.DIAGNOSIS, None)
    )
    setup.add_medical_history_item(
        MedicalHistoryItemDTO(SMOKING, "التدخين", "Smoking", AnswerType.YES_NO, False, 1)
    )
    setup.add_medical_history_item(
        MedicalHistoryItemDTO(
            ANTICOAGULANT, "مميعات", "Anticoagulants", AnswerType.YES_NO_DETAILS, True, 2
        )
    )
    setup.add_medical_history_item(
        MedicalHistoryItemDTO(MEDICATIONS, "أدوية", "Medications", AnswerType.TEXT, True, 3)
    )
    setup.add_tooth_code(ToothCodeDTO(CARIES, "D", "نخر", "Decayed", "#ff0000", 1))
    setup.add_tooth_code(ToothCodeDTO(MISSING, "M", "مفقود", "Missing", "#000000", 2))
    setup.add_soft_tissue_site(SoftTissueSiteDTO(LIPS, "الشفاه", "Lips", 1))
    setup.add_soft_tissue_site(SoftTissueSiteDTO(TONGUE, "اللسان", "Tongue", 2))
    setup.add_index_definition(
        IndexDefinitionDTO(CALCULUS_16, IndexKind.CALCULUS, 16, Surface.BUCCAL, 0, 3, 1)
    )
    setup.add_treatment_type(
        TreatmentTypeDTO(ROOT_CANAL, "معالجة لبية", "Root canal", ENDO_DEPARTMENT, 9)
    )
    return setup


def _academics() -> InMemoryAcademicsFacade:
    academics = InMemoryAcademicsFacade(current_term_id=TERM)
    academics.add_course(
        CourseDTO(
            DIAG_COURSE,
            "DIAG",
            "تشخيص",
            "Diag",
            CourseType.CLINICAL,
            1,
            TERM,
            1,
            False,
            clinic_ids=(CLINIC,),
        )
    )
    academics.set_scope(SupervisorScopeDTO(SUPERVISOR_ID, clinic_ids=frozenset({CLINIC})))
    academics.set_scope(
        SupervisorScopeDTO(OTHER_SUPERVISOR_ID, clinic_ids=frozenset({OTHER_CLINIC}))
    )
    # A supervisor by course: works in the course's clinic.
    academics.set_scope(
        SupervisorScopeDTO(COURSE_SUPERVISOR_ID, course_ids=frozenset({DIAG_COURSE}))
    )
    return academics


def _accounts() -> InMemoryAccountsFacade:
    accounts = InMemoryAccountsFacade()
    for user_id in (STUDENT, OTHER_STUDENT):
        accounts.add_user(
            UserSummaryDTO(
                user_id, str(user_id), "طالب", "Student", str(user_id), frozenset({"student"})
            )
        )
    for user_id in (SUPERVISOR_ID, OTHER_SUPERVISOR_ID, COURSE_SUPERVISOR_ID):
        accounts.add_user(
            UserSummaryDTO(
                user_id, f"dr{user_id}", "د. سامي", "Dr Sami", None, frozenset({"supervisor"})
            )
        )
    return accounts


def _patients() -> InMemoryPatientsFacade:
    patients = InMemoryPatientsFacade()
    for patient_id in (PATIENT, OTHER_PATIENT):
        patients.add_patient(
            PatientSummaryDTO(patient_id, f"2026-00000{patient_id}", "مريض", Sex.MALE)
        )
    # The patient was given to the student from the diagnosis clinic's queue.
    patients.add_assigned_entry(PATIENT, CLINIC, STUDENT)
    patients.ensure_assignment(PATIENT, STUDENT, AssignmentPurpose.DIAGNOSIS)
    return patients


def complete_changes(**overrides) -> F1Changes:
    """Every section needed to submit."""
    values = {
        "chief_complaint": "ألم في الرحى",
        "medical_history": (
            HistoryAnswer(SMOKING, "no"),
            HistoryAnswer(ANTICOAGULANT, "yes", "Warfarin"),
            HistoryAnswer(MEDICATIONS, ""),
        ),
        "soft_tissue_findings": (SoftTissueFinding(LIPS, True), SoftTissueFinding(TONGUE, True)),
        "diagnosis_text": "نخر عميق",
        "plan_items": (PlanEntry(ROOT_CANAL, (36,)),),
        **overrides,
    }
    return F1Changes(**values)


@dataclass
class Fakes:
    store: InMemoryDiagnosisStore = field(default_factory=InMemoryDiagnosisStore)
    setup: InMemorySetupFacade = field(default_factory=_setup)
    academics: InMemoryAcademicsFacade = field(default_factory=_academics)
    accounts: InMemoryAccountsFacade = field(default_factory=_accounts)
    patients: InMemoryPatientsFacade = field(default_factory=_patients)
    media: InMemoryMediaFacade = field(default_factory=InMemoryMediaFacade)
    notifier: FakeNotifier = field(default_factory=FakeNotifier)
    clock: FixedClock = field(default_factory=FixedClock)
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)

    def create_service(self) -> CreateDiagnosis:
        s = self.store
        return CreateDiagnosis(
            s.diagnoses, s.plan_items, self.patients, self.setup, self.audit, self.uow
        )

    def update_service(self) -> UpdateDraft:
        s = self.store
        return UpdateDraft(s.diagnoses, s.plan_items, self.setup, self.media, self.audit, self.uow)

    def submit_service(self) -> SubmitDiagnosis:
        return SubmitDiagnosis(
            self.store.diagnoses,
            self.setup,
            self.patients,
            self.academics,
            self.accounts,
            self.notifier,
            self.clock,
            self.audit,
            self.uow,
        )

    def approve_service(self) -> ApproveDiagnosis:
        s = self.store
        return ApproveDiagnosis(
            s.diagnoses,
            s.plan_items,
            self.patients,
            self.academics,
            self.notifier,
            self.clock,
            self.audit,
            self.uow,
        )

    def return_service(self) -> ReturnDiagnosis:
        return ReturnDiagnosis(
            self.store.diagnoses, self.academics, self.notifier, self.clock, self.audit, self.uow
        )

    def queries(self) -> DiagnosisQueries:
        return DiagnosisQueries(self.store.diagnoses, self.patients, self.academics)

    def reviewer_queries(self) -> DiagnosisReviewerQueries:
        return DiagnosisReviewerQueries(self.store.diagnoses, self.accounts, self.academics)

    def to_refer_queries(self) -> DiagnosesToReferQueries:
        return DiagnosesToReferQueries(
            self.store.diagnoses, self.patients, self.academics, self.setup
        )

    def facade(self) -> DiagnosisFacadeService:
        s = self.store
        return DiagnosisFacadeService(
            diagnoses=s.diagnoses,
            plan_items=s.plan_items,
            queries=self.queries(),
            setup=self.setup,
            audit=self.audit,
            uow=self.uow,
        )

    # Shortcuts ---------------------------------------------------------------------------

    def create(self, actor=STUDENT_ACTOR, patient_id=PATIENT, revise=False):
        return self.create_service().execute(actor, CreateDiagnosisCommand(patient_id, revise))

    def update(self, diagnosis_id, changes: F1Changes, actor=STUDENT_ACTOR):
        return self.update_service().execute(actor, UpdateDraftCommand(diagnosis_id, changes))

    def submit(self, diagnosis_id, supervisor_id=SUPERVISOR_ID, actor=STUDENT_ACTOR):
        return self.submit_service().execute(
            actor, SubmitDiagnosisCommand(diagnosis_id, supervisor_id)
        )

    def approve(self, diagnosis_id, actor=SUPERVISOR):
        return self.approve_service().execute(actor, ReviewCommand(diagnosis_id))

    def return_(self, diagnosis_id, comment="أكمل الفحص", actor=SUPERVISOR):
        return self.return_service().execute(actor, ReviewCommand(diagnosis_id, comment))

    def add_xrays(self, diagnosis_id, *media_ids, actor=SUPERVISOR):
        return AddDiagnosisXrays(
            self.store.diagnoses, self.academics, self.media, self.audit, self.uow
        ).execute(actor, AddDiagnosisXraysCommand(diagnosis_id, media_ids))

    def filled(self, **overrides):
        diagnosis = self.create()
        return self.update(diagnosis.id, complete_changes(**overrides))

    def submitted(self):
        return self.submit(self.filled().id)

    def approved(self):
        return self.approve(self.submitted().id)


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
    """Real rows: the current term, a diagnosis clinic with its course, a student enrolled in
    it, a supervisor of the clinic and one of another clinic, management, the F1 lists, and a
    patient given to the student from the clinic's queue."""

    clinic: object
    other_clinic: object
    student: object
    other_student: object
    supervisor: object
    other_supervisor: object
    management: object
    reception: object
    patient: object
    smoking: object
    anticoagulant: object
    caries: object
    lips: object
    calculus: object
    root_canal: object
    department: object

    def complete_body(self) -> dict:
        return {
            "chief_complaint": "ألم",
            "medical_history": [
                {"item_id": self.smoking.pk, "answer": "no"},
                {"item_id": self.anticoagulant.pk, "answer": "yes", "details": "Warfarin"},
            ],
            "tooth_findings": [{"tooth": 36, "code_id": self.caries.pk}],
            "soft_tissue_findings": [{"site_id": self.lips.pk, "is_normal": True}],
            "index_scores": [{"definition_id": self.calculus.pk, "score": 2}],
            "diagnosis_text": "نخر عميق",
            "plan_items": [{"treatment_type_id": self.root_canal.pk, "teeth": [36]}],
        }


@pytest.fixture
def world(make_user) -> World:
    from apps.academics.models import Course, CourseClinic, Enrollment, SupervisorScope
    from apps.patients.models import DiagnosisQueueEntry, Patient, PatientAssignment
    from apps.setup.models import (
        CaseType,
        Clinic,
        Department,
        IndexDefinition,
        MedicalHistoryItem,
        SoftTissueSite,
        Term,
        ToothCode,
        TreatmentType,
    )

    term = Term.objects.create(
        name="2026-2027 Fall",
        start_date=date(2026, 9, 14),
        end_date=date(2027, 1, 29),
        is_current=True,
    )
    department = Department.objects.create(name_ar="اللبية", name_en="Endodontics")
    clinic = Clinic.objects.create(number="1", name_ar="تشخيص", name_en="Diag", type="diagnosis")
    other = Clinic.objects.create(number="3", name_ar="تشخيص 2", name_en="Diag 2", type="diagnosis")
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
    supervisor = make_user("dr.sami", "supervisor", full_name_en="Dr Sami")
    other_supervisor = make_user("dr.rana", "supervisor")
    SupervisorScope.objects.create(supervisor=supervisor, clinic=clinic)
    SupervisorScope.objects.create(supervisor=other_supervisor, clinic=other)
    patient = Patient.objects.create(file_no="2026-000001", full_name="مريض أول", sex="male")
    DiagnosisQueueEntry.objects.create(
        patient=patient, clinic=clinic, status="assigned", assigned_student=student
    )
    PatientAssignment.objects.create(patient=patient, student=student, purpose="diagnosis")
    case_type = CaseType.objects.create(name_ar="أمامية", name_en="Anterior", kind="clinical")
    return World(
        clinic=clinic,
        other_clinic=other,
        student=student,
        other_student=other_student,
        supervisor=supervisor,
        other_supervisor=other_supervisor,
        management=make_user("management", "management"),
        reception=make_user("reception", "reception"),
        patient=patient,
        smoking=MedicalHistoryItem.objects.create(
            question_ar="التدخين", question_en="Smoking", answer_type="yes_no", order=1
        ),
        anticoagulant=MedicalHistoryItem.objects.create(
            question_ar="مميعات",
            question_en="Anticoagulants",
            answer_type="yes_no_details",
            is_alert=True,
            order=2,
        ),
        caries=ToothCode.objects.create(
            letter="D", meaning_ar="نخر", meaning_en="Decayed", color="#ff0000"
        ),
        lips=SoftTissueSite.objects.create(name_ar="الشفاه", name_en="Lips"),
        calculus=IndexDefinition.objects.create(
            kind="calculus", tooth=16, surface="buccal", min_score=0, max_score=3
        ),
        root_canal=TreatmentType.objects.create(
            name_ar="معالجة لبية", name_en="Root canal", department=department, case_type=case_type
        ),
        department=department,
    )
