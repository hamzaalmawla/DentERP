"""Work cards query services: reads that depend on the user apply the scope (design section 8).

Who reads a work card, a case and its steps:

- a student, their own cards and the cases on them; a step they did on a case that has moved
  to another student since (BR-09) stays readable to them;
- a supervisor, the cards of the courses in their scope or run in their clinics, and the cases
  of their clinics or courses (``SupervisorScopeDTO.covers``);
- management and the system administrator, every card (dashboard, read-only);
- nobody else (reception never sees clinical data). Outside the scope is 404.
"""

from collections.abc import Sequence
from dataclasses import replace
from datetime import UTC, date, datetime

from apps.core.application.dtos import Actor
from apps.core.domain.errors import NotFoundError
from apps.media.application.dtos import MediaOwner, OwnerKind
from apps.workcards.domain import roles

from .dtos import (
    ApprovalItemDTO,
    CaseDetailDTO,
    CaseDTO,
    ProgressDTO,
    StepDTO,
    WaitingStepDTO,
    WorkCardDetailDTO,
    WorkCardDTO,
    WorkCardProgressDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    CaseRepository,
    DiagnosisFacade,
    MediaFacade,
    PatientsFacade,
    SetupFacade,
    StepRepository,
    WorkCardRepository,
)

DIAGNOSIS = "diagnosis"
STEP = "step"
_EARLIEST = datetime.min.replace(tzinfo=UTC)


