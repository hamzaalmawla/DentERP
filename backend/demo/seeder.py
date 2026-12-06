"""Builds the demo data of P1.12 through the application services of every module.

Nothing is written to a model directly: each record is made by the service the clinic would use
(registration by reception, diagnoses by students, approvals by supervisors…), acting as the
demo user who does that job, so every rule, audit row, history row and notification applies.
The services read the real clock, so the demo is dated today.

What it makes (docs/build-prompts.md, P1.12 step 1):

- ``demo_<role>`` for every role (``create_demo_users``), 20 students ``demo_student_01``…``20``
  and a second supervisor ``demo_supervisor_endo``, all with the same password;
- ``demo_supervisor`` scoped to the diagnosis clinic, ``demo_supervisor_endo`` to the
  Endodontics clinic; the students enrolled in the Diagnosis and Endodontics courses of the
  current term (``seed_defaults`` and ``seed_academics`` make the term, clinics and courses);
- chair labels and a floor plan for each clinic, a week of chair distribution in each;
- 30 patients with Arabic names: some only registered, some waiting in the diagnosis queue,
  diagnoses in every state (draft, submitted, returned, approved), referrals in every state
  (sent, accepted, rejected, assigned), Endodontics cases with steps in every state (pending,
  submitted, returned, approved) and completed cases;
- morning and afternoon rounds with faults, tickets open, in progress and resolved;
- the live chair board granted by the dean to ``demo_management``.

Safe to run again: the demo is made once, in one transaction; when its students already exist
nothing more is made.
"""

import io
from collections import Counter
from dataclasses import dataclass, field
from datetime import date, timedelta
from decimal import Decimal

from PIL import Image

from apps.academics import container as academics
from apps.academics.application.services import SaveRecordCommand
from apps.academics.domain.records import Table
from apps.accounts import container as accounts
from apps.accounts.application.services import ChangePasswordCommand, CreateUserCommand
from apps.core import container as core
from apps.core.application.dtos import Actor
from apps.core.infrastructure.request_context import acting_as
from apps.diagnosis import container as diagnosis
from apps.diagnosis.application.services import (
    CreateDiagnosisCommand,
    ReviewCommand,
    SubmitDiagnosisCommand,
    UpdateDraftCommand,
)
from apps.diagnosis.domain.f1 import (
    F1Changes,
    HistoryAnswer,
    IndexScore,
    PlanEntry,
    SoftTissueFinding,
    ToothFinding,
)
from apps.maintenance import container as maintenance
from apps.maintenance.application.services import (
    FailedCheck,
    OpenTicketCommand,
    ResolveTicketCommand,
    SubmitRoundCommand,
)
from apps.maintenance.domain.values import RoundKind
from apps.media import container as media
from apps.media.application.services import UploadCommand
from apps.media.domain.values import MediaKind
from apps.patients import container as patients
from apps.patients.application.services import (
    AssignFromQueueCommand,
    RegisterPatientCommand,
    SendToQueueCommand,
)
from apps.patients.domain.patient import PatientDetails
from apps.referrals import container as referrals
from apps.referrals.application.services import (
    AcceptReferralCommand,
    AssignReferralCommand,
    CreateReferralCommand,
    RejectReferralCommand,
)
from apps.scheduling import container as scheduling
from apps.scheduling.application.services import (
    SaveDistributionCommand,
    SuggestDistributionCommand,
)
from apps.setup import container as setup
from apps.setup.application.dtos import ArrangeChairsCommand, ChairPlacement, ClinicType
from apps.workcards import container as workcards
from apps.workcards.application.services import (
    ApproveStepCommand,
    CompleteCaseCommand,
    ReturnStepCommand,
    SubmitStepCommand,
)

DEFAULT_PASSWORD = "Spu-Demo-2026"
STUDENT_COUNT = 20
ENDO_SUPERVISOR = "demo_supervisor_endo"
FIRST_STUDENT = "demo_student_01"
DISTRIBUTION_DAYS = 7
FLOOR_COLUMNS = 4

