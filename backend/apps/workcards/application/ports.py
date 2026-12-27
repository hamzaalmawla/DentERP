"""Ports of the workcards module. Adapters: ``infrastructure/``; fakes: ``testing/stores.py``.

Repository ports return DTOs. Other modules are reached through their facades only.
"""

from collections.abc import Mapping, Sequence
from datetime import date
from typing import Any, Protocol, runtime_checkable

from apps.academics.application.dtos import StepTemplateDTO
from apps.academics.application.facade import AcademicsFacade
from apps.accounts.application.facade import AccountsFacade
from apps.core.application.ports import AuditLogger, Clock, Notifier, UnitOfWork
from apps.diagnosis.application.facade import DiagnosisFacade
from apps.media.application.facade import MediaFacade
from apps.patients.application.facade import PatientsFacade
from apps.referrals.application.facade import ReferralsFacade
from apps.setup.application.facade import SetupFacade

from .dtos import CaseDTO, StepDTO, WaitingStepDTO, WorkCardDTO

__all__ = [
    "AcademicsFacade",  # courses, enrollments, step templates, grading, supervisor scope
    "AccountsFacade",  # the supervisors to notify
    "AuditLogger",
    "CaseRepository",
    "Clock",
    "DiagnosisFacade",  # plan item → done; submitted diagnoses for the approvals queue
    "MediaFacade",  # step photos and X-rays
    "Notifier",
    "PatientsFacade",  # the case's treatment assignment ends when it is complete
    "ReferralsFacade",  # referral → in treatment, completed
    "SetupFacade",  # treatment type → case type; terms
    "StepRepository",
    "UnitOfWork",
    "WorkCardRepository",
]

# The values ``CaseRepository.create`` / ``update`` and ``StepRepository.update`` store.
CASE_FIELDS = (
    "work_card_id",
    "case_type_id",
    "patient_id",
    "clinic_id",
    "tooth",
    "referral_id",
    "exercise_no",
    "status",
    "completed_by_id",
    "completed_at",
)
STEP_FIELDS = (
    "status",
    "student_id",
    "note",
    "submitted_at",
    "supervisor_id",
    "grade_value",
    "grade_code",
    "comment",
    "approved_at",
    "returned_at",
)


@runtime_checkable
class WorkCardRepository(Protocol):
    """Work cards. Only active rows are read."""

    def get(self, card_id: int) -> WorkCardDTO | None: ...

    def get_for_enrollment(self, enrollment_id: int) -> WorkCardDTO | None: ...

    def create(
        self, enrollment_id: int, student_id: int, course_id: int, term_id: int
    ) -> WorkCardDTO:
        """A new card with the next free ``card_no`` of the term. A card made meanwhile for
        the same enrollment is returned instead (one per enrollment)."""
        ...

    def find(
        self,
        *,
        term_id: int | None = None,
        student_id: int | None = None,
        course_ids: Sequence[int] | None = None,
    ) -> Sequence[WorkCardDTO]:
        """Cards matching every filter given, by course then card number."""
        ...


@runtime_checkable
class CaseRepository(Protocol):
    """Cases (``CaseDTO`` carries the card's student and course). Only active rows."""

    def get(self, case_id: int, *, for_update: bool = False) -> CaseDTO | None: ...

    def get_many(self, case_ids: Sequence[int]) -> Sequence[CaseDTO]:
        """P1.14: the cases found among the ids, in one query and any order."""
        ...

    def for_referral(self, referral_id: int) -> CaseDTO | None: ...

    def open_for(self, patient_id: int, student_id: int) -> Sequence[CaseDTO]:
        """The patient's open cases on the student's cards."""
        ...

    def of_cards(self, card_ids: Sequence[int]) -> Sequence[CaseDTO]:
        """The cards' cases, newest first."""
        ...

    def ready_to_complete(
        self, *, clinic_ids: Sequence[int], course_ids: Sequence[int]
    ) -> Sequence[CaseDTO]:
        """The open cases of these clinics or courses that have steps, all of them approved."""
        ...

    def create(self, values: Mapping[str, Any]) -> CaseDTO:
        """``CASE_FIELDS``. ``case_exists`` (409) when the referral already has a case."""
        ...

    def update(self, case_id: int, values: Mapping[str, Any]) -> None: ...

    def count_on_card(self, card_id: int, case_type_id: int) -> int:
        """Cases of this type on the card, cancelled ones included (the exercise number)."""
        ...

    def completed_counts(self, card_id: int) -> Mapping[int, int]:
        """Completed cases on the card by case type (BR-09)."""
        ...


@runtime_checkable
class StepRepository(Protocol):
    """Steps of cases. Only active rows."""

    def get(self, step_id: int, *, for_update: bool = False) -> StepDTO | None: ...

    def get_many(self, step_ids: Sequence[int]) -> Sequence[StepDTO]:
        """P1.14: the steps found among the ids, in one query and any order."""
        ...

    def of_case(self, case_id: int) -> Sequence[StepDTO]:
        """In order."""
        ...

    def of_cases(self, case_ids: Sequence[int]) -> Mapping[int, Sequence[StepDTO]]: ...

    def create_from(self, case_id: int, templates: Sequence[StepTemplateDTO]) -> Sequence[StepDTO]:
        """One pending step per template, with the template's number, name, grading scheme
        and required files."""
        ...

    def update(self, step_id: int, values: Mapping[str, Any]) -> None:
        """``STEP_FIELDS``."""
        ...

    def waiting(
        self, *, clinic_ids: Sequence[int], course_ids: Sequence[int]
    ) -> Sequence[WaitingStepDTO]:
        """Submitted steps of open cases in these clinics or courses, oldest submission
        first."""
        ...

    def waiting_count(self) -> int:
        """Submitted steps of open cases in every clinic."""
        ...

    def approved_on(self, clinic_id: int, day: date) -> Sequence[StepDTO]:
        """P1.11: approved steps of active cases in the clinic, approved on the day (the
        current time zone), by approval time."""
        ...
