"""Referrals use cases: one class per use case, built in ``container.py`` (design section 5).

- ``CreateReferral`` (SV-05, US-14, BR-04): a supervisor of the diagnosis' clinic sends plan
  items of an approved diagnosis to a treatment clinic of their department.
- ``AcceptReferral`` / ``RejectReferral`` (SV-06, BR-07): a supervisor of the receiving clinic
  takes the referral or sends it back with a reason (its plan items are planned again).
- ``AssignReferral`` (SV-06, US-15, BR-05): an eligible student gets the patient: a case opens
  on their work card and they may treat the patient.
- ``StartTreatment`` / ``CompleteReferral``: the case flow moves the referral on (the first
  step submitted, the case completed); workcards calls them through the facade.

Every change is audited; notifications go out only after the transaction commits.
"""

from collections.abc import Sequence
from dataclasses import dataclass

from apps.core.application.dtos import Actor, NotificationTarget
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.core.domain.i18n import _
from apps.diagnosis.application.dtos import PlanItemStatus
from apps.patients.application.dtos import AssignmentPurpose
from apps.referrals.domain import roles
from apps.referrals.domain.workflow import Action, check_department, check_reason, transition
from apps.setup.application.dtos import ClinicType

from .dtos import ReferralDTO, ReferralStatus
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AuditLogger,
    Clock,
    DiagnosisFacade,
    Notifier,
    PatientsFacade,
    ReferralRepository,
    SetupFacade,
    UnitOfWork,
    WorkcardsFacade,
)

REFERRAL = "referrals.Referral"
PROCEDURE_MAX = 200
NOTE_MAX = 1000
REASON_MAX = 1000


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


def supervisors_of_clinic(
    accounts: AccountsFacade, academics: AcademicsFacade, clinic_id: int
) -> list[int]:
    """The supervisors who work in the clinic (``supervisor_clinic_ids``)."""
    return [
        user.id
        for user in accounts.users_with_role(roles.SUPERVISOR)
        if clinic_id in academics.supervisor_clinic_ids(user.id)
    ]


def _notify_after_commit(
    uow: UnitOfWork,
    notifier: Notifier,
    recipient_ids: Sequence[int],
    event: str,
    referral: ReferralDTO,
    extra: dict | None = None,
) -> None:
    recipients = sorted(set(recipient_ids))
    if not recipients:
        return
    params = {
        "referral_id": referral.id,
        "patient_id": referral.patient_id,
        "from_clinic_id": referral.from_clinic_id,
        "to_clinic_id": referral.to_clinic_id,
        **(extra or {}),
    }

    def send() -> None:
        notifier.notify(
            recipients,
            event,
            f"notifications.{event}.title",
            f"notifications.{event}.body",
            params,
            NotificationTarget("referral", referral.id),
        )

    uow.on_commit(send)


def _received(
    referrals: ReferralRepository, academics: AcademicsFacade, actor: Actor, referral_id: int
) -> ReferralDTO:
    """A referral sent to one of the supervisor's clinics, locked; others are not found
    (BR-07)."""
    referral = referrals.get(referral_id, for_update=True)
    if referral is None or referral.to_clinic_id not in academics.supervisor_clinic_ids(
        actor.user_id
    ):
        raise NotFoundError()
    return referral


# --- Create ------------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class CreateReferralCommand:
    diagnosis_id: int
    plan_item_ids: tuple[int, ...]
    to_clinic_id: int
    procedure: str = ""
    note: str = ""