class WorkcardsQueries:
    def __init__(
        self,
        cards: WorkCardRepository,
        cases: CaseRepository,
        steps: StepRepository,
        academics: AcademicsFacade,
        diagnosis: DiagnosisFacade,
        media: MediaFacade,
        setup: SetupFacade,
        *,
        patients: PatientsFacade | None = None,
        accounts: AccountsFacade | None = None,
    ) -> None:
        self._cards = cards
        self._cases = cases
        self._steps = steps
        self._academics = academics
        self._diagnosis = diagnosis
        self._media = media
        self._setup = setup
        # P1.16: the names on the approvals queue; without them the names stay empty.
        self._patients = patients
        self._accounts = accounts

    # --- Scope ---------------------------------------------------------------------------

    def supervisor_course_ids(self, user_id: int) -> frozenset[int]:
        """The courses of the supervisor's scope and the courses run in their clinics (this
        term): the work cards they read."""
        scope = self._academics.supervisor_scope(user_id)
        course_ids = set(scope.course_ids)
        for clinic_id in scope.clinic_ids:
            course_ids |= {course.id for course in self._academics.courses_in_clinic(clinic_id)}
        return frozenset(course_ids)

    def covers_card(self, actor: Actor, card: WorkCardDTO) -> bool:
        if actor.role in roles.SEE_ALL:
            return True
        if actor.role == roles.STUDENT:
            return card.student_id == actor.user_id
        if actor.role == roles.SUPERVISOR:
            return card.course_id in self.supervisor_course_ids(actor.user_id)
        return False

    def covers_case(self, actor: Actor, case: CaseDTO) -> bool:
        if actor.role in roles.SEE_ALL:
            return True
        if actor.role == roles.STUDENT:
            return case.student_id == actor.user_id
        if actor.role == roles.SUPERVISOR:
            return self._academics.supervisor_scope(actor.user_id).covers(
                clinic_id=case.clinic_id, course_id=case.course_id
            )
        return False

    def can_read_case(self, actor: Actor, case_id: int) -> bool:
        case = self._cases.get(case_id)
        return case is not None and self.covers_case(actor, case)

    def can_read_step(self, actor: Actor, step_id: int) -> bool:
        step = self._steps.get(step_id)
        if step is None:
            return False
        if actor.role == roles.STUDENT and step.student_id == actor.user_id:
            return True  # BR-09: the student who did it, after a transfer too
        return self.can_read_case(actor, step.case_id)

    def dashboard_scope(self, actor: Actor) -> tuple[frozenset[int], frozenset[int]] | None:
        """(clinic ids, course ids) whose cases and steps the dashboard shows the actor;
        ``None`` for all (management, the system administrator)."""
        if actor.role in roles.SEE_ALL:
            return None
        if actor.role == roles.SUPERVISOR:
            scope = self._academics.supervisor_scope(actor.user_id)
            return frozenset(scope.clinic_ids), frozenset(scope.course_ids)
        return frozenset(), frozenset()

    # --- Work cards ------------------------------------------------------------------------

    def progress(self, card: WorkCardDTO) -> WorkCardProgressDTO:
        """US-08, BR-09: completed cases per case type against the course's requirements;
        a case type with completed cases but no requirement is listed with 0 required."""
        done = dict(self._cases.completed_counts(card.id))
        items = [
            ProgressDTO(r.case_type_id, done.pop(r.case_type_id, 0), r.required_count)
            for r in self._academics.case_requirements(card.course_id)
        ]
        items += [ProgressDTO(case_type_id, count, 0) for case_type_id, count in done.items()]
        return WorkCardProgressDTO(card.id, card.enrollment_id, tuple(items))

    def cards(
        self,
        actor: Actor,
        *,
        student_id: int | None = None,
        course_id: int | None = None,
        term_id: int | None = None,
    ) -> Sequence[WorkCardDetailDTO]:
        """ST-07: the cards of this term (or ``term_id``) the actor reads, with progress."""
        term = term_id if term_id is not None else self._setup.current_term().id
        if actor.role == roles.STUDENT:
            found = self._cards.find(term_id=term, student_id=actor.user_id)
        elif actor.role == roles.SUPERVISOR:
            course_ids = sorted(self.supervisor_course_ids(actor.user_id))
            found = self._cards.find(term_id=term, student_id=student_id, course_ids=course_ids)
        elif actor.role in roles.SEE_ALL:
            found = self._cards.find(term_id=term, student_id=student_id)
        else:
            found = ()
        return tuple(
            WorkCardDetailDTO(card, self.progress(card))
            for card in found
            if course_id is None or card.course_id == course_id
        )

    def card(self, actor: Actor, card_id: int) -> WorkCardDetailDTO:
        """A card with its progress and its cases with their steps and grades."""
        card = self._cards.get(card_id)
        if card is None or not self.covers_card(actor, card):
            raise NotFoundError()
        cases = self._cases.of_cards([card.id])
        steps = self._steps.of_cases([case.id for case in cases])
        details = tuple(CaseDetailDTO(case, tuple(steps.get(case.id, ()))) for case in cases)
        return WorkCardDetailDTO(card, self.progress(card), details)

    # --- Cases -----------------------------------------------------------------------------

    def case(self, actor: Actor, case_id: int) -> CaseDetailDTO:
        """ST-08: a case with its steps in order, each with its files."""
        case = self._cases.get(case_id)
        if case is None or not self.covers_case(actor, case):
            raise NotFoundError()
        return CaseDetailDTO(
            case, tuple(self.with_media(s, case) for s in self._steps.of_case(case.id))
        )

    def with_media(self, step: StepDTO, case: CaseDTO) -> StepDTO:
        files = self._media.media_of(MediaOwner(OwnerKind.STEP, step.id, case.patient_id))
        return replace(step, media_ids=tuple(m.id for m in files))

    # --- Approvals --------------------------------------------------------------------------

    def waiting_steps(self, actor: Actor) -> Sequence[WaitingStepDTO]:
        """SV-07: submitted steps of the supervisor's clinics and courses, not their own."""
        if actor.role != roles.SUPERVISOR:
            return ()
        scope = self._academics.supervisor_scope(actor.user_id)
        if not scope.clinic_ids and not scope.course_ids:
            return ()
        return tuple(
            item
            for item in self._steps.waiting(
                clinic_ids=sorted(scope.clinic_ids), course_ids=sorted(scope.course_ids)
            )
            if actor.user_id not in (item.case.student_id, item.step.student_id)
        )

    def steps_waiting_count(self, actor: Actor) -> int:
        return len(self.waiting_steps(actor))

    def steps_done_on(self, clinic_id: int, day: date) -> Sequence[StepDTO]:
        """Steps approved on the day in cases of the clinic (F8 report, P1.11)."""
        return tuple(self._steps.approved_on(clinic_id, day))

    def approvals(
        self, actor: Actor, *, clinic_id: int | None = None, type: str | None = None
    ) -> Sequence[ApprovalItemDTO]:
        """One queue of the diagnoses and steps waiting for the supervisor, oldest first,
        filtered by clinic and by type (``diagnosis`` or ``step``)."""
        items: list[ApprovalItemDTO] = []
        if type in (None, DIAGNOSIS):
            items += [
                ApprovalItemDTO(
                    DIAGNOSIS, d.id, d.patient_id, d.student_id, d.clinic_id, d.submitted_at
                )
                for d in self._diagnosis.submitted_for(actor)
                if d.student_id != actor.user_id
            ]
        if type in (None, STEP):
            items += [
                ApprovalItemDTO(
                    STEP,
                    w.step.id,
                    w.case.patient_id,
                    w.step.student_id or w.case.student_id,
                    w.case.clinic_id,
                    w.step.submitted_at,
                    case_id=w.case.id,
                    step_order=w.step.order,
                    step_name_ar=w.step.name_ar,
                    step_name_en=w.step.name_en,
                )
                for w in self.waiting_steps(actor)
            ]
        if clinic_id is not None:
            items = [item for item in items if item.clinic_id == clinic_id]
        items = self._with_names(items)
        return sorted(items, key=lambda i: (i.submitted_at or _EARLIEST, i.type, i.id))

    def _with_names(self, items: list[ApprovalItemDTO]) -> list[ApprovalItemDTO]:
        """P1.16: the patient and student names of the page, one read per facade."""
        if not items:
            return items
        patients = (
            self._patients.get_patient_summaries([i.patient_id for i in items])
            if self._patients is not None
            else {}
        )
        users = (
            self._accounts.get_users([i.student_id for i in items])
            if self._accounts is not None
            else {}
        )
        named = []
        for item in items:
            patient = patients.get(item.patient_id)
            student = users.get(item.student_id)
            named.append(
                replace(
                    item,
                    patient_name=patient.full_name if patient else "",
                    patient_file_no=patient.file_no if patient else "",
                    student_name_ar=student.full_name_ar if student else "",
                    student_name_en=student.full_name_en if student else "",
                )
            )
        return named


