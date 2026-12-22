"""Ports of the referrals module. Adapters: ``infrastructure/``; fakes: ``testing/stores.py``.

Repository ports return DTOs. Other modules are reached through their facades only.
"""

from collections.abc import Mapping, Sequence
from datetime import date
from typing import Any, Protocol, runtime_checkable

from apps.academics.application.facade import AcademicsFacade
from apps.accounts.application.facade import AccountsFacade
from apps.core.application.ports import AuditLogger, Clock, Notifier, UnitOfWork
from apps.diagnosis.application.facade import DiagnosisFacade
from apps.patients.application.facade import PatientsFacade
from apps.setup.application.facade import SetupFacade
from apps.workcards.application.facade import WorkcardsFacade

from .dtos import ReferralDTO, ReferralStatus

__all__ = [
    "REFERRAL_FIELDS",
    "AcademicsFacade",  # eligible students (BR-05), supervisor clinics (BR-07)
    "AccountsFacade",  # the supervisors to notify, students' names
    "AuditLogger",
    "Clock",
    "DiagnosisFacade",  # approved plan items, plan item status
    "Notifier",
    "PatientsFacade",  # assignment for treatment; a student's own patients
    "ReferralRepository",
    "SetupFacade",  # target clinic and its department
    "UnitOfWork",
    "WorkcardsFacade",  # create_case_from_referral
]

# The values ``ReferralRepository.create`` / ``update`` store.
REFERRAL_FIELDS = (
    "patient_id",
    "diagnosis_id",
    "from_clinic_id",
    "to_clinic_id",
    "referred_by_id",
    "procedure",
    "note",
    "status",
    "sent_at",
    "accepted_by_id",
    "accepted_at",
    "assigned_student_id",
    "assigned_at",
    "reject_reason",
    "rejected_at",
    "completed_at",
)


@runtime_checkable
class ReferralRepository(Protocol):
    """Referrals with their plan items. Only active rows are read."""

    def get(self, referral_id: int, *, for_update: bool = False) -> ReferralDTO | None: ...

    def open_referral_of(self, plan_item_id: int) -> ReferralDTO | None:
        """BR-04: the open referral that holds this plan item, if any."""
        ...

    def create(self, values: Mapping[str, Any], plan_item_ids: Sequence[int]) -> ReferralDTO:
        """``REFERRAL_FIELDS`` and its plan items. ``plan_item_in_open_referral`` (409) when one
        of them is already in an open referral (the database checks it too)."""
        ...

    def update(self, referral_id: int, values: Mapping[str, Any]) -> ReferralDTO:
        """``REFERRAL_FIELDS``. A closed status (rejected, completed) frees its plan items."""
        ...

    def find(
        self,
        *,
        patient_id: int | None = None,
        to_clinic_ids: Sequence[int] | None = None,
        from_clinic_ids: Sequence[int] | None = None,
        statuses: Sequence[ReferralStatus] | None = None,
    ) -> Sequence[ReferralDTO]:
        """Referrals matching the filters given, newest first. With both clinic filters, a
        referral sent to one of ``to_clinic_ids`` or from one of ``from_clinic_ids``."""
        ...

    def open_count(self, clinic_ids: Sequence[int] | None) -> int:
        """Open referrals sent to these clinics, or to all."""
        ...

    def sent_between(
        self, from_day: date, to_day: date, clinic_ids: Sequence[int] | None
    ) -> Sequence[ReferralDTO]:
        """P1.11: referrals sent between the days (both included, the current time zone), to
        or from these clinics, or all; oldest first."""
        ...