class CreateReferral:
    """SV-05, US-14, BR-04: a supervisor of the clinic where the diagnosis was made refers
    plan items of the approved diagnosis to a treatment clinic of the items' department. Each
    item may be in one open referral only; the items become referred and the receiving
    clinic's supervisors are told at once."""

    def __init__(
        self,
        referrals: ReferralRepository,
        diagnosis: DiagnosisFacade,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._referrals = referrals
        self._diagnosis = diagnosis
        self._setup = setup
        self._academics = academics
        self._accounts = accounts
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: CreateReferralCommand) -> ReferralDTO:
        _require(actor, roles.SUPERVISOR)
        procedure = _single_spaces(command.procedure)
        note = (command.note or "").strip()
        _check_length(procedure, "procedure", PROCEDURE_MAX)
        _check_length(note, "note", NOTE_MAX)
        item_ids = tuple(dict.fromkeys(command.plan_item_ids))
        if not item_ids:
            raise DomainError(
                "plan_items_required",
                _("Choose the plan items to refer."),
                {"field": "plan_item_ids"},
            )
        with self._uow:
            diagnosis = self._diagnosis.get_diagnosis_summary(command.diagnosis_id)
            from_clinics = self._academics.supervisor_clinic_ids(actor.user_id)
            if diagnosis.clinic_id not in from_clinics:
                raise NotFoundError()  # not a diagnosis of the supervisor's clinics
            approved = {item.id: item for item in self._diagnosis.approved_plan_items(diagnosis.id)}
            outside = [pk for pk in item_ids if pk not in approved]
            if outside:
                raise DomainError(
                    "plan_item_not_in_diagnosis",
                    _("These plan items are not in this diagnosis."),
                    {"field": "plan_item_ids", "plan_item_ids": outside},
                )
            items = [approved[pk] for pk in item_ids]
            self._check_free(items)
            clinic = self._target(command.to_clinic_id)
            check_department(clinic.department_id, (item.department_id for item in items))
            now = self._clock.now()
            values = {
                "patient_id": diagnosis.patient_id,
                "diagnosis_id": diagnosis.id,
                "from_clinic_id": diagnosis.clinic_id,
                "to_clinic_id": clinic.id,
                "referred_by_id": actor.user_id,
                "procedure": procedure,
                "note": note,
                "status": ReferralStatus.SENT.value,
                "sent_at": now,
            }
            referral = self._referrals.create(values, item_ids)
            self._diagnosis.mark_plan_items(item_ids, PlanItemStatus.REFERRED)
            self._audit.log(
                AuditAction.CREATE,
                model=REFERRAL,
                object_id=referral.id,
                changes=diff(
                    {}, {**values, "sent_at": now.isoformat(), "plan_item_ids": list(item_ids)}
                ),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow,
                self._notifier,
                [
                    pk
                    for pk in supervisors_of_clinic(self._accounts, self._academics, clinic.id)
                    if pk != actor.user_id
                ],
                "referral_received",
                referral,
            )
            return referral

    def _check_free(self, items) -> None:
        """BR-04: every item is planned and in no open referral."""
        for item in items:
            held = self._referrals.open_referral_of(item.id)
            if held is not None or item.status == PlanItemStatus.REFERRED:
                raise ConflictError(
                    "plan_item_in_open_referral",
                    _("A plan item is already in an open referral."),
                    {
                        "field": "plan_item_ids",
                        "plan_item_id": item.id,
                        "referral_id": held.id if held else None,
                    },
                )
            if item.status != PlanItemStatus.PLANNED:
                raise ConflictError(
                    "plan_item_status",
                    _("Only a planned item can be referred."),
                    {"field": "plan_item_ids", "plan_item_id": item.id, "status": item.status},
                )

    def _target(self, clinic_id: int):
        try:
            clinic = self._setup.get_clinic(clinic_id)
        except NotFoundError:
            raise DomainError(
                "clinic_not_found", _("Choose a clinic that exists."), {"field": "to_clinic_id"}
            ) from None
        if clinic.type != ClinicType.TREATMENT:
            raise DomainError(
                "clinic_not_treatment",
                _("Patients are referred to a treatment clinic."),
                {"field": "to_clinic_id"},
            )
        return clinic


# --- Accept, reject ---------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class AcceptReferralCommand:
    referral_id: int


class AcceptReferral:
    """SV-06: a supervisor of the receiving clinic takes the referral; the referrer is told."""

    def __init__(
        self,
        referrals: ReferralRepository,
        academics: AcademicsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._referrals = referrals
        self._academics = academics
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: AcceptReferralCommand) -> ReferralDTO:
        _require(actor, roles.SUPERVISOR)
        with self._uow:
            referral = _received(self._referrals, self._academics, actor, command.referral_id)
            status = transition(Action.ACCEPT, referral.status)
            updated = self._referrals.update(
                referral.id,
                {
                    "status": status.value,
                    "accepted_by_id": actor.user_id,
                    "accepted_at": self._clock.now(),
                },
            )
            self._audit.log(
                AuditAction.APPROVE,
                model=REFERRAL,
                object_id=referral.id,
                changes=diff({"status": referral.status.value}, {"status": status.value}),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow,
                self._notifier,
                [referral.referred_by_id],
                "referral_accepted",
                updated,
            )
            return updated


@dataclass(frozen=True, slots=True)
class RejectReferralCommand:
    referral_id: int
    reason: str = ""


class RejectReferral:
    """SV-06: a supervisor of the receiving clinic sends the referral back with a reason; its
    plan items are planned again (they may be referred anew) and the referrer is told."""

    def __init__(
        self,
        referrals: ReferralRepository,
        academics: AcademicsFacade,
        diagnosis: DiagnosisFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._referrals = referrals
        self._academics = academics
        self._diagnosis = diagnosis
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: RejectReferralCommand) -> ReferralDTO:
        _require(actor, roles.SUPERVISOR)
        reason = _single_spaces(command.reason)
        with self._uow:
            referral = _received(self._referrals, self._academics, actor, command.referral_id)
            status = transition(Action.REJECT, referral.status)
            check_reason(reason)
            _check_length(reason, "reason", REASON_MAX)
            updated = self._referrals.update(
                referral.id,
                {
                    "status": status.value,
                    "reject_reason": reason,
                    "rejected_at": self._clock.now(),
                },
            )
            if referral.plan_item_ids:
                self._diagnosis.mark_plan_items(referral.plan_item_ids, PlanItemStatus.PLANNED)
            self._audit.log(
                AuditAction.REJECT,
                model=REFERRAL,
                object_id=referral.id,
                changes=diff(
                    {"status": referral.status.value}, {"status": status.value, "reason": reason}
                ),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow,
                self._notifier,
                [referral.referred_by_id],
                "referral_rejected",
                updated,
                {"reason": reason},
            )
            return updated


