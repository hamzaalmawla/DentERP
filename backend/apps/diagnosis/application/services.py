"""Diagnosis use cases: one class per use case, built in ``container.py`` (design section 5).

- ``CreateDiagnosis`` (ST-05, BR-02): a student starts the diagnosis of a patient assigned to
  them. The medical history of the last approved diagnosis is copied forward to be checked; a
  revision (``revise``) of an approved diagnosis copies every section (SYS-05).
- ``UpdateDraft`` (ST-05, US-11): all F1 sections in one body; only a draft or a returned one.
- ``SubmitDiagnosis`` (ST-06): to a supervisor of the diagnosis' clinic.
- ``ApproveDiagnosis`` / ``ReturnDiagnosis`` (SV-04, US-13, BR-07): a supervisor of that
  clinic, never on their own work. Approval locks the diagnosis.

Every change is audited; notifications go out only after the transaction commits.
"""

from collections.abc import Callable, Sequence
from dataclasses import dataclass, replace

from apps.core.application.dtos import Actor, NotificationTarget
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.core.domain.i18n import _
from apps.diagnosis.domain import f1, roles
from apps.diagnosis.domain.f1 import F1Changes, F1Filled, F1Lists, PlanEntry, Section
from apps.diagnosis.domain.workflow import Action, check_editable, check_xrays, transition
from apps.media.application.dtos import MediaOwner, OwnerKind
from apps.patients.application.dtos import AssignmentPurpose

from .dtos import DiagnosisDTO, DiagnosisStatus, PlanItemStatus
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AuditLogger,
    Clock,
    DiagnosisRepository,
    MediaFacade,
    Notifier,
    PatientsFacade,
    PlanItemRepository,
    SetupFacade,
    UnitOfWork,
)
from .reviewers import may_review

DIAGNOSIS = "diagnosis.Diagnosis"
PLAN_ITEM = "diagnosis.PlanItem"
COMMENT_MAX = 1000


def _require(actor: Actor, role: str) -> None:
    if actor.role != role:
        raise AccessDeniedError()


def load_lists(setup: SetupFacade) -> F1Lists:
    """The active F1 lists from setup."""
    return F1Lists(
        answer_types={i.id: str(i.answer_type) for i in setup.list_medical_history_items()},
        tooth_code_ids=frozenset(c.id for c in setup.list_tooth_codes()),
        site_ids=frozenset(s.id for s in setup.list_soft_tissue_sites()),
        index_ranges={d.id: (d.min_score, d.max_score) for d in setup.list_index_definitions()},
    )


def _own_draft(diagnoses: DiagnosisRepository, actor: Actor, diagnosis_id: int) -> DiagnosisDTO:
    """The student's own diagnosis, locked; another student's is not found (scope)."""
    diagnosis = diagnoses.get(diagnosis_id, for_update=True)
    if diagnosis is None or diagnosis.student_id != actor.user_id:
        raise NotFoundError()
    return diagnosis


def _in_supervisor_clinic(
    diagnoses: DiagnosisRepository, academics: AcademicsFacade, actor: Actor, diagnosis_id: int
) -> DiagnosisDTO:
    """A diagnosis of a clinic the supervisor works in, locked; others are not found."""
    diagnosis = diagnoses.get(diagnosis_id, for_update=True)
    if diagnosis is None or diagnosis.clinic_id not in academics.supervisor_clinic_ids(
        actor.user_id
    ):
        raise NotFoundError()
    if diagnosis.student_id == actor.user_id:  # BR-07
        raise AccessDeniedError("own_work", _("You cannot review your own work."))
    return diagnosis


def _notify_after_commit(
    uow: UnitOfWork,
    notifier: Notifier,
    recipient_id: int,
    event: str,
    diagnosis: DiagnosisDTO,
) -> None:
    def send() -> None:
        notifier.notify(
            [recipient_id],
            event,
            f"notifications.{event}.title",
            f"notifications.{event}.body",
            {"diagnosis_id": diagnosis.id, "patient_id": diagnosis.patient_id},
            NotificationTarget("diagnosis", diagnosis.id),
        )

    uow.on_commit(send)


# --- Create ---------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class CreateDiagnosisCommand:
    patient_id: int
    revise: bool = False  # SYS-05: a new version of the approved diagnosis, every section copied


