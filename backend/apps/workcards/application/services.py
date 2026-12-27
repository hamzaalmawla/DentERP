"""Work cards use cases: one class per use case, built in ``container.py`` (design section 5).

- ``CreateWorkCard``: one card per enrollment (academics calls it when a student is enrolled).
- ``CreateCaseFromReferral`` (US-16): an assigned referral becomes one case on the student's
  card, with its steps copied from the course's templates.
- ``SubmitStep`` (ST-09, BR-06): the case's student sends a step with its note and files.
- ``ApproveStep`` / ``ReturnStep`` (SV-07, US-07, BR-07): a supervisor in scope grades and
  approves the step, or returns it with a comment; never on their own work.
- ``CompleteCase`` (SV-08, US-16, BR-08): when every step is approved, the supervisor confirms
  the case; its referral is completed and its plan items done.
- ``TransferOpenCases`` (SV-09, BR-09): the patient's open cases move to another student's
  card; each step keeps the student who did it.

Every change is audited; notifications go out only after the transaction commits.
"""

from collections.abc import Sequence
from dataclasses import dataclass
from decimal import Decimal

from apps.core.application.dtos import Actor, NotificationTarget
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError
from apps.core.domain.i18n import _
from apps.diagnosis.application.dtos import PlanItemStatus
from apps.media.application.dtos import MediaOwner, OwnerKind
from apps.patients.application.dtos import AssignmentPurpose
from apps.workcards.domain import roles
from apps.workcards.domain.workflow import (
    Action,
    check_case_open,
    check_complete,
    check_media,
    check_order,
    check_xrays,
    transition,
)

from .dtos import CaseDetailDTO, CaseDTO, CaseStatus, StepDTO, WorkCardDTO
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AuditLogger,
    CaseRepository,
    Clock,
    DiagnosisFacade,
    MediaFacade,
    Notifier,
    PatientsFacade,
    ReferralsFacade,
    SetupFacade,
    StepRepository,
    UnitOfWork,
    WorkCardRepository,
)

WORK_CARD = "workcards.WorkCard"
CASE = "workcards.Case"
STEP = "workcards.StepRecord"
NOTE_MAX = 2000
COMMENT_MAX = 1000


def _require(actor: Actor, role: str) -> None:
    if actor.role != role:
        raise AccessDeniedError()


def _single_spaces(text: str | None) -> str:
    return " ".join((text or "").split())


def _check_length(text: str, field: str, limit: int) -> None:
    if len(text) > limit:
        raise DomainError(
            "text_too_long", _("The text is too long."), {"field": field, "limit": limit}
        )


def supervisors_covering(
    accounts: AccountsFacade, academics: AcademicsFacade, *, clinic_id: int, course_id: int | None
) -> list[int]:
    """The supervisors whose scope covers the clinic or the course (BR-07)."""
    found = []
    for user in accounts.users_with_role(roles.SUPERVISOR):
        if academics.supervisor_scope(user.id).covers(clinic_id=clinic_id, course_id=course_id):
            found.append(user.id)
    return found


def _notify_after_commit(
    uow: UnitOfWork,
    notifier: Notifier,
    recipient_ids: Sequence[int],
    event: str,
    target: NotificationTarget,
    params: dict,
) -> None:
    recipients = sorted(set(recipient_ids))
    if not recipients:
        return

    def send() -> None:
        notifier.notify(
            recipients,
            event,
            f"notifications.{event}.title",
            f"notifications.{event}.body",
            params,
            target,
        )

    uow.on_commit(send)


def _case_in_scope(
    cases: CaseRepository, academics: AcademicsFacade, actor: Actor, case_id: int
) -> CaseDTO:
    """A case of the supervisor's clinics or courses, locked; others are not found. Never the
    supervisor's own work (BR-07)."""
    case = cases.get(case_id, for_update=True)
    if case is None or not academics.supervisor_scope(actor.user_id).covers(
        clinic_id=case.clinic_id, course_id=case.course_id
    ):
        raise NotFoundError()
    if case.student_id == actor.user_id:
        raise AccessDeniedError("own_work", _("You cannot review your own work."))
    return case


