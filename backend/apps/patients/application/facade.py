"""The patients module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never patients' models or repositories. Every function takes and
returns ids and DTOs. A missing or inactive patient raises ``NotFoundError``.

Patient alerts are not here: ``GET /patients/{id}/`` reads them from
``DiagnosisFacade.medical_alerts``.
"""

from collections.abc import Mapping, Sequence
from datetime import date
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.application.dtos import Actor
from apps.core.domain.audit import diff
from apps.core.domain.errors import NotFoundError

from .dtos import AssignmentDTO, AssignmentPurpose, PatientSummaryDTO, QueueEntryDTO, QueueStatus

if TYPE_CHECKING:  # the ports and the query service import other modules' facades
    from apps.core.application.ports import AuditLogger, Clock, UnitOfWork

    from .ports import AssignmentRepository, DiagnosisQueueRepository, PatientRepository
    from .queries import PatientQueries

ASSIGNMENT_MODEL = "patients.PatientAssignment"
QUEUE_ENTRY_MODEL = "patients.DiagnosisQueueEntry"


@runtime_checkable
class PatientsFacade(Protocol):
    def get_patient_summary(self, patient_id: int) -> PatientSummaryDTO: ...

    def get_patient_summaries(self, patient_ids: Sequence[int]) -> Mapping[int, PatientSummaryDTO]:
        """P1.16: the active patients among the ids, by id, in one read; missing and
        deactivated patients are left out (names on the approvals queue)."""
        ...

    def ensure_assignment(
        self,
        patient_id: int,
        student_id: int,
        purpose: AssignmentPurpose,
        *,
        case_id: int | None = None,
    ) -> AssignmentDTO:
        """Give the student access to the patient. Returns the active assignment with the same
        patient, student, purpose and case if there is one, so calling it twice is safe."""
        ...

    def end_assignments(
        self,
        patient_id: int,
        *,
        student_id: int | None = None,
        purpose: AssignmentPurpose | None = None,
        case_id: int | None = None,
    ) -> Sequence[AssignmentDTO]:
        """End the patient's active assignments that match the filters; returns them."""
        ...

    def has_active_assignment(
        self, patient_id: int, student_id: int, *, purpose: AssignmentPurpose | None = None
    ) -> bool:
        """BR-03: the student may work on the patient."""
        ...

    def can_read_patient(self, actor: Actor, patient_id: int) -> bool:
        """The patient is in the actor's scope (design section 8). Used by media for photos."""
        ...

    def registered_count(self, *, from_day: date, to_day: date) -> int:
        """Patients registered between the two days, both included (home figures, DB-16)."""
        ...

    def waiting_in_queue(self, *, clinic_ids: Sequence[int] | None = None) -> int:
        """Patients waiting in the diagnosis queue, in these clinics or in all."""
        ...

    def diagnosis_queue_entry(self, patient_id: int) -> QueueEntryDTO | None:
        """P1.4: the patient's latest queue entry given to a student and not done yet; its
        clinic is the clinic of the diagnosis. ``None`` when there is none."""
        ...

    def complete_queue_entries(self, patient_id: int) -> Sequence[QueueEntryDTO]:
        """P1.4: the patient's diagnosis is approved: their assigned queue entries become
        done (P1.3 #6). Returns the entries it changed."""
        ...


class PatientsFacadeService:
    """The patients facade the container hands out (P1.3). Ports come through the constructor."""

    def __init__(
        self,
        *,
        patients: "PatientRepository",
        assignments: "AssignmentRepository",
        queue: "DiagnosisQueueRepository",
        queries: "PatientQueries",
        clock: "Clock",
        audit: "AuditLogger",
        uow: "UnitOfWork",
    ) -> None:
        self._patients = patients
        self._assignments = assignments
        self._queue = queue
        self._queries = queries
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def get_patient_summary(self, patient_id: int) -> PatientSummaryDTO:
        patient = self._patients.get(patient_id)
        if patient is None:
            raise NotFoundError()
        return patient.summary()

    def get_patient_summaries(self, patient_ids: Sequence[int]) -> Mapping[int, PatientSummaryDTO]:
        ids = sorted(set(patient_ids))
        return {patient.id: patient for patient in self._patients.summaries(ids)} if ids else {}

    def ensure_assignment(
        self,
        patient_id: int,
        student_id: int,
        purpose: AssignmentPurpose,
        *,
        case_id: int | None = None,
    ) -> AssignmentDTO:
        self.get_patient_summary(patient_id)
        purpose = AssignmentPurpose(purpose)
        with self._uow:
            found = self._assignments.active(
                patient_id, student_id=student_id, purpose=purpose, case_id=case_id, any_case=False
            )
            if found:
                return found[0]
            assignment = self._assignments.create(
                patient_id, student_id, purpose, case_id, self._clock.now()
            )
            self._audit.log(
                "create",
                model=ASSIGNMENT_MODEL,
                object_id=assignment.id,
                changes=diff(
                    {},
                    {
                        "patient_id": patient_id,
                        "student_id": student_id,
                        "purpose": purpose.value,
                        "case_id": case_id,
                    },
                ),
            )
        return assignment

    def end_assignments(
        self,
        patient_id: int,
        *,
        student_id: int | None = None,
        purpose: AssignmentPurpose | None = None,
        case_id: int | None = None,
    ) -> Sequence[AssignmentDTO]:
        ended = []
        with self._uow:
            now = self._clock.now()
            for assignment in self._assignments.active(
                patient_id, student_id=student_id, purpose=purpose, case_id=case_id
            ):
                ended.append(self._assignments.end(assignment.id, now))
                self._audit.log(
                    "end",
                    model=ASSIGNMENT_MODEL,
                    object_id=assignment.id,
                    changes=diff({"active": True}, {"active": False}),
                )
        return tuple(ended)

    def has_active_assignment(
        self, patient_id: int, student_id: int, *, purpose: AssignmentPurpose | None = None
    ) -> bool:
        return bool(self._assignments.active(patient_id, student_id=student_id, purpose=purpose))

    def can_read_patient(self, actor: Actor, patient_id: int) -> bool:
        return self._queries.can_read(actor, patient_id)

    def registered_count(self, *, from_day: date, to_day: date) -> int:
        return self._patients.registered_count(from_day, to_day)

    def waiting_in_queue(self, *, clinic_ids: Sequence[int] | None = None) -> int:
        return self._queue.waiting_count(None if clinic_ids is None else list(clinic_ids))

    def diagnosis_queue_entry(self, patient_id: int) -> QueueEntryDTO | None:
        entries = self._queue.assigned_entries(patient_id)
        return entries[0] if entries else None

    def complete_queue_entries(self, patient_id: int) -> Sequence[QueueEntryDTO]:
        done = []
        with self._uow:
            for entry in self._queue.assigned_entries(patient_id):
                done.append(self._queue.mark_done(entry.id))
                self._audit.log(
                    "done",
                    model=QUEUE_ENTRY_MODEL,
                    object_id=entry.id,
                    changes=diff(
                        {"status": QueueStatus.ASSIGNED.value}, {"status": QueueStatus.DONE.value}
                    ),
                )
        return tuple(done)