class CreateDiagnosis:
    """ST-05, BR-02: start the patient's diagnosis. One in progress per patient; the next one
    is the next version, linked to the one before it."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        plan_items: PlanItemRepository,
        patients: PatientsFacade,
        setup: SetupFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._diagnoses = diagnoses
        self._plan_items = plan_items
        self._patients = patients
        self._setup = setup
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: CreateDiagnosisCommand) -> DiagnosisDTO:
        _require(actor, roles.STUDENT)
        patient_id = command.patient_id
        if not self._patients.has_active_assignment(
            patient_id, actor.user_id, purpose=AssignmentPurpose.DIAGNOSIS
        ):
            raise NotFoundError()  # not the student's patient (scope, BR-03)
        with self._uow:
            self._refuse_in_progress(patient_id)
            latest = self._diagnoses.latest_for(patient_id)
            if command.revise:
                if latest is None or latest.status != DiagnosisStatus.APPROVED:
                    raise DomainError(
                        "nothing_to_revise", _("The patient has no approved diagnosis to change.")
                    )
                clinic_id = latest.clinic_id
            else:
                clinic_id = self._clinic(patient_id, latest)
            values = {
                "patient_id": patient_id,
                "student_id": actor.user_id,
                "clinic_id": clinic_id,
                "status": DiagnosisStatus.DRAFT.value,
                "version": latest.version + 1 if latest else 1,
                "previous_id": latest.id if latest else None,
            }
            if command.revise:
                diagnosis = self._revision_of(latest, values)
            else:
                diagnosis = self._diagnoses.create(values)
                self._copy_history_forward(patient_id, diagnosis.id)
            self._audit.log(
                AuditAction.CREATE,
                model=DIAGNOSIS,
                object_id=diagnosis.id,
                changes=diff({}, {**values, "revise": command.revise}),
                user_id=actor.user_id,
            )
            return self._diagnoses.get(diagnosis.id)

    def _refuse_in_progress(self, patient_id: int) -> None:
        current = self._diagnoses.in_progress_for(patient_id)
        if current is not None:
            raise ConflictError(
                "diagnosis_in_progress",
                _("The patient already has a diagnosis in progress."),
                {"diagnosis_id": current.id},
            )

    def _clinic(self, patient_id: int, latest: DiagnosisDTO | None) -> int:
        """The clinic of the patient's queue entry; else the clinic of their last diagnosis."""
        entry = self._patients.diagnosis_queue_entry(patient_id)
        if entry is not None:
            return entry.clinic_id
        if latest is not None:
            return latest.clinic_id
        raise DomainError(
            "not_in_diagnosis_queue",
            _("The patient was not given to a student from a diagnosis clinic's queue."),
        )

    def _copy_history_forward(self, patient_id: int, diagnosis_id: int) -> None:
        """BR-02: the answers of the last approved diagnosis, to be checked again."""
        approved = self._diagnoses.latest_for(patient_id, status=DiagnosisStatus.APPROVED)
        if approved is None or not approved.medical_history:
            return
        active = {item.id for item in self._setup.list_medical_history_items()}
        answers = [a for a in approved.medical_history if a.item_id in active]
        self._diagnoses.replace_history(diagnosis_id, answers)

    def _revision_of(self, approved: DiagnosisDTO, values: dict) -> DiagnosisDTO:
        """SYS-05: the new version starts as a copy of every section of the approved one."""
        copied = {
            name: getattr(approved, name)
            for name in (
                "chief_complaint",
                "soft_tissue_notes",
                "xray_findings",
                "xray_media_ids",
                "diagnosis_text",
            )
        }
        diagnosis = self._diagnoses.create({**values, **copied})
        self._diagnoses.replace_history(diagnosis.id, approved.medical_history)
        self._diagnoses.replace_teeth(diagnosis.id, approved.tooth_findings)
        self._diagnoses.replace_soft_tissue(diagnosis.id, approved.soft_tissue_findings)
        self._diagnoses.replace_indices(diagnosis.id, approved.index_scores)
        self._plan_items.copy(approved.id, diagnosis.id)
        return diagnosis


# --- Update ---------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class UpdateDraftCommand:
    diagnosis_id: int
    changes: F1Changes


_LIST_SECTIONS = ("medical_history", "tooth_findings", "soft_tissue_findings", "index_scores")
_TEXT_FIELDS = ("chief_complaint", "soft_tissue_notes", "xray_findings", "diagnosis_text")


