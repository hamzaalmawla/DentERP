"""The workcards module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never workcards' models or repositories. Every function takes and
returns ids and DTOs. A missing or inactive row raises ``NotFoundError``.
"""

from collections.abc import Sequence
from datetime import date
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.application.dtos import Actor
from apps.core.domain.errors import NotFoundError

from .dtos import CaseDTO, StepDTO, WorkCardDTO, WorkCardProgressDTO

if TYPE_CHECKING:  # the ports and services import other modules' facades
    from .ports import CaseRepository
    from .queries import WorkcardsQueries
    from .services import CreateCaseFromReferral, CreateWorkCard, TransferOpenCases


@runtime_checkable
class WorkcardsFacade(Protocol):
    def create_work_card(self, enrollment_id: int) -> WorkCardDTO:
        """The enrollment's work card, created on first call (one card per enrollment)."""
        ...

    def create_case_from_referral(self, referral_id: int, student_id: int) -> CaseDTO:
        """Open a case on the student's work card for an assigned referral: patient, tooth and
        case type come from the referral's plan item, the steps from the course's templates.
        Refuses with ``DomainError("no_work_card")`` when the student has no card for a course
        of the receiving clinic, and returns the existing case for a referral that has one."""
        ...

    def transfer_open_cases(
        self, patient_id: int, from_student_id: int, to_student_id: int
    ) -> Sequence[CaseDTO]:
        """Move the patient's open cases to another student (SV-09). Steps already approved
        stay credited to the student who did them (BR-09)."""
        ...

    def progress_of(self, enrollment_id: int) -> WorkCardProgressDTO:
        """Completed cases per case type against the course's requirements."""
        ...

    def get_case(self, case_id: int) -> CaseDTO: ...

    def can_read_case(self, actor: Actor, case_id: int) -> bool:
        """The case is in the actor's scope. Used by media for case photos."""
        ...

    def can_read_step(self, actor: Actor, step_id: int) -> bool:
        """P1.5: the step's case is in the actor's scope. Used by media for step photos."""
        ...

    def readable_cases(self, actor: Actor, case_ids: Sequence[int]) -> frozenset[int]:
        """P1.14: the ids among these the actor may read: ``can_read_case`` for many at once.
        Used by media for the photos of a patient's record."""
        ...

    def readable_steps(self, actor: Actor, step_ids: Sequence[int]) -> frozenset[int]:
        """P1.14: the ids among these the actor may read: ``can_read_step`` for many at once.
        Used by media for the photos of a patient's record."""
        ...

    def steps_waiting_count(self, actor: Actor) -> int:
        """Submitted steps waiting for the supervisor's approval (home figures)."""
        ...

    def submitted_steps_count(self) -> int:
        """Submitted steps waiting for approval in every clinic (home figures of the dean,
        management and the system administrator)."""
        ...

    def steps_done_on(self, clinic_id: int, day: date) -> Sequence[StepDTO]:
        """P1.11: steps approved on this day (clinic time zone) in cases of this clinic, by
        approval time. ``student_id`` is the student who did the step (F8 report)."""
        ...


class WorkcardsFacadeService:
    """The workcards facade the container hands out (P1.6). The use cases and the query
    service come through the constructor."""

    def __init__(
        self,
        *,
        cases: "CaseRepository",
        create_card: "CreateWorkCard",
        create_case: "CreateCaseFromReferral",
        transfer: "TransferOpenCases",
        queries: "WorkcardsQueries",
    ) -> None:
        self._cases = cases
        self._create_card = create_card
        self._create_case = create_case
        self._transfer = transfer
        self._queries = queries

    def create_work_card(self, enrollment_id: int) -> WorkCardDTO:
        return self._create_card.execute(enrollment_id)

    def create_case_from_referral(self, referral_id: int, student_id: int) -> CaseDTO:
        return self._create_case.execute(referral_id, student_id)

    def transfer_open_cases(
        self, patient_id: int, from_student_id: int, to_student_id: int
    ) -> Sequence[CaseDTO]:
        return tuple(self._transfer.execute(patient_id, from_student_id, to_student_id))

    def progress_of(self, enrollment_id: int) -> WorkCardProgressDTO:
        return self._queries.progress(self._create_card.execute(enrollment_id))

    def get_case(self, case_id: int) -> CaseDTO:
        case = self._cases.get(case_id)
        if case is None:
            raise NotFoundError()
        return case

    def can_read_case(self, actor: Actor, case_id: int) -> bool:
        return self._queries.can_read_case(actor, case_id)

    def can_read_step(self, actor: Actor, step_id: int) -> bool:
        return self._queries.can_read_step(actor, step_id)

    def readable_cases(self, actor: Actor, case_ids: Sequence[int]) -> frozenset[int]:
        return self._queries.readable_cases(actor, case_ids)

    def readable_steps(self, actor: Actor, step_ids: Sequence[int]) -> frozenset[int]:
        return self._queries.readable_steps(actor, step_ids)

    def steps_waiting_count(self, actor: Actor) -> int:
        return self._queries.steps_waiting_count(actor)

    def submitted_steps_count(self) -> int:
        return self._queries.submitted_steps_count()

    def steps_done_on(self, clinic_id: int, day: date) -> Sequence[StepDTO]:
        return self._queries.steps_done_on(clinic_id, day)
