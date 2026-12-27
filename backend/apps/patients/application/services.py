"""Patients use cases: one class per use case, built in ``container.py`` (design section 5).

- ``RegisterPatient`` and ``EditPatientDetails`` (DB-08, DB-11): reception and the system
  administrator. A national ID already registered blocks saving (``duplicate_national_id``);
  the same name and phone gives a warning (``possible_duplicate``) the user confirms.
- ``SendToDiagnosisQueue`` (DB-09): one waiting entry per patient, in a diagnosis clinic.
- ``AssignFromQueue`` (SV-03, US-10): a supervisor of that diagnosis clinic gives a waiting
  patient to a student enrolled this term in a course run there.
- ``CancelQueueEntry`` (DB-20): reception, or a supervisor of that clinic, takes a waiting
  patient who left out of the queue, with a reason. The patient can then be sent again.
- ``TransferPatient`` (SV-09, BR-03, BR-09): a supervisor moves a patient and their open cases
  to another student, with a reason.

Every change is audited; the patient's details also keep a full history (DB-11). The student
given a patient (assign, transfer) is notified after the transaction commits (SYS-03).
"""

from collections.abc import Mapping
from dataclasses import asdict, dataclass
from typing import Any

from apps.core.application.dtos import Actor, NotificationTarget
from apps.core.domain.audit import diff
from apps.core.domain.errors import ConflictError, DomainError, NotFoundError
from apps.core.domain.i18n import _
from apps.patients.domain import roles
from apps.patients.domain.errors import (
    CancelWaitingRefusedError,
    DuplicateNationalIdError,
    InvalidDetailError,
    PossibleDuplicateError,
    ReceptionRequiredError,
    SupervisorRequiredError,
)
from apps.patients.domain.patient import (
    PatientDetails,
    clean_details,
    normalize_name,
    normalize_phone,
    single_spaces,
)
from apps.setup.application.dtos import ClinicType

from .dtos import (
    AssignmentDTO,
    AssignmentPurpose,
    PatientDTO,
    QueueEntryDTO,
    QueueStatus,
    TransferDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AssignmentRepository,
    AuditLogger,
    Clock,
    DiagnosisFacade,
    DiagnosisQueueRepository,
    FileNumberGenerator,
    Notifier,
    PatientRepository,
    SetupFacade,
    TransferRepository,
    UnitOfWork,
    WorkcardsFacade,
)
from .queries import ResolveScope

PATIENT = "patients.Patient"
QUEUE_ENTRY = "patients.DiagnosisQueueEntry"
ASSIGNMENT = "patients.PatientAssignment"
TRANSFER = "patients.PatientTransfer"
REASON_MAX = 500


def _require_front_desk(actor: Actor) -> None:
    if actor.role not in roles.FRONT_DESK:
        raise ReceptionRequiredError()


def _require_supervisor(actor: Actor) -> None:
    if actor.role != roles.SUPERVISOR:
        raise SupervisorRequiredError()


def _clean_reason(text: str, missing: str) -> str:
    """The reason, tidied; ``missing`` is the message when there is none."""
    reason = single_spaces(text)
    if not reason:
        raise InvalidDetailError("reason_required", missing, "reason")
    if len(reason) > REASON_MAX:
        raise InvalidDetailError("reason_too_long", _("The reason is too long."), "reason")
    return reason


def _plain(values: Mapping[str, Any]) -> dict[str, Any]:
    return {k: (v.value if hasattr(v, "value") else v) for k, v in values.items()}


def _stored_values(details: PatientDetails) -> dict[str, Any]:
    values = _plain(asdict(details))
    values["name_normalized"] = normalize_name(details.full_name)
    values["phone_normalized"] = normalize_phone(details.phone)
    return values


def _check_duplicates(
    patients: PatientRepository,
    details: PatientDetails,
    *,
    confirmed: bool,
    exclude_id: int | None = None,
) -> None:
    if details.national_id is not None:
        holder = patients.with_national_id(details.national_id, exclude_id=exclude_id)
        if holder is not None:
            raise DuplicateNationalIdError(holder.file_no)
    phone = normalize_phone(details.phone)
    if confirmed or not phone:
        return
    matches = patients.same_name_and_phone(
        normalize_name(details.full_name), phone, exclude_id=exclude_id
    )
    if matches:
        raise PossibleDuplicateError([m.file_no for m in matches])


# --- Registration and details -----------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class RegisterPatientCommand:
    details: PatientDetails
    confirm_duplicate: bool = False


