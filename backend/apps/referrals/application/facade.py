"""The referrals module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never referrals' models or repositories. Every function takes and
returns ids and DTOs. A missing referral raises ``NotFoundError``.
"""

from collections.abc import Sequence
from datetime import date
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.domain.errors import NotFoundError

from .dtos import ReferralDTO

if TYPE_CHECKING:  # the ports and services import other modules' facades
    from .ports import ReferralRepository
    from .services import CompleteReferral, StartTreatment


@runtime_checkable
class ReferralsFacade(Protocol):
    def get_referral(self, referral_id: int) -> ReferralDTO: ...

    def mark_in_treatment(self, referral_id: int) -> ReferralDTO:
        """assigned → in treatment, when the first step of its case is submitted. A referral
        already in treatment is returned unchanged; ``DomainError("referral_status")`` from
        any other state."""
        ...

    def complete_referral(self, referral_id: int) -> ReferralDTO:
        """→ completed, called by ``CompleteCase`` (BR-08), which tells the referring clinic.
        ``DomainError("referral_not_in_treatment")`` from any state but assigned or in
        treatment."""
        ...

    def open_referrals_count(self, *, clinic_ids: Sequence[int] | None = None) -> int:
        """Open referrals sent to these clinics, or to all (home figures, DB-16)."""
        ...

    def referrals_sent_between(
        self, *, from_day: date, to_day: date, clinic_ids: Sequence[int] | None = None
    ) -> Sequence[ReferralDTO]:
        """P1.11: referrals sent between the two days (both included, clinic time zone), to
        or from these clinics, or all; oldest first (referral statistics)."""
        ...


class ReferralsFacadeService:
    """The referrals facade the container hands out (P1.7). The use cases come through the
    constructor."""

    def __init__(
        self,
        *,
        referrals: "ReferralRepository",
        start: "StartTreatment",
        complete: "CompleteReferral",
    ) -> None:
        self._referrals = referrals
        self._start = start
        self._complete = complete

    def get_referral(self, referral_id: int) -> ReferralDTO:
        referral = self._referrals.get(referral_id)
        if referral is None:
            raise NotFoundError()
        return referral

    def mark_in_treatment(self, referral_id: int) -> ReferralDTO:
        return self._start.execute(referral_id)

    def complete_referral(self, referral_id: int) -> ReferralDTO:
        return self._complete.execute(referral_id)

    def open_referrals_count(self, *, clinic_ids: Sequence[int] | None = None) -> int:
        return self._referrals.open_count(None if clinic_ids is None else list(clinic_ids))

    def referrals_sent_between(
        self, *, from_day: date, to_day: date, clinic_ids: Sequence[int] | None = None
    ) -> Sequence[ReferralDTO]:
        return tuple(
            self._referrals.sent_between(
                from_day, to_day, None if clinic_ids is None else list(clinic_ids)
            )
        )