class DisplayNames:
    """Names the dashboard shows next to ids: patients (patients facade), users (accounts),
    clinics and case types (setup), courses (academics). One per page: it remembers what it
    read."""

    def __init__(
        self,
        patients: PatientsFacade,
        accounts: AccountsFacade,
        setup: SetupFacade,
        academics: AcademicsFacade,
    ) -> None:
        self._patients = patients
        self._accounts = accounts
        self._setup = setup
        self._academics = academics
        self._cache: dict[tuple, str] = {}

    def _remember(self, key: tuple, read) -> str:
        if key not in self._cache:
            try:
                self._cache[key] = read()
            except NotFoundError:
                self._cache[key] = str(key[-1])
        return self._cache[key]

    @staticmethod
    def _pick(arabic: bool, ar: str, en: str) -> str:
        return ar if arabic or not en else en

    def patient(self, patient_id: int) -> str:
        def read():
            patient = self._patients.get_patient_summary(patient_id)
            return f"{patient.file_no} — {patient.full_name}"

        return self._remember(("patient", patient_id), read)

    def user(self, user_id: int | None, *, arabic: bool) -> str:
        if user_id is None:
            return ""

        def read():
            user = self._accounts.get_user(user_id)
            return self._pick(arabic, user.full_name_ar, user.full_name_en)

        return self._remember(("user", arabic, user_id), read)

    def clinic(self, clinic_id: int, *, arabic: bool) -> str:
        def read():
            clinic = self._setup.get_clinic(clinic_id)
            return f"{clinic.number} — {self._pick(arabic, clinic.name_ar, clinic.name_en)}"

        return self._remember(("clinic", arabic, clinic_id), read)

    def case_type(self, case_type_id: int, *, arabic: bool) -> str:
        def read():
            case_type = self._setup.get_case_type(case_type_id)
            return self._pick(arabic, case_type.name_ar, case_type.name_en)

        return self._remember(("case_type", arabic, case_type_id), read)

    def course(self, course_id: int | None, *, arabic: bool) -> str:
        if course_id is None:
            return ""

        def read():
            course = self._academics.get_course(course_id)
            return f"{course.code} — {self._pick(arabic, course.name_ar, course.name_en)}"

        return self._remember(("course", arabic, course_id), read)