class RegisterPatient:
    """US-09: register a patient once, with a generated file number."""

    def __init__(
        self,
        patients: PatientRepository,
        numbers: FileNumberGenerator,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._patients = patients
        self._numbers = numbers
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: RegisterPatientCommand) -> PatientDTO:
        _require_front_desk(actor)
        details = clean_details(command.details, today=self._clock.today())
        with self._uow:
            _check_duplicates(self._patients, details, confirmed=command.confirm_duplicate)
            file_no = self._numbers.next_file_no(self._clock.today().year)
            values = {"file_no": file_no, **_stored_values(details)}
            patient = self._patients.create(values)
            self._audit.log(
                "create",
                model=PATIENT,
                object_id=patient.id,
                changes=diff({}, _public(values)),
                user_id=actor.user_id,
            )
        return patient


@dataclass(frozen=True, slots=True)
class EditPatientDetailsCommand:
    patient_id: int
    details: PatientDetails
    confirm_duplicate: bool = False


class EditPatientDetails:
    """DB-11: change a patient's personal details. The history keeps every version."""

    def __init__(
        self, patients: PatientRepository, clock: Clock, audit: AuditLogger, uow: UnitOfWork
    ) -> None:
        self._patients = patients
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: EditPatientDetailsCommand) -> PatientDTO:
        _require_front_desk(actor)
        details = clean_details(command.details, today=self._clock.today())
        with self._uow:
            before = self._patients.get(command.patient_id)
            if before is None:
                raise NotFoundError()
            old = _details_of(before)
            changed_identity = (normalize_name(old.full_name), normalize_phone(old.phone)) != (
                normalize_name(details.full_name),
                normalize_phone(details.phone),
            )
            _check_duplicates(
                self._patients,
                details,
                # Only a change of name or phone can create a new name-and-phone match.
                confirmed=command.confirm_duplicate or not changed_identity,
                exclude_id=before.id,
            )
            changes = diff(_public(_stored_values(old)), _public(_stored_values(details)))
            if not changes:
                return before
            patient = self._patients.update(before.id, _stored_values(details))
            self._audit.log(
                "update",
                model=PATIENT,
                object_id=patient.id,
                changes=changes,
                user_id=actor.user_id,
            )
        return patient


def _details_of(patient: PatientDTO) -> PatientDetails:
    return PatientDetails(
        full_name=patient.full_name,
        sex=patient.sex,
        date_of_birth=patient.date_of_birth,
        national_id=patient.national_id,
        phone=patient.phone,
        job=patient.job,
        address=patient.address,
    )


def _public(values: Mapping[str, Any]) -> dict[str, Any]:
    """The values worth auditing (the normalized copies are left out)."""
    return {k: v for k, v in values.items() if not k.endswith("_normalized")}


# --- Diagnosis queue --------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class SendToQueueCommand:
    patient_id: int
    clinic_id: int


class SendToDiagnosisQueue:
    """DB-09: put a registered patient in a diagnosis clinic's waiting queue."""

    def __init__(
        self,
        patients: PatientRepository,
        queue: DiagnosisQueueRepository,
        setup: SetupFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._patients = patients
        self._queue = queue
        self._setup = setup
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SendToQueueCommand) -> QueueEntryDTO:
        _require_front_desk(actor)
        clinic = self._setup.get_clinic(command.clinic_id)
        if clinic.type != ClinicType.DIAGNOSIS:  # the clinic type, never a name
            raise DomainError(
                "not_a_diagnosis_clinic",
                _("Patients can be sent only to a diagnosis clinic."),
                {"field": "clinic_id"},
            )
        with self._uow:
            if self._patients.get(command.patient_id) is None:
                raise NotFoundError()
            waiting = self._queue.waiting_entry(command.patient_id)
            if waiting is not None:
                raise ConflictError(
                    "already_waiting",
                    _("The patient is already waiting in a diagnosis queue."),
                    {"entry_id": waiting.id, "clinic_id": waiting.clinic_id},
                )
            entry = self._queue.create(command.patient_id, clinic.id, self._clock.now())
            self._audit.log(
                "send_to_queue",
                model=QUEUE_ENTRY,
                object_id=entry.id,
                changes=diff({}, {"patient_id": entry.patient.id, "clinic_id": clinic.id}),
                user_id=actor.user_id,
            )
        return entry


@dataclass(frozen=True, slots=True)
class AssignFromQueueCommand:
    entry_id: int
    student_id: int


def _ensure_assignment(
    assignments: AssignmentRepository,
    patient_id: int,
    student_id: int,
    purpose: AssignmentPurpose,
    case_id: int | None,
    clock: Clock,
) -> tuple[AssignmentDTO, bool]:
    """The active assignment with these values, created when missing; and whether it is new."""
    found = assignments.active(
        patient_id, student_id=student_id, purpose=purpose, case_id=case_id, any_case=False
    )
    if found:
        return found[0], False
    return assignments.create(patient_id, student_id, purpose, case_id, clock.now()), True