class UpdateDraft:
    """ST-05, US-11: save the sections the student sends (each replaces the saved one). Only
    the owner's draft or returned diagnosis; an approved one is locked (SYS-05)."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        plan_items: PlanItemRepository,
        setup: SetupFacade,
        media: MediaFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._diagnoses = diagnoses
        self._plan_items = plan_items
        self._setup = setup
        self._media = media
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: UpdateDraftCommand) -> DiagnosisDTO:
        _require(actor, roles.STUDENT)
        changes = command.changes
        with self._uow:
            diagnosis = _own_draft(self._diagnoses, actor, command.diagnosis_id)
            check_editable(diagnosis.status)
            changed: list[str] = []
            values = {}
            for name in _TEXT_FIELDS:
                text = f1.clean_text(getattr(changes, name), name)
                if text is not None and text != getattr(diagnosis, name):
                    values[name] = text
                    changed.append(name)
            if changes.xray_media_ids is not None:
                media_ids = tuple(dict.fromkeys(changes.xray_media_ids))
                if media_ids != diagnosis.xray_media_ids:
                    self._attach_xrays(actor, diagnosis, media_ids)
                    values["xray_media_ids"] = media_ids
                    changed.append("xray_media_ids")
            if any(getattr(changes, name) is not None for name in _LIST_SECTIONS):
                changed += self._save_lists(diagnosis, changes, load_lists(self._setup))
            if changes.plan_items is not None:
                changed += self._save_plan(diagnosis, changes.plan_items)
            if values:
                self._diagnoses.update(diagnosis.id, values)
            if changed:
                self._audit.log(
                    AuditAction.UPDATE,
                    model=DIAGNOSIS,
                    object_id=diagnosis.id,
                    changes={"sections": {"old": None, "new": sorted(set(changed))}},
                    user_id=actor.user_id,
                )
            return self._diagnoses.get(diagnosis.id)

    def _attach_xrays(
        self, actor: Actor, diagnosis: DiagnosisDTO, media_ids: Sequence[int]
    ) -> None:
        """Media checks the files: the student's own uploads of this patient, or X-rays of
        an earlier version of the diagnosis (versions share their files, P1.5)."""
        new = [pk for pk in media_ids if pk not in diagnosis.xray_media_ids]
        if new:
            self._media.attach(
                new,
                MediaOwner(OwnerKind.DIAGNOSIS, diagnosis.id, diagnosis.patient_id),
                by_user_id=actor.user_id,
            )

    def _save_lists(self, diagnosis: DiagnosisDTO, changes: F1Changes, lists: F1Lists) -> list:
        changed = []
        steps: tuple[tuple[str, Callable, Callable], ...] = (
            ("medical_history", f1.clean_history, self._diagnoses.replace_history),
            ("tooth_findings", f1.clean_teeth, self._diagnoses.replace_teeth),
            ("soft_tissue_findings", f1.clean_soft_tissue, self._diagnoses.replace_soft_tissue),
            ("index_scores", f1.clean_indices, self._diagnoses.replace_indices),
        )
        for name, clean, save in steps:
            given = getattr(changes, name)
            if given is None:
                continue
            cleaned = clean(given, lists)
            if set(cleaned) != set(getattr(diagnosis, name)):
                save(diagnosis.id, cleaned)
                changed.append(name)
        return changed

    def _save_plan(self, diagnosis: DiagnosisDTO, entries: Sequence[PlanEntry]) -> list:
        cleaned = f1.clean_plan(entries)
        saved = {item.id: item for item in diagnosis.plan_items}
        with_departments = []
        for entry in cleaned:
            if entry.id is not None and entry.id not in saved:
                raise DomainError(
                    "plan_item_not_found",
                    _("This plan item is not part of the diagnosis."),
                    {"field": Section.PLAN, "plan_item_id": entry.id},
                )
            try:
                treatment = self._setup.get_treatment_type(entry.treatment_type_id)
            except NotFoundError:
                raise DomainError(
                    "unknown_treatment_type",
                    _("This treatment type does not exist."),
                    {"field": Section.PLAN, "treatment_type_id": entry.treatment_type_id},
                ) from None
            with_departments.append((entry, treatment.department_id))
        before = {(i.id, i.treatment_type_id, i.teeth, i.note) for i in diagnosis.plan_items}
        after = {(e.id, e.treatment_type_id, e.teeth, e.note) for e in cleaned}
        if before == after and all(e.id is not None for e in cleaned):
            return []
        self._plan_items.replace(diagnosis.id, with_departments)
        return [Section.PLAN]


# --- Submit, approve, return -------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class SubmitDiagnosisCommand:
    diagnosis_id: int
    supervisor_id: int


class SubmitDiagnosis:
    """ST-06: send the diagnosis to a supervisor of its clinic. The patient is still assigned
    to the student (BR-03) and every required section is filled."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        setup: SetupFacade,
        patients: PatientsFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._diagnoses = diagnoses
        self._setup = setup
        self._patients = patients
        self._academics = academics
        self._accounts = accounts
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SubmitDiagnosisCommand) -> DiagnosisDTO:
        _require(actor, roles.STUDENT)
        with self._uow:
            diagnosis = _own_draft(self._diagnoses, actor, command.diagnosis_id)
            status = transition(Action.SUBMIT, diagnosis.status)
            if not self._patients.has_active_assignment(
                diagnosis.patient_id, actor.user_id, purpose=AssignmentPurpose.DIAGNOSIS
            ):
                raise DomainError(
                    "patient_not_assigned", _("The patient is no longer assigned to you.")
                )
            f1.require_sections(
                F1Filled(
                    chief_complaint=diagnosis.chief_complaint,
                    history_item_ids=frozenset(a.item_id for a in diagnosis.medical_history),
                    soft_tissue_site_ids=frozenset(
                        s.site_id for s in diagnosis.soft_tissue_findings
                    ),
                    diagnosis_text=diagnosis.diagnosis_text,
                    plan_item_count=len(diagnosis.plan_items),
                ),
                load_lists(self._setup),
            )
            self._check_supervisor(diagnosis, command.supervisor_id)
            values = {
                "status": status.value,
                "supervisor_id": command.supervisor_id,
                "submitted_at": self._clock.now(),
                "return_comment": "",
            }
            self._diagnoses.update(diagnosis.id, values)
            self._audit.log(
                AuditAction.SUBMIT,
                model=DIAGNOSIS,
                object_id=diagnosis.id,
                changes=diff(
                    {"status": diagnosis.status.value},
                    {"status": status.value, "supervisor_id": command.supervisor_id},
                ),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow, self._notifier, command.supervisor_id, "diagnosis_submitted", diagnosis
            )
            return self._diagnoses.get(diagnosis.id)

    def _check_supervisor(self, diagnosis: DiagnosisDTO, supervisor_id: int) -> None:
        if not may_review(self._accounts, self._academics, diagnosis.summary(), supervisor_id):
            raise DomainError(
                "supervisor_not_in_scope",
                _("Choose a supervisor of this diagnosis clinic."),
                {"field": "supervisor_id"},
            )