FIRST_NAMES = (
    ("محمد", "male"), ("أحمد", "male"), ("خالد", "male"), ("عمر", "male"), ("يوسف", "male"),
    ("سامر", "male"), ("علي", "male"), ("حسن", "male"), ("مازن", "male"), ("رامي", "male"),
    ("بشار", "male"), ("وسيم", "male"), ("طارق", "male"), ("فادي", "male"), ("كريم", "male"),
    ("فاطمة", "female"), ("مريم", "female"), ("سارة", "female"), ("نور", "female"),
    ("ريم", "female"), ("هبة", "female"), ("لينا", "female"), ("رنا", "female"),
    ("دانة", "female"), ("سلمى", "female"), ("ياسمين", "female"), ("ليلى", "female"),
    ("جود", "female"), ("رهف", "female"), ("آية", "female"),
)  # fmt: skip
FATHER_NAMES = ("عبد الله", "إبراهيم", "محمود", "سليم", "ناصر", "جميل")
FAMILY_NAMES = ("الحلبي", "الشامي", "العلي", "الحمصي", "الخطيب", "النجار", "المصري", "الأحمد")
STUDENT_NAMES = (
    "عبد الرحمن الصباغ", "لمى القاسم", "حمزة الدروبي", "تسنيم الزعبي", "معاذ الحسن",
    "شهد الكردي", "أنس العمر", "بتول السيد", "قصي المحمد", "رغد الحموي",
    "باسل الخوري", "إسراء الشيخ", "ورد الرفاعي", "زين العابدين", "ميس الأسعد",
    "غيث الحسين", "روان السعدي", "مهند الجابر", "دعاء البكري", "يزن الطويل",
)  # fmt: skip
JOBS = ("مدرس", "مهندس", "طالب جامعي", "موظف", "محاسب", "ممرضة", "ربة منزل", "تاجر")
AREAS = ("دمشق، المزة", "دمشق، المالكي", "ريف دمشق، جرمانا", "دمشق، الميدان", "دمشق، باب توما")
COMPLAINTS = ("ألم عند المضغ", "حساسية للبارد", "ألم ليلي عفوي", "تورم في اللثة", "كسر في السن")
TEETH = (36, 46, 11, 24, 37, 15, 26, 45)


@dataclass
class SeedReport:
    """What was made, by kind; ``already`` when the demo was there before."""

    already: bool = False
    made: Counter = field(default_factory=Counter)


@dataclass
class _People:
    password: str
    admin: Actor = None
    reception: Actor = None
    dean: Actor = None
    technician: Actor = None
    management_id: int = 0
    diag_sup: Actor = None
    endo_sup: Actor = None
    students: list = field(default_factory=list)  # Actor of each student


def _as(user_id: int, role: str) -> Actor:
    return Actor(user_id, role)


def _image(color: tuple[int, int, int]) -> bytes:
    """A small JPEG for the steps that need a photo or an X-ray."""
    buffer = io.BytesIO()
    Image.new("RGB", (96, 64), color).save(buffer, "JPEG")
    return buffer.getvalue()