# --- Assign -----------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class AssignReferralCommand:
    referral_id: int
    student_id: int


@dataclass(frozen=True, slots=True)
class AssignedReferralDTO:
    referral: ReferralDTO
    case_id: int


class AssignReferral:
    """SV-06, US-15, BR-05: a supervisor of the receiving clinic gives the accepted referral to
    a student enrolled this term in a course run in that clinic. The case opens on the
    student's work card (patient, tooth and case type filled in, steps from the templates), the
    student may treat the patient, and the student is told."""

    def __init__(
        self,
        referrals: ReferralRepository,
        academics: AcademicsFacade,
        workcards: WorkcardsFacade,
        patients: PatientsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._referrals = referrals
        self._academics = academics
        self._workcards = workcards
        self._patients = patients
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: AssignReferralCommand) -> AssignedReferralDTO:
        _require(actor, roles.SUPERVISOR)
        with self._uow:
            referral = _received(self._referrals, self._academics, actor, command.referral_id)
            status = transition(Action.ASSIGN, referral.status)
            eligible = {
                s.student_id for s in self._academics.eligible_students(referral.to_clinic_id)
            }
            if command.student_id not in eligible:
                raise DomainError(
                    "student_not_eligible",
                    _("The student is not enrolled this term in a course of this clinic."),
                    {"field": "student_id"},
                )
            updated = self._referrals.update(
                referral.id,
                {
                    "status": status.value,
                    "assigned_student_id": command.student_id,
                    "assigned_at": self._clock.now(),
                },
            )
            case = self._workcards.create_case_from_referral(referral.id, command.student_id)
            self._patients.ensure_assignment(
                referral.patient_id,
                command.student_id,
                AssignmentPurpose.TREATMENT,
                case_id=case.id,
            )
            self._audit.log(
                AuditAction.ASSIGN,
                model=REFERRAL,
                object_id=referral.id,
                changes=diff(
                    {"status": referral.status.value},
                    {
                        "status": status.value,
                        "assigned_student_id": command.student_id,
                        "case_id": case.id,
                    },
                ),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow,
                self._notifier,
                [command.student_id],
                "referral_assigned",
                updated,
                {"case_id": case.id},
            )
            return AssignedReferralDTO(updated, case.id)


# --- Moved on by the case flow ------------------------------------------------------------------


class StartTreatment:
    """assigned → in treatment when the first step of the referral's case is submitted. A
    referral already in treatment is returned unchanged."""

    def __init__(self, referrals: ReferralRepository, audit: AuditLogger, uow: UnitOfWork) -> None:
        self._referrals = referrals
        self._audit = audit
        self._uow = uow

    def execute(self, referral_id: int) -> ReferralDTO:
        with self._uow:
            referral = self._referrals.get(referral_id, for_update=True)
            if referral is None:
                raise NotFoundError()
            if referral.status == ReferralStatus.IN_TREATMENT:
                return referral
            status = transition(Action.START, referral.status)
            updated = self._referrals.update(referral.id, {"status": status.value})
            self._audit.log(
                AuditAction.UPDATE,
                model=REFERRAL,
                object_id=referral.id,
                changes=diff({"status": referral.status.value}, {"status": status.value}),
            )
            return updated


class CompleteReferral:
    """BR-08: the referral's case is completed (``CompleteCase``, which also marks the plan
    items done and tells the referring clinic). Frees its plan items for BR-04."""

    def __init__(
        self, referrals: ReferralRepository, clock: Clock, audit: AuditLogger, uow: UnitOfWork
    ) -> None:
        self._referrals = referrals
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, referral_id: int) -> ReferralDTO:
        with self._uow:
            referral = self._referrals.get(referral_id, for_update=True)
            if referral is None:
                raise NotFoundError()
            status = transition(Action.COMPLETE, referral.status)
            updated = self._referrals.update(
                referral.id, {"status": status.value, "completed_at": self._clock.now()}
            )
            self._audit.log(
                AuditAction.UPDATE,
                model=REFERRAL,
                object_id=referral.id,
                changes=diff({"status": referral.status.value}, {"status": status.value}),
            )
            return updated