@dataclass(frozen=True, slots=True)
class ReviewCommand:
    diagnosis_id: int
    comment: str = ""


class ApproveDiagnosis:
    """SV-04, US-13: a supervisor of the clinic approves a submitted diagnosis, never their own
    work (BR-07). It is locked from now on; its plan items can be referred (BR-04). A new
    version replaces the plan of the one before it; the patient's queue entry is done."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        plan_items: PlanItemRepository,
        patients: PatientsFacade,
        academics: AcademicsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._diagnoses = diagnoses
        self._plan_items = plan_items
        self._patients = patients
        self._academics = academics
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: ReviewCommand) -> DiagnosisDTO:
        _require(actor, roles.SUPERVISOR)
        with self._uow:
            diagnosis = _in_supervisor_clinic(
                self._diagnoses, self._academics, actor, command.diagnosis_id
            )
            status = transition(Action.APPROVE, diagnosis.status)
            self._diagnoses.update(
                diagnosis.id,
                {
                    "status": status.value,
                    "supervisor_id": actor.user_id,
                    "approved_at": self._clock.now(),
                },
            )
            cancelled = self._supersede(diagnosis)
            self._patients.complete_queue_entries(diagnosis.patient_id)
            self._audit.log(
                AuditAction.APPROVE,
                model=DIAGNOSIS,
                object_id=diagnosis.id,
                changes=diff(
                    {"status": diagnosis.status.value},
                    {
                        "status": status.value,
                        "supervisor_id": actor.user_id,
                        "cancelled_plan_item_ids": cancelled or None,
                    },
                ),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow, self._notifier, diagnosis.student_id, "diagnosis_approved", diagnosis
            )
            return self._diagnoses.get(diagnosis.id)

    def _supersede(self, diagnosis: DiagnosisDTO) -> list[int]:
        """SYS-05: the new version's plan replaces the planned items of the one before it. A
        copied item whose original was referred meanwhile is cancelled, so no treatment is
        referred twice."""
        if diagnosis.previous_id is None:
            return []
        previous = {i.id: i for i in self._plan_items.of_diagnosis(diagnosis.previous_id)}
        cancel = [i.id for i in previous.values() if i.status == PlanItemStatus.PLANNED]
        for item_id, source_id in self._plan_items.sources(diagnosis.id).items():
            source = previous.get(source_id)
            if source is not None and source.status in (
                PlanItemStatus.REFERRED,
                PlanItemStatus.DONE,
            ):
                cancel.append(item_id)
        if cancel:
            self._plan_items.set_status(cancel, PlanItemStatus.CANCELLED)
            for item_id in cancel:
                self._audit.log(
                    AuditAction.UPDATE,
                    model=PLAN_ITEM,
                    object_id=item_id,
                    changes={"status": {"old": None, "new": PlanItemStatus.CANCELLED.value}},
                )
        return sorted(cancel)


class ReturnDiagnosis:
    """SV-04, US-13: a supervisor of the clinic sends a submitted diagnosis back to the
    student with a comment; the student edits it and submits again."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        academics: AcademicsFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._diagnoses = diagnoses
        self._academics = academics
        self._notifier = notifier
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: ReviewCommand) -> DiagnosisDTO:
        _require(actor, roles.SUPERVISOR)
        comment = " ".join((command.comment or "").split())
        with self._uow:
            diagnosis = _in_supervisor_clinic(
                self._diagnoses, self._academics, actor, command.diagnosis_id
            )
            status = transition(Action.RETURN, diagnosis.status)
            if not comment:
                raise DomainError(
                    "comment_required",
                    _("Write what the student should fix."),
                    {"field": "comment"},
                )
            if len(comment) > COMMENT_MAX:
                raise DomainError(
                    "text_too_long",
                    _("The text is too long."),
                    {"field": "comment", "limit": COMMENT_MAX},
                )
            self._diagnoses.update(
                diagnosis.id,
                {
                    "status": status.value,
                    "return_comment": comment,
                    "returned_at": self._clock.now(),
                },
            )
            self._audit.log(
                AuditAction.RETURN,
                model=DIAGNOSIS,
                object_id=diagnosis.id,
                changes=diff(
                    {"status": diagnosis.status.value},
                    {"status": status.value, "comment": comment},
                ),
                user_id=actor.user_id,
            )
            _notify_after_commit(
                self._uow,
                self._notifier,
                diagnosis.student_id,
                "diagnosis_returned",
                replace(diagnosis, return_comment=comment),
            )
            return self._diagnoses.get(diagnosis.id)