class DemoSeeder:
    """``seed()`` makes the demo; see the module docstring."""

    def __init__(self, password: str = DEFAULT_PASSWORD) -> None:
        self._people = _People(password=password)
        self._report = SeedReport()

    # --- Entry point ------------------------------------------------------------------------

    def seed(self) -> SeedReport:
        with acting_as(None):
            setup.seed_defaults().execute()
            academics.seed_academics().execute()
            accounts.create_demo_users().execute(self._people.password)
        if self._find(FIRST_STUDENT, "student") is not None:
            self._report.already = True
            return self._report
        self._clinics()
        self._users()
        self._academics()
        self._floor_plans()
        self._distribution()
        self._patients()
        self._maintenance()
        self._board()
        return self._report

    # --- Lookups ----------------------------------------------------------------------------

    def _find(self, username: str, role: str):
        return next(
            (u for u in accounts.facade().users_with_role(role) if u.username == username), None
        )

    def _clinics(self) -> None:
        facade = setup.facade()
        self._diag_clinic = facade.list_clinics(type=ClinicType.DIAGNOSIS)[0]
        self._endo_clinic = next(
            c
            for c in facade.list_clinics(type=ClinicType.TREATMENT)
            if academics.facade().courses_in_clinic(c.id)
        )
        self._diag_course = academics.facade().courses_in_clinic(self._diag_clinic.id)[0]
        self._endo_course = academics.facade().courses_in_clinic(self._endo_clinic.id)[0]
        self._lookups = setup.get_lookups().execute()

    # --- People -----------------------------------------------------------------------------

    def _users(self) -> None:
        p = self._people
        demo = {role: self._find(f"demo_{role}", role) for role in _DEMO_ROLES}
        p.admin = _as(demo["super_admin"].id, "super_admin")
        p.reception = _as(demo["reception"].id, "reception")
        p.dean = _as(demo["dean"].id, "dean")
        p.technician = _as(demo["technician"].id, "technician")
        p.management_id = demo["management"].id
        p.diag_sup = _as(demo["supervisor"].id, "supervisor")
        endo = self._create_user(
            ENDO_SUPERVISOR, "مشرف المداواة اللبية", "Endodontics supervisor", "supervisor"
        )
        p.endo_sup = _as(endo, "supervisor")
        for number, name in enumerate(STUDENT_NAMES[:STUDENT_COUNT], start=1):
            user_id = self._create_user(
                f"demo_student_{number:02d}",
                name,
                f"Demo student {number:02d}",
                "student",
                university_id=f"2026{number:05d}",
            )
            p.students.append(_as(user_id, "student"))

    def _create_user(self, username, name_ar, name_en, role, university_id="") -> int:
        """A user made by the super admin, who then sets the demo password (as a new user does
        at the first login)."""
        p = self._people
        with acting_as(p.admin.user_id):
            created = accounts.create_user().execute(
                p.admin,
                CreateUserCommand(
                    username=username,
                    full_name_ar=name_ar,
                    full_name_en=name_en,
                    roles=(role,),
                    university_id=university_id,
                ),
            )
        user_id = created.user.id
        with acting_as(user_id):
            accounts.change_password().execute(
                ChangePasswordCommand(user_id, created.temporary_password, p.password)
            )
        self._report.made["users"] += 1
        return user_id

    def _academics(self) -> None:
        p = self._people
        save = academics.save_record()
        scopes = ((p.diag_sup, self._diag_clinic), (p.endo_sup, self._endo_clinic))
        with acting_as(p.admin.user_id):
            for supervisor, clinic in scopes:
                save.execute(
                    p.admin,
                    SaveRecordCommand(
                        Table.SUPERVISOR_SCOPE,
                        {"supervisor_id": supervisor.user_id, "clinic_id": clinic.id},
                    ),
                )
                self._report.made["supervisor scopes"] += 1
            for student in p.students:
                for course in (self._diag_course, self._endo_course):
                    save.execute(
                        p.admin,
                        SaveRecordCommand(
                            Table.ENROLLMENT,
                            {"student_id": student.user_id, "course_id": course.id},
                        ),
                    )
                    self._report.made["enrollments"] += 1

    # --- Chairs -----------------------------------------------------------------------------

    def _floor_plans(self) -> None:
        """Rows of four chairs labelled by row letter and seat (A1, A2, … B1, …)."""
        p = self._people
        for clinic in (self._diag_clinic, self._endo_clinic):
            chairs = sorted(setup.facade().list_chairs(clinic.id), key=lambda c: c.number)
            rows = max((len(chairs) + FLOOR_COLUMNS - 1) // FLOOR_COLUMNS, 1)
            placements = tuple(
                ChairPlacement(
                    chair.id,
                    label=f"{chr(ord('A') + n // FLOOR_COLUMNS)}{n % FLOOR_COLUMNS + 1}",
                    row=n // FLOOR_COLUMNS + 1,
                    col=n % FLOOR_COLUMNS + 1,
                )
                for n, chair in enumerate(chairs)
            )
            with acting_as(p.admin.user_id):
                setup.arrange_chairs().execute(
                    p.admin, ArrangeChairsCommand(clinic.id, rows, FLOOR_COLUMNS, placements)
                )
            self._report.made["floor plans"] += 1

    def _distribution(self) -> None:
        """The suggested distribution of the coming week, saved, for each clinic's course."""
        p = self._people
        start = today()
        end = start + timedelta(days=DISTRIBUTION_DAYS - 1)
        for clinic, course in (
            (self._diag_clinic, self._diag_course),
            (self._endo_clinic, self._endo_course),
        ):
            with acting_as(p.admin.user_id):
                entries = scheduling.suggest_distribution().execute(
                    p.admin, SuggestDistributionCommand(clinic.id, course.id, start, end)
                )
                saved = scheduling.save_distribution().execute(
                    p.admin,
                    SaveDistributionCommand(
                        clinic.id,
                        course.id,
                        tuple(sorted({(e.day, e.session_id) for e in entries})),
                        entries,
                    ),
                )
            self._report.made["chair assignments"] += saved.added

    def _board(self) -> None:
        p = self._people
        with acting_as(p.dean.user_id):
            scheduling.grant_board_access().execute(p.dean, p.management_id)
        self._report.made["board grants"] += 1

    # --- Patients, diagnoses, referrals and cases --------------------------------------------

    def _patients(self) -> None:
        """30 patients, each taken as far along the Release 1 flow as its place in the list:

        0-3 registered; 4-7 waiting in the queue; 8-9 assigned; 10-11 draft; 12-13 submitted;
        14-15 returned; 16-29 approved, then 16 not referred, 17-18 referral sent, 19 rejected,
        20 accepted, 21-29 assigned with a case: 21 no step sent, 22 a step submitted, 23 a step
        returned, 24 a step approved and the next submitted, 25 three steps approved, 26-27 every
        step approved, 28-29 completed.
        """
        for n, (first, sex) in enumerate(FIRST_NAMES):
            patient_id = self._register(n, first, sex)
            if n < 4:
                continue
            entry_id = self._send_to_queue(patient_id)
            if n < 8:
                continue
            student = self._people.students[n % STUDENT_COUNT]
            self._assign(entry_id, student)
            if n < 10:
                continue
            diagnosis_id = self._draft(patient_id, student, n)
            if n < 12:
                continue
            self._submit(diagnosis_id, student)
            if n < 14:
                continue
            if n < 16:
                self._return(diagnosis_id)
                continue
            plan_item_id = self._approve(diagnosis_id)
            if n == 16:
                continue
            referral_id = self._refer(diagnosis_id, plan_item_id, n)
            if n < 19:
                continue
            if n == 19:
                self._reject(referral_id)
                continue
            self._accept(referral_id)
            if n == 20:
                continue
            treating = self._people.students[(n + 7) % STUDENT_COUNT]
            case_id = self._assign_referral(referral_id, treating)
            self._treat(case_id, treating, patient_id, n)

    def _register(self, n: int, first: str, sex: str) -> int:
        p = self._people
        father = FATHER_NAMES[n % len(FATHER_NAMES)]
        family = FAMILY_NAMES[n % len(FAMILY_NAMES)]
        now = today()
        details = PatientDetails(
            full_name=f"{first} {father} {family}",
            sex=sex,
            date_of_birth=date(now.year - 18 - (n * 7) % 50, 1 + n % 12, 1 + n % 28),
            national_id=f"0100{n + 1:07d}",
            phone=f"0933{n + 1:06d}",
            job=JOBS[n % len(JOBS)],
            address=AREAS[n % len(AREAS)],
        )
        with acting_as(p.reception.user_id):
            patient = patients.register_patient().execute(
                p.reception, RegisterPatientCommand(details)
            )
        self._report.made["patients"] += 1
        return patient.id

    def _send_to_queue(self, patient_id: int) -> int:
        p = self._people
        with acting_as(p.reception.user_id):
            entry = patients.send_to_diagnosis_queue().execute(
                p.reception, SendToQueueCommand(patient_id, self._diag_clinic.id)
            )
        return entry.id

    def _assign(self, entry_id: int, student: Actor) -> None:
        p = self._people
        with acting_as(p.diag_sup.user_id):
            patients.assign_from_queue().execute(
                p.diag_sup, AssignFromQueueCommand(entry_id, student.user_id)
            )

    def _draft(self, patient_id: int, student: Actor, n: int) -> int:
        """A new diagnosis with every section filled from the configuration lists."""
        lookups = self._lookups
        tooth = TEETH[n % len(TEETH)]
        treatment = next(
            t for t in lookups.treatment_types if t.department_id == self._endo_clinic.department_id
        )
        changes = F1Changes(
            chief_complaint=COMPLAINTS[n % len(COMPLAINTS)],
            medical_history=tuple(
                HistoryAnswer(item.id, "لا يوجد" if item.answer_type == "text" else "no")
                for item in lookups.medical_history_items
            ),
            tooth_findings=tuple(ToothFinding(tooth, code.id) for code in lookups.tooth_codes[:1]),
            soft_tissue_findings=tuple(
                SoftTissueFinding(site.id, True) for site in lookups.soft_tissue_sites
            ),
            index_scores=tuple(
                IndexScore(d.id, d.min_score + n % (d.max_score - d.min_score + 1))
                for d in lookups.index_definitions
            ),
            diagnosis_text=f"التهاب لب غير ردود في السن {tooth}",
            plan_items=(PlanEntry(treatment.id, (tooth,)),),
        )
        with acting_as(student.user_id):
            draft = diagnosis.create_diagnosis().execute(
                student, CreateDiagnosisCommand(patient_id)
            )
            diagnosis.update_draft().execute(student, UpdateDraftCommand(draft.id, changes))
        self._report.made["diagnoses"] += 1
        return draft.id

    def _submit(self, diagnosis_id: int, student: Actor) -> None:
        with acting_as(student.user_id):
            diagnosis.submit_diagnosis().execute(
                student, SubmitDiagnosisCommand(diagnosis_id, self._people.diag_sup.user_id)
            )

    def _return(self, diagnosis_id: int) -> None:
        sup = self._people.diag_sup
        with acting_as(sup.user_id):
            diagnosis.return_diagnosis().execute(
                sup, ReviewCommand(diagnosis_id, "أكمل وصف الشكوى الرئيسية")
            )

    def _approve(self, diagnosis_id: int) -> int:
        sup = self._people.diag_sup
        with acting_as(sup.user_id):
            approved = diagnosis.approve_diagnosis().execute(sup, ReviewCommand(diagnosis_id))
        return approved.plan_items[0].id

    def _refer(self, diagnosis_id: int, plan_item_id: int, n: int) -> int:
        sup = self._people.diag_sup
        with acting_as(sup.user_id):
            referral = referrals.create_referral().execute(
                sup,
                CreateReferralCommand(
                    diagnosis_id,
                    (plan_item_id,),
                    self._endo_clinic.id,
                    procedure=f"معالجة لبية للسن {TEETH[n % len(TEETH)]}",
                ),
            )
        self._report.made["referrals"] += 1
        return referral.id

    def _reject(self, referral_id: int) -> None:
        sup = self._people.endo_sup
        with acting_as(sup.user_id):
            referrals.reject_referral().execute(
                sup, RejectReferralCommand(referral_id, "لا يوجد مكان هذا الفصل")
            )

    def _accept(self, referral_id: int) -> None:
        sup = self._people.endo_sup
        with acting_as(sup.user_id):
            referrals.accept_referral().execute(sup, AcceptReferralCommand(referral_id))

    def _assign_referral(self, referral_id: int, student: Actor) -> int:
        sup = self._people.endo_sup
        with acting_as(sup.user_id):
            assigned = referrals.assign_referral().execute(
                sup, AssignReferralCommand(referral_id, student.user_id)
            )
        self._report.made["cases"] += 1
        return assigned.case_id

    def _treat(self, case_id: int, student: Actor, patient_id: int, n: int) -> None:
        """Steps sent and reviewed as far as the patient's place says (see ``_patients``)."""
        steps = workcards.queries().case(student, case_id).steps
        approved = {21: 0, 22: 0, 23: 0, 24: 1, 25: 3}.get(n, len(steps))
        approved = min(approved, len(steps))
        for step in steps[:approved]:
            self._submit_step(step, student, patient_id)
            self._approve_step(step.id)
        following = steps[approved] if approved < len(steps) else None
        if following is not None and n in (22, 23, 24):
            self._submit_step(following, student, patient_id)
            if n == 23:
                sup = self._people.endo_sup
                with acting_as(sup.user_id):
                    workcards.return_step().execute(
                        sup, ReturnStepCommand(following.id, "الصورة غير واضحة، أعد التصوير")
                    )
        if n >= 28:
            sup = self._people.endo_sup
            with acting_as(sup.user_id):
                workcards.complete_case().execute(sup, CompleteCaseCommand(case_id))
            self._report.made["completed cases"] += 1

    def _submit_step(self, step, student: Actor, patient_id: int) -> None:
        kinds = [MediaKind.PHOTO] if step.photo_required else []
        kinds += [MediaKind.XRAY] if step.xray_required else []
        with acting_as(student.user_id):
            media_ids = tuple(
                media.upload_media()
                .execute(
                    student,
                    UploadCommand(
                        kind=kind,
                        content=_image((180, 120, 90) if kind == MediaKind.PHOTO else (40, 40, 40)),
                        patient_id=patient_id,
                    ),
                )
                .media.id
                for kind in kinds
            )
            workcards.submit_step().execute(
                student, SubmitStepCommand(step.id, note="تمت الخطوة", media_ids=media_ids)
            )
        self._report.made["photos and X-rays"] += len(media_ids)
        self._report.made["steps submitted"] += 1

    def _approve_step(self, step_id: int) -> None:
        sup = self._people.endo_sup
        with acting_as(sup.user_id):
            workcards.approve_step().execute(
                sup, ApproveStepCommand(step_id, grade_value=Decimal(85), comment="عمل جيد")
            )

    # --- Maintenance --------------------------------------------------------------------------

    def _maintenance(self) -> None:
        """Morning rounds of both clinics with one fault each (one takes the chair out of
        service), an afternoon round with all chairs OK, and a reported fault being fixed:
        tickets open, in progress and resolved."""
        tech = self._people.technician
        facade = setup.facade()
        blocking = next(c for c in self._lookups.fault_categories if c.blocks_chair)
        minor = next((c for c in self._lookups.fault_categories if not c.blocks_chair), blocking)
        item = self._lookups.checklist_items[0].id if self._lookups.checklist_items else None
        endo_chairs = facade.list_chairs(self._endo_clinic.id)
        diag_chairs = facade.list_chairs(self._diag_clinic.id)
        faults = (
            (self._endo_clinic, endo_chairs[2], blocking, "تسريب ماء من وحدة الشفط"),
            (self._diag_clinic, diag_chairs[5], minor, "ضوء الكرسي ضعيف"),
        )
        with acting_as(tech.user_id):
            for clinic, chair, category, note in faults:
                maintenance.submit_round().execute(
                    tech,
                    SubmitRoundCommand(
                        clinic.id,
                        RoundKind.MORNING,
                        (FailedCheck(chair.id, item, note, category.id),),
                    ),
                )
                self._report.made["rounds"] += 1
            maintenance.submit_round().execute(
                tech, SubmitRoundCommand(self._diag_clinic.id, RoundKind.AFTERNOON)
            )
            self._report.made["rounds"] += 1
        sup = self._people.endo_sup
        with acting_as(sup.user_id):
            reported = maintenance.open_ticket().execute(
                sup,
                OpenTicketCommand(endo_chairs[4].id, minor.id, "القبضة السريعة لا تعمل"),
            )
        with acting_as(tech.user_id):
            maintenance.start_ticket().execute(tech, reported.id)
            maintenance.resolve_ticket().execute(
                tech, ResolveTicketCommand(reported.id, "تم تبديل وصلة القبضة")
            )
            open_ = maintenance.open_ticket().execute(
                tech,
                OpenTicketCommand(diag_chairs[7].id, minor.id, "صوت غير طبيعي في الضاغط"),
            )
            maintenance.start_ticket().execute(tech, open_.id)
        self._report.made["tickets"] += 2 + len(faults)


_DEMO_ROLES = ("super_admin", "reception", "dean", "technician", "management", "supervisor")


def today() -> date:
    """Today in Damascus, from the clock the services read (the demo is dated today)."""
    return core.clock().today()
