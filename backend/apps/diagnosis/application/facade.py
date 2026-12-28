"""The diagnosis module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never diagnosis' models or repositories. Every function takes and
returns ids and DTOs. A missing or inactive row raises ``NotFoundError``.
"""

from collections.abc import Mapping, Sequence
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.application.dtos import Actor
from apps.core.domain.audit import diff
from apps.core.domain.errors import DomainError, NotFoundError
from apps.core.domain.i18n import _
from apps.diagnosis.domain.f1 import TEXT, is_positive

from .dtos import DiagnosisStatus, DiagnosisSummaryDTO, MedicalAlertDTO, PlanItemDTO, PlanItemStatus

if TYPE_CHECKING:  # the ports and the query service import other modules' facades
    from apps.core.application.ports import AuditLogger, UnitOfWork

    from .ports import DiagnosisRepository, PlanItemRepository, SetupFacade
    from .queries import DiagnosisQueries

PLAN_ITEM_MODEL = "diagnosis.PlanItem"
DIAGNOSIS_MODEL = "diagnosis.Diagnosis"

# The moves other modules make: referral sent (planned → referred), rejected (referred →
# planned), case complete (referred → done, BR-08); a plan item no longer needed is cancelled.
ALLOWED_MOVES: Mapping[PlanItemStatus, frozenset[PlanItemStatus]] = {
    PlanItemStatus.REFERRED: frozenset({PlanItemStatus.PLANNED}),
    PlanItemStatus.PLANNED: frozenset({PlanItemStatus.REFERRED}),
    PlanItemStatus.DONE: frozenset({PlanItemStatus.REFERRED}),
    PlanItemStatus.CANCELLED: frozenset({PlanItemStatus.PLANNED}),
}


@runtime_checkable
class DiagnosisFacade(Protocol):
    def get_diagnosis_summary(self, diagnosis_id: int) -> DiagnosisSummaryDTO: ...

    def approved_plan_items(self, diagnosis_id: int) -> Sequence[PlanItemDTO]:
        """The plan items of an approved diagnosis. ``DomainError("diagnosis_not_approved")``
        when the diagnosis is not approved (BR-04)."""
        ...

    def get_plan_items(self, plan_item_ids: Sequence[int]) -> Sequence[PlanItemDTO]:
        """The plan items, in the order of the ids; ``NotFoundError`` if one is missing."""
        ...

    def mark_plan_items(
        self, plan_item_ids: Sequence[int], status: PlanItemStatus
    ) -> Sequence[PlanItemDTO]:
        """Move plan items to ``status``: referred (referral sent), planned (rejected),
        done (case complete, BR-08). ``DomainError("plan_item_status")`` for a move the
        plan item's state does not allow."""
        ...

    def medical_alerts(self, patient_id: int) -> Sequence[MedicalAlertDTO]:
        """The alert answers of the patient's latest approved (or in progress) diagnosis."""
        ...

    def medical_alerts_of(
        self, patient_ids: Sequence[int]
    ) -> Mapping[int, Sequence[MedicalAlertDTO]]:
        """P1.4: ``medical_alerts`` for many patients in one query (a patient list shows the
        alerts first, ST-03). Patients without an alert are left out."""
        ...

    def submitted_for(self, actor: Actor) -> Sequence[DiagnosisSummaryDTO]:
        """Diagnoses waiting for approval in the supervisor's scope (the approvals queue)."""
        ...

    def submitted_count(self) -> int:
        """Diagnoses waiting for approval in every clinic (home figures of the dean, management
        and the system administrator)."""
        ...

    def can_read_diagnosis(self, actor: Actor, diagnosis_id: int) -> bool:
        """The diagnosis is in the actor's scope. Used by media for X-rays."""
        ...

    def readable_diagnoses(self, actor: Actor, diagnosis_ids: Sequence[int]) -> frozenset[int]:
        """P1.14: the ids among these the actor may read: ``can_read_diagnosis`` for many at
        once. Used by media for the X-rays of a patient's record."""
        ...

    def transfer_in_progress(
        self, patient_id: int, from_student_id: int, to_student_id: int, *, by_user_id: int
    ) -> DiagnosisSummaryDTO | None:
        """SV-09: the patient's diagnosis in progress (draft, submitted or returned, BR-02)
        written by ``from_student_id`` now belongs to ``to_student_id``, with its sections,
        plan and X-rays. A submitted one keeps its supervisor and waits for the review; when
        returned, the new student fixes it. ``None`` when the patient has none in progress or
        another student wrote it. Called by the patient transfer, inside its transaction."""
        ...