def _require_student(accounts: AccountsFacade, student_id: int) -> None:
    if not accounts.has_role(student_id, roles.STUDENT):
        raise DomainError("not_a_student", _("Choose an active student."), {"field": "student_id"})


def _notify_student_after_commit(
    uow: UnitOfWork, notifier: Notifier, student_id: int, event: str, patient_id: int
) -> None:
    """SYS-03: tell the student a patient is now theirs, once the change is committed."""

    def send() -> None:
        notifier.notify(
            [student_id],
            event,
            f"notifications.{event}.title",
            f"notifications.{event}.body",
            {"patient_id": patient_id},
            NotificationTarget("patient", patient_id),
        )

    uow.on_commit(send)


class AssignFromQueue:
    """SV-03, US-10: give a waiting patient to a student for diagnosis. The supervisor works in
    that diagnosis clinic; the student is enrolled this term in a course run there (BR-05)."""

    def __init__(
        self,
        queue: DiagnosisQueueRepository,
        assignments: AssignmentRepository,
        scopes: ResolveScope,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
        notifier: Notifier,
    ) -> None:
        self._queue = queue
        self._assignments = assignments
        self._scopes = scopes
        self._academics = academics
        self._accounts = accounts
        self._clock = clock
        self._audit = audit
        self._uow = uow
        self._notifier = notifier

    def execute(self, actor: Actor, command: AssignFromQueueCommand) -> QueueEntryDTO:
        _require_supervisor(actor)
        with self._uow:
            entry = self._queue.get(command.entry_id, for_update=True)
            if entry is None or not self._scopes.covers_clinic(actor, entry.clinic_id):
                raise NotFoundError()
            if entry.status != QueueStatus.WAITING:
                raise ConflictError(
                    "queue_entry_not_waiting", _("This patient is no longer waiting.")
                )
            _require_student(self._accounts, command.student_id)
            courses = {c.id for c in self._academics.courses_in_clinic(entry.clinic_id)}
            enrolled = any(
                e.course_id in courses
                for e in self._academics.enrollments_of_student(command.student_id)
            )
            if not enrolled:
                raise DomainError(
                    "student_not_in_clinic",
                    _("The student is not enrolled this term in a course of this clinic."),
                    {"field": "student_id"},
                )
            now = self._clock.now()
            entry = self._queue.mark_assigned(entry.id, command.student_id, actor.user_id, now)
            assignment, _new = _ensure_assignment(
                self._assignments,
                entry.patient.id,
                command.student_id,
                AssignmentPurpose.DIAGNOSIS,
                None,
                self._clock,
            )
            self._audit.log(
                "assign",
                model=QUEUE_ENTRY,
                object_id=entry.id,
                changes=diff(
                    {"status": QueueStatus.WAITING.value},
                    {
                        "status": entry.status.value,
                        "assigned_student_id": command.student_id,
                        "assignment_id": assignment.id,
                    },
                ),
                user_id=actor.user_id,
            )
            _notify_student_after_commit(
                self._uow, self._notifier, command.student_id, "patient_assigned", entry.patient.id
            )
        return entry


@dataclass(frozen=True, slots=True)
class CancelQueueEntryCommand:
    entry_id: int
    reason: str


class CancelQueueEntry:
    """DB-20: take a waiting patient who left out of the queue, with a reason. Reception in every
    clinic; a supervisor in their own diagnosis clinics. A patient already given to a student is
    not waiting: that is a transfer."""

    def __init__(
        self,
        queue: DiagnosisQueueRepository,
        scopes: ResolveScope,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._queue = queue
        self._scopes = scopes
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: CancelQueueEntryCommand) -> QueueEntryDTO:
        if actor.role not in roles.CANCEL_WAITING:
            raise CancelWaitingRefusedError()
        reason = _clean_reason(command.reason, _("Enter the reason for the cancellation."))
        with self._uow:
            entry = self._queue.get(command.entry_id, for_update=True)
            if entry is None or not (
                actor.role in roles.FRONT_DESK or self._scopes.covers_clinic(actor, entry.clinic_id)
            ):
                raise NotFoundError()
            if entry.status != QueueStatus.WAITING:
                raise ConflictError(
                    "queue_entry_not_waiting", _("This patient is no longer waiting.")
                )
            entry = self._queue.mark_cancelled(entry.id, reason, actor.user_id, self._clock.now())
            self._audit.log(
                "cancel",
                model=QUEUE_ENTRY,
                object_id=entry.id,
                changes=diff(
                    {"status": QueueStatus.WAITING.value, "cancel_reason": None},
                    {"status": entry.status.value, "cancel_reason": reason},
                ),
                user_id=actor.user_id,
            )
        return entry