@dataclass(frozen=True, slots=True)
class AddDiagnosisXraysCommand:
    diagnosis_id: int
    media_ids: Sequence[int]


class AddDiagnosisXrays:
    """SV-16: a supervisor of the clinic adds X-rays, for example from the sensor image list, to
    a submitted diagnosis they review. The student's X-rays stay; adding one again changes
    nothing."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        academics: AcademicsFacade,
        media: MediaFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._diagnoses = diagnoses
        self._academics = academics
        self._media = media
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: AddDiagnosisXraysCommand) -> DiagnosisDTO:
        _require(actor, roles.SUPERVISOR)
        with self._uow:
            diagnosis = _in_supervisor_clinic(
                self._diagnoses, self._academics, actor, command.diagnosis_id
            )
            transition(Action.ADD_XRAY, diagnosis.status)
            before = diagnosis.xray_media_ids
            new = [pk for pk in dict.fromkeys(command.media_ids) if pk not in before]
            if not new:
                return diagnosis
            check_xrays(str(m.kind) for m in self._media.get_media(new))
            self._media.attach(
                new,
                MediaOwner(OwnerKind.DIAGNOSIS, diagnosis.id, diagnosis.patient_id),
                by_user_id=actor.user_id,
            )
            after = (*before, *new)
            self._diagnoses.update(diagnosis.id, {"xray_media_ids": after})
            self._audit.log(
                AuditAction.UPDATE,
                model=DIAGNOSIS,
                object_id=diagnosis.id,
                changes=diff({"xray_media_ids": list(before)}, {"xray_media_ids": list(after)}),
                user_id=actor.user_id,
            )
            return self._diagnoses.get(diagnosis.id)