class DiagnosisFacadeService:
    """The diagnosis facade the container hands out (P1.4). Ports come through the
    constructor."""

    def __init__(
        self,
        *,
        diagnoses: "DiagnosisRepository",
        plan_items: "PlanItemRepository",
        queries: "DiagnosisQueries",
        setup: "SetupFacade",
        audit: "AuditLogger",
        uow: "UnitOfWork",
    ) -> None:
        self._diagnoses = diagnoses
        self._plan_items = plan_items
        self._queries = queries
        self._setup = setup
        self._audit = audit
        self._uow = uow

    def get_diagnosis_summary(self, diagnosis_id: int) -> DiagnosisSummaryDTO:
        summary = self._diagnoses.get_summary(diagnosis_id)
        if summary is None:
            raise NotFoundError()
        return summary

    def approved_plan_items(self, diagnosis_id: int) -> Sequence[PlanItemDTO]:
        if self.get_diagnosis_summary(diagnosis_id).status != DiagnosisStatus.APPROVED:
            raise DomainError("diagnosis_not_approved", _("The diagnosis is not approved."))
        return tuple(self._plan_items.of_diagnosis(diagnosis_id))

    def get_plan_items(self, plan_item_ids: Sequence[int]) -> Sequence[PlanItemDTO]:
        items = {item.id: item for item in self._plan_items.get_many(plan_item_ids)}
        if any(pk not in items for pk in plan_item_ids):
            raise NotFoundError()
        return tuple(items[pk] for pk in plan_item_ids)

    def mark_plan_items(
        self, plan_item_ids: Sequence[int], status: PlanItemStatus
    ) -> Sequence[PlanItemDTO]:
        target = PlanItemStatus(status)
        with self._uow:
            items = self.get_plan_items(plan_item_ids)
            if any(item.status not in ALLOWED_MOVES[target] for item in items):
                raise DomainError(
                    "plan_item_status",
                    _("A plan item cannot move to this status from its own."),
                )
            self._plan_items.set_status([item.id for item in items], target)
            for item in items:
                self._audit.log(
                    "update",
                    model=PLAN_ITEM_MODEL,
                    object_id=item.id,
                    changes=diff({"status": item.status.value}, {"status": target.value}),
                )
        return self.get_plan_items(plan_item_ids)

    def medical_alerts(self, patient_id: int) -> Sequence[MedicalAlertDTO]:
        return tuple(self.medical_alerts_of([patient_id]).get(patient_id, ()))

    def medical_alerts_of(
        self, patient_ids: Sequence[int]
    ) -> Mapping[int, Sequence[MedicalAlertDTO]]:
        answers = self._diagnoses.latest_answers(list(patient_ids)) if patient_ids else {}
        if not answers:
            return {}
        alert_items = [i for i in self._setup.list_medical_history_items() if i.is_alert]
        alerts: dict[int, tuple[MedicalAlertDTO, ...]] = {}
        for patient_id, patient_answers in answers.items():
            by_item = {answer.item_id: answer for answer in patient_answers}
            found = []
            for item in alert_items:  # in the order of the questions
                answer = by_item.get(item.id)
                if answer is None or not is_positive(str(item.answer_type), answer.answer):
                    continue
                details = answer.details or (answer.answer if item.answer_type == TEXT else "")
                found.append(MedicalAlertDTO(item.id, item.question_ar, item.question_en, details))
            if found:
                alerts[patient_id] = tuple(found)
        return alerts

    def submitted_for(self, actor: Actor) -> Sequence[DiagnosisSummaryDTO]:
        return self._queries.submitted_for(actor)

    def submitted_count(self) -> int:
        return self._queries.submitted_count()

    def can_read_diagnosis(self, actor: Actor, diagnosis_id: int) -> bool:
        return self._queries.can_read(actor, diagnosis_id)

    def readable_diagnoses(self, actor: Actor, diagnosis_ids: Sequence[int]) -> frozenset[int]:
        return self._queries.readable(actor, diagnosis_ids)

    def transfer_in_progress(
        self, patient_id: int, from_student_id: int, to_student_id: int, *, by_user_id: int
    ) -> DiagnosisSummaryDTO | None:
        with self._uow:
            current = self._diagnoses.in_progress_for(patient_id)
            if current is None:
                return None
            diagnosis = self._diagnoses.get(current.id, for_update=True)
            if diagnosis is None or diagnosis.student_id != from_student_id:
                return None
            self._diagnoses.update(diagnosis.id, {"student_id": to_student_id})
            self._audit.log(
                "transfer",
                model=DIAGNOSIS_MODEL,
                object_id=diagnosis.id,
                changes=diff({"student_id": from_student_id}, {"student_id": to_student_id}),
                user_id=by_user_id,
            )
        return self.get_diagnosis_summary(diagnosis.id)