def _step_in_scope(
    steps: StepRepository,
    cases: CaseRepository,
    academics: AcademicsFacade,
    actor: Actor,
    step_id: int,
) -> tuple[StepDTO, CaseDTO]:
    step = steps.get(step_id, for_update=True)
    if step is None:
        raise NotFoundError()
    case = _case_in_scope(cases, academics, actor, step.case_id)
    if step.student_id == actor.user_id:
        raise AccessDeniedError("own_work", _("You cannot review your own work."))
    return step, case


def _step_target(step: StepDTO, case: CaseDTO) -> tuple[NotificationTarget, dict]:
    params = {
        "step_id": step.id,
        "case_id": case.id,
        "patient_id": case.patient_id,
        "step_name_ar": step.name_ar,
        "step_name_en": step.name_en,
    }
    return NotificationTarget("case", case.id), params


# --- Work cards ---------------------------------------------------------------------------------


class CreateWorkCard:
    """One work card per enrollment, numbered in its term. Safe to call twice."""

    def __init__(
        self,
        cards: WorkCardRepository,
        academics: AcademicsFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cards = cards
        self._academics = academics
        self._audit = audit
        self._uow = uow

    def execute(self, enrollment_id: int) -> WorkCardDTO:
        existing = self._cards.get_for_enrollment(enrollment_id)
        if existing is not None:
            return existing
        with self._uow:
            enrollment = self._academics.get_enrollment(enrollment_id)
            card = self._cards.create(
                enrollment.id, enrollment.student_id, enrollment.course_id, enrollment.term_id
            )
            self._audit.log(
                AuditAction.CREATE,
                model=WORK_CARD,
                object_id=card.id,
                changes=diff(
                    {},
                    {
                        "enrollment_id": card.enrollment_id,
                        "student_id": card.student_id,
                        "course_id": card.course_id,
                        "card_no": card.card_no,
                    },
                ),
            )
            return card


# --- Cases ----------------------------------------------------------------------------------------


class CreateCaseFromReferral:
    """US-16: the referral assigned to a student becomes one case on the student's card for
    the course run in the receiving clinic. The patient, the tooth and the case type come from
    the referral's plan items; the steps from the course's templates for that case type. A
    referral that has a case gets the same case back."""

    def __init__(
        self,
        cards: WorkCardRepository,
        cases: CaseRepository,
        steps: StepRepository,
        referrals: ReferralsFacade,
        diagnosis: DiagnosisFacade,
        academics: AcademicsFacade,
        setup: SetupFacade,
        create_card: CreateWorkCard,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cards = cards
        self._cases = cases
        self._steps = steps
        self._referrals = referrals
        self._diagnosis = diagnosis
        self._academics = academics
        self._setup = setup
        self._create_card = create_card
        self._audit = audit
        self._uow = uow

    def execute(self, referral_id: int, student_id: int) -> CaseDTO:
        with self._uow:
            existing = self._cases.for_referral(referral_id)
            if existing is not None:
                return existing
            referral = self._referrals.get_referral(referral_id)
            items = self._diagnosis.get_plan_items(referral.plan_item_ids)
            if not items:
                raise DomainError("referral_without_plan", _("The referral has no plan item."))
            treatment = self._setup.get_treatment_type(items[0].treatment_type_id)
            case_type_id = treatment.case_type_id
            card = self._card_for(student_id, referral.to_clinic_id)
            teeth = items[0].teeth
            values = {
                "work_card_id": card.id,
                "case_type_id": case_type_id,
                "patient_id": referral.patient_id,
                "clinic_id": referral.to_clinic_id,
                "tooth": teeth[0] if teeth else None,
                "referral_id": referral.id,
                "exercise_no": self._cases.count_on_card(card.id, case_type_id) + 1,
                "status": CaseStatus.OPEN.value,
            }
            case = self._cases.create(values)
            templates = self._academics.step_templates(card.course_id, case_type_id)
            self._steps.create_from(case.id, sorted(templates, key=lambda t: t.order))
            self._audit.log(
                AuditAction.CREATE,
                model=CASE,
                object_id=case.id,
                changes=diff({}, {**values, "steps": len(templates)}),
            )
            return case

    def _card_for(self, student_id: int, clinic_id: int) -> WorkCardDTO:
        """The student's card of this term for a course run in the clinic (made now if the
        enrollment has none yet)."""
        for enrollment in self._academics.enrollments_of_student(student_id):
            course = self._academics.get_course(enrollment.course_id)
            if clinic_id in course.clinic_ids:
                return self._create_card.execute(enrollment.id)
        raise DomainError(
            "no_work_card",
            _("The student has no work card for a course of this clinic."),
            {"field": "student_id"},
        )


class TransferOpenCases:
    """SV-09, BR-09: the patient's open cases on the old student's cards move to the new
    student's card for the same course. Approved and submitted steps keep the student who did
    them; the new student does the rest."""

    def __init__(
        self,
        cards: WorkCardRepository,
        cases: CaseRepository,
        academics: AcademicsFacade,
        create_card: CreateWorkCard,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cards = cards
        self._cases = cases
        self._academics = academics
        self._create_card = create_card
        self._audit = audit
        self._uow = uow

    def execute(self, patient_id: int, from_student_id: int, to_student_id: int) -> list[CaseDTO]:
        with self._uow:
            moved = []
            for case in self._cases.open_for(patient_id, from_student_id):
                card = self._card_of(to_student_id, case)
                self._cases.update(case.id, {"work_card_id": card.id})
                self._audit.log(
                    AuditAction.TRANSFER,
                    model=CASE,
                    object_id=case.id,
                    changes=diff(
                        {"work_card_id": case.work_card_id, "student_id": from_student_id},
                        {"work_card_id": card.id, "student_id": to_student_id},
                    ),
                )
                moved.append(self._cases.get(case.id))
            return moved

    def _card_of(self, student_id: int, case: CaseDTO) -> WorkCardDTO:
        for enrollment in self._academics.enrollments_of_student(student_id):
            if enrollment.course_id == case.course_id:
                return self._create_card.execute(enrollment.id)
        raise DomainError(
            "no_work_card",
            _("The student is not enrolled in the course of the patient's open case."),
            {"field": "to_student_id", "case_id": case.id},
        )


@dataclass(frozen=True, slots=True)
class CompleteCaseCommand:
    case_id: int


class CompleteCase:
    """SV-08, US-16, BR-08: a supervisor in scope confirms an open case whose steps are all
    approved. The case is completed (it now counts on the card, BR-09), its referral completed,
    its plan items done and the case's treatment assignment ended. The student and the
    referring clinic's supervisors are told."""

    def __init__(
        self,
        cases: CaseRepository,
        steps: StepRepository,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        referrals: ReferralsFacade,
        diagnosis: DiagnosisFacade,
        patients: PatientsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cases = cases
        self._steps = steps
        self._academics = academics
        self._accounts = accounts
        self._referrals = referrals
        self._diagnosis = diagnosis
        self._patients = patients
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: CompleteCaseCommand) -> CaseDetailDTO:
        _require(actor, roles.SUPERVISOR)
        with self._uow:
            case = _case_in_scope(self._cases, self._academics, actor, command.case_id)
            check_case_open(case.status)
            steps = self._steps.of_case(case.id)
            check_complete((step.order, step.status) for step in steps)
            self._cases.update(
                case.id,
                {
                    "status": CaseStatus.COMPLETED.value,
                    "completed_by_id": actor.user_id,
                    "completed_at": self._clock.now(),
                },
            )
            recipients = [case.student_id]
            plan_item_ids: tuple[int, ...] = ()
            if case.referral_id is not None:
                referral = self._referrals.complete_referral(case.referral_id)
                plan_item_ids = tuple(referral.plan_item_ids)
                if plan_item_ids:
                    self._diagnosis.mark_plan_items(plan_item_ids, PlanItemStatus.DONE)
                recipients += supervisors_covering(
                    self._accounts,
                    self._academics,
                    clinic_id=referral.from_clinic_id,
                    course_id=None,
                )
            self._patients.end_assignments(
                case.patient_id,
                student_id=case.student_id,
                purpose=AssignmentPurpose.TREATMENT,
                case_id=case.id,
            )
            self._audit.log(
                AuditAction.UPDATE,
                model=CASE,
                object_id=case.id,
                changes=diff(
                    {"status": case.status.value},
                    {
                        "status": CaseStatus.COMPLETED.value,
                        "completed_by_id": actor.user_id,
                        "referral_id": case.referral_id,
                        "plan_item_ids": list(plan_item_ids) or None,
                    },
                ),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow,
                self._notifier,
                recipients,
                "case_completed",
                NotificationTarget("case", case.id),
                {"case_id": case.id, "patient_id": case.patient_id},
            )
            return CaseDetailDTO(self._cases.get(case.id), tuple(self._steps.of_case(case.id)))


# --- Steps ----------------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class SubmitStepCommand:
    step_id: int
    note: str = ""
    media_ids: tuple[int, ...] = ()


class SubmitStep:
    """ST-09, US-06: the case's student marks a step done with a note and the ids of the
    photos or X-rays POST /media/ gave. The earlier steps are approved first unless the course
    allows any order (BR-06); a template that asks for a photo or X-ray gets one. The first
    step submitted puts the referral in treatment; the supervisors in scope are told."""

    def __init__(
        self,
        cases: CaseRepository,
        steps: StepRepository,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        media: MediaFacade,
        referrals: ReferralsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cases = cases
        self._steps = steps
        self._academics = academics
        self._accounts = accounts
        self._media = media
        self._referrals = referrals
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SubmitStepCommand) -> StepDTO:
        _require(actor, roles.STUDENT)
        note = (command.note or "").strip()
        _check_length(note, "note", NOTE_MAX)
        media_ids = tuple(dict.fromkeys(command.media_ids))
        with self._uow:
            step = self._steps.get(command.step_id, for_update=True)
            case = self._cases.get(step.case_id, for_update=True) if step else None
            if step is None or case is None or case.student_id != actor.user_id:
                raise NotFoundError()  # not the student's case (scope)
            check_case_open(case.status)
            status = transition(Action.SUBMIT, step.status)
            others = self._steps.of_case(case.id)
            check_order(
                step.order,
                ((s.order, s.status) for s in others if s.id != step.id),
                any_order=self._academics.get_course(case.course_id).any_step_order,
            )
            owner = MediaOwner(OwnerKind.STEP, step.id, case.patient_id)
            if media_ids:
                self._media.attach(media_ids, owner, by_user_id=actor.user_id)
            kinds = [str(m.kind) for m in self._media.media_of(owner)]
            check_media(kinds, photo_required=step.photo_required, xray_required=step.xray_required)
            first_submit = step.submitted_at is None and not any(
                s.submitted_at is not None for s in others
            )
            if case.referral_id is not None and first_submit:
                self._referrals.mark_in_treatment(case.referral_id)
            self._steps.update(
                step.id,
                {
                    "status": status.value,
                    "student_id": actor.user_id,
                    "note": note,
                    "submitted_at": self._clock.now(),
                },
            )
            self._audit.log(
                AuditAction.SUBMIT,
                model=STEP,
                object_id=step.id,
                changes=diff(
                    {"status": step.status.value},
                    {"status": status.value, "media_ids": list(media_ids) or None},
                ),
                user_id=actor.user_id,
            )
            target, params = _step_target(step, case)
            _notify_after_commit(
                self._uow,
                self._notifier,
                [
                    pk
                    for pk in supervisors_covering(
                        self._accounts,
                        self._academics,
                        clinic_id=case.clinic_id,
                        course_id=case.course_id,
                    )
                    if pk != actor.user_id
                ],
                "step_submitted",
                target,
                params,
            )
            return self._steps.get(step.id)


@dataclass(frozen=True, slots=True)
class ApproveStepCommand:
    step_id: int
    grade_value: Decimal | None = None
    grade_code: str | None = None
    comment: str = ""


class ApproveStep:
    """SV-07, US-07, BR-07: a supervisor whose scope covers the case's clinic or course grades
    a submitted step by the grading scheme of its template and approves it; never their own
    work. The step is locked from now on; the student is told."""

    def __init__(
        self,
        cases: CaseRepository,
        steps: StepRepository,
        academics: AcademicsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cases = cases
        self._steps = steps
        self._academics = academics
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: ApproveStepCommand) -> StepDTO:
        _require(actor, roles.SUPERVISOR)
        comment = _single_spaces(command.comment)
        _check_length(comment, "comment", COMMENT_MAX)
        code = (command.grade_code or "").strip() or None
        with self._uow:
            step, case = _step_in_scope(
                self._steps, self._cases, self._academics, actor, command.step_id
            )
            status = transition(Action.APPROVE, step.status)
            if step.grading_scheme_id is not None:
                try:
                    self._academics.validate_grade(
                        step.grading_scheme_id, value=command.grade_value, code=code
                    )
                except DomainError as error:
                    raise DomainError(
                        error.code, error.message, {**error.details, "field": "grade"}
                    ) from None
            self._steps.update(
                step.id,
                {
                    "status": status.value,
                    "supervisor_id": actor.user_id,
                    "grade_value": command.grade_value if code is None else None,
                    "grade_code": code or "",
                    "comment": comment,
                    "approved_at": self._clock.now(),
                },
            )
            self._audit.log(
                AuditAction.APPROVE,
                model=STEP,
                object_id=step.id,
                changes=diff(
                    {"status": step.status.value},
                    {
                        "status": status.value,
                        "grade_value": str(command.grade_value)
                        if command.grade_value is not None and code is None
                        else None,
                        "grade_code": code,
                    },
                ),
                user_id=actor.user_id,
            )
            target, params = _step_target(step, case)
            _notify_after_commit(
                self._uow,
                self._notifier,
                [step.student_id or case.student_id],
                "step_approved",
                target,
                params,
            )
            return self._steps.get(step.id)


@dataclass(frozen=True, slots=True)
class ReturnStepCommand:
    step_id: int
    comment: str = ""


class ReturnStep:
    """SV-07, US-07: a supervisor in scope sends a submitted step back with a comment; the
    student fixes it and submits again."""

    def __init__(
        self,
        cases: CaseRepository,
        steps: StepRepository,
        academics: AcademicsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cases = cases
        self._steps = steps
        self._academics = academics
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: ReturnStepCommand) -> StepDTO:
        _require(actor, roles.SUPERVISOR)
        comment = _single_spaces(command.comment)
        with self._uow:
            step, case = _step_in_scope(
                self._steps, self._cases, self._academics, actor, command.step_id
            )
            status = transition(Action.RETURN, step.status)
            if not comment:
                raise DomainError(
                    "comment_required",
                    _("Write what the student should fix."),
                    {"field": "comment"},
                )
            _check_length(comment, "comment", COMMENT_MAX)
            self._steps.update(
                step.id,
                {
                    "status": status.value,
                    "supervisor_id": actor.user_id,
                    "comment": comment,
                    "returned_at": self._clock.now(),
                },
            )
            self._audit.log(
                AuditAction.RETURN,
                model=STEP,
                object_id=step.id,
                changes=diff(
                    {"status": step.status.value}, {"status": status.value, "comment": comment}
                ),
                user_id=actor.user_id,
            )
            target, params = _step_target(step, case)
            _notify_after_commit(
                self._uow,
                self._notifier,
                [step.student_id or case.student_id],
                "step_returned",
                target,
                {**params, "comment": comment},
            )
            return self._steps.get(step.id)


@dataclass(frozen=True, slots=True)
class AddStepXraysCommand:
    step_id: int
    media_ids: Sequence[int]


class AddStepXrays:
    """SV-16: a supervisor in scope adds X-rays, for example from the sensor image list, to a
    submitted step they review. The student's files stay; adding one again changes nothing."""

    def __init__(
        self,
        cases: CaseRepository,
        steps: StepRepository,
        academics: AcademicsFacade,
        media: MediaFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._cases = cases
        self._steps = steps
        self._academics = academics
        self._media = media
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: AddStepXraysCommand) -> StepDTO:
        _require(actor, roles.SUPERVISOR)
        with self._uow:
            step, case = _step_in_scope(
                self._steps, self._cases, self._academics, actor, command.step_id
            )
            transition(Action.ADD_XRAY, step.status)
            owner = MediaOwner(OwnerKind.STEP, step.id, case.patient_id)
            before = [m.id for m in self._media.media_of(owner)]
            new = [pk for pk in dict.fromkeys(command.media_ids) if pk not in before]
            if not new:
                return step
            check_xrays(str(m.kind) for m in self._media.get_media(new))
            self._media.attach(new, owner, by_user_id=actor.user_id)
            self._audit.log(
                AuditAction.UPDATE,
                model=STEP,
                object_id=step.id,
                changes=diff({"media_ids": before}, {"media_ids": [*before, *new]}),
                user_id=actor.user_id,
            )
            return self._steps.get(step.id)