# --- Transfer ---------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class TransferPatientCommand:
    patient_id: int
    to_student_id: int
    reason: str
    from_student_id: int | None = None  # needed only when several students have the patient


class TransferPatient:
    """SV-09, US-17: move a patient, their open cases and their diagnosis in progress to another
    student. The old student's assignments end (BR-03); approved steps stay credited to them
    (BR-09, in workcards)."""

    def __init__(
        self,
        patients: PatientRepository,
        assignments: AssignmentRepository,
        transfers: TransferRepository,
        scopes: ResolveScope,
        accounts: AccountsFacade,
        workcards: WorkcardsFacade,
        diagnosis: DiagnosisFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
        notifier: Notifier,
    ) -> None:
        self._patients = patients
        self._assignments = assignments
        self._transfers = transfers
        self._scopes = scopes
        self._accounts = accounts
        self._workcards = workcards
        self._diagnosis = diagnosis
        self._clock = clock
        self._audit = audit
        self._uow = uow
        self._notifier = notifier

    def execute(self, actor: Actor, command: TransferPatientCommand) -> TransferDTO:
        _require_supervisor(actor)
        scope = self._scopes.for_actor(actor)
        patient = self._patients.get_in_scope(scope, command.patient_id)
        if patient is None:
            raise NotFoundError()
        reason = _clean_reason(command.reason, _("Enter the reason for the transfer."))
        with self._uow:
            active = self._assignments.active(command.patient_id)
            from_student = self._from_student(active, command.from_student_id)
            if command.to_student_id == from_student:
                raise DomainError(
                    "same_student",
                    _("Choose a different student."),
                    {"field": "to_student_id"},
                )
            _require_student(self._accounts, command.to_student_id)
            if command.to_student_id not in scope.student_ids:
                raise DomainError(
                    "student_not_in_scope",
                    _("The student is not in your courses or clinics this term."),
                    {"field": "to_student_id"},
                )
            moved = self._workcards.transfer_open_cases(
                command.patient_id, from_student, command.to_student_id
            )
            moved_diagnosis = self._diagnosis.transfer_in_progress(
                command.patient_id, from_student, command.to_student_id, by_user_id=actor.user_id
            )
            now = self._clock.now()
            for assignment in active:
                if assignment.student_id != from_student:
                    continue
                self._assignments.end(assignment.id, now)
                _ensure_assignment(
                    self._assignments,
                    command.patient_id,
                    command.to_student_id,
                    assignment.purpose,
                    assignment.case_id,
                    self._clock,
                )
            transfer = self._transfers.create(
                command.patient_id,
                from_student,
                command.to_student_id,
                reason,
                actor.user_id,
                now,
                [case.id for case in moved],
            )
            self._audit.log(
                "transfer",
                model=TRANSFER,
                object_id=transfer.id,
                changes=diff(
                    {},
                    {
                        "patient_id": command.patient_id,
                        "from_student_id": from_student,
                        "to_student_id": command.to_student_id,
                        "reason": reason,
                        "moved_case_ids": list(transfer.moved_case_ids),
                        "moved_diagnosis_id": moved_diagnosis.id if moved_diagnosis else None,
                    },
                ),
                user_id=actor.user_id,
            )
            _notify_student_after_commit(
                self._uow,
                self._notifier,
                command.to_student_id,
                "patient_transferred",
                command.patient_id,
            )
            self._tell_the_old_student(from_student, patient, reason)
        return transfer

    def _tell_the_old_student(self, student_id: int, patient: PatientDTO, reason: str) -> None:
        """SYS-03: the patient leaves their list, so they learn why. Without a target: they may
        not open the patient any more."""
        params = {"patient_id": patient.id, "file_no": patient.file_no, "reason": reason}
        self._uow.on_commit(
            lambda: self._notifier.notify(
                [student_id],
                "patient_transferred_away",
                "notifications.patient_transferred_away.title",
                "notifications.patient_transferred_away.body",
                params,
                None,
            )
        )

    @staticmethod
    def _from_student(active, requested: int | None) -> int:
        students = sorted({a.student_id for a in active})
        if requested is not None:
            if requested not in students:
                raise DomainError(
                    "no_active_assignment",
                    _("This student is not assigned to the patient."),
                    {"field": "from_student_id"},
                )
            return requested
        if not students:
            raise ConflictError(
                "no_active_assignment", _("No student is assigned to this patient.")
            )
        if len(students) > 1:
            raise DomainError(
                "from_student_required",
                _("Several students have this patient: choose the one to transfer from."),
                {"field": "from_student_id", "student_ids": students},
            )
        return students[0]
