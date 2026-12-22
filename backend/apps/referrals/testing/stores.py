"""In-memory adapter of the referrals repository port, for this module's service tests, with
the same rules as the ORM adapter (``infrastructure.repositories``): a plan item in one open
referral only, plan items freed when the referral closes.

    store = InMemoryReferralStore()
    CreateReferral(store, diagnosis, setup, academics, accounts, notifier, clock, audit, uow)
"""

import itertools
from collections.abc import Mapping, Sequence
from dataclasses import replace
from datetime import date
from typing import Any

from django.utils.timezone import localdate

from apps.core.domain.errors import ConflictError
from apps.core.domain.i18n import _
from apps.referrals.application.dtos import OPEN_STATUSES, ReferralDTO, ReferralStatus
from apps.referrals.application.ports import REFERRAL_FIELDS


class InMemoryReferralStore:
    def __init__(self) -> None:
        self.rows: dict[int, ReferralDTO] = {}
        self._ids = itertools.count(1)

    def get(self, referral_id: int, *, for_update: bool = False) -> ReferralDTO | None:
        return self.rows.get(referral_id)

    def open_referral_of(self, plan_item_id: int) -> ReferralDTO | None:
        return next(
            (r for r in self.rows.values() if r.is_open and plan_item_id in r.plan_item_ids),
            None,
        )

    def create(self, values: Mapping[str, Any], plan_item_ids: Sequence[int]) -> ReferralDTO:
        if any(self.open_referral_of(pk) for pk in plan_item_ids):
            raise ConflictError(
                "plan_item_in_open_referral",
                _("A plan item is already in an open referral."),
                {"field": "plan_item_ids"},
            )
        fields = {k: values[k] for k in REFERRAL_FIELDS if k in values}
        fields["status"] = ReferralStatus(fields["status"])
        referral = ReferralDTO(id=next(self._ids), plan_item_ids=tuple(plan_item_ids), **fields)
        self.rows[referral.id] = referral
        return referral

    def update(self, referral_id: int, values: Mapping[str, Any]) -> ReferralDTO:
        fields = {k: values[k] for k in REFERRAL_FIELDS if k in values}
        if "status" in fields:
            fields["status"] = ReferralStatus(fields["status"])
        self.rows[referral_id] = replace(self.rows[referral_id], **fields)
        return self.rows[referral_id]

    def find(
        self,
        *,
        patient_id: int | None = None,
        to_clinic_ids: Sequence[int] | None = None,
        from_clinic_ids: Sequence[int] | None = None,
        statuses: Sequence[ReferralStatus] | None = None,
    ) -> Sequence[ReferralDTO]:
        def clinic_match(r: ReferralDTO) -> bool:
            if to_clinic_ids is not None and from_clinic_ids is not None:
                return r.to_clinic_id in to_clinic_ids or r.from_clinic_id in from_clinic_ids
            if to_clinic_ids is not None:
                return r.to_clinic_id in to_clinic_ids
            if from_clinic_ids is not None:
                return r.from_clinic_id in from_clinic_ids
            return True

        found = [
            r
            for r in self.rows.values()
            if patient_id in (None, r.patient_id)
            and clinic_match(r)
            and (statuses is None or r.status in statuses)
        ]
        return sorted(found, key=lambda r: (r.sent_at, r.id), reverse=True)

    def open_count(self, clinic_ids: Sequence[int] | None) -> int:
        return sum(
            1
            for r in self.rows.values()
            if r.status in OPEN_STATUSES and (clinic_ids is None or r.to_clinic_id in clinic_ids)
        )

    def sent_between(
        self, from_day: date, to_day: date, clinic_ids: Sequence[int] | None
    ) -> Sequence[ReferralDTO]:
        return sorted(
            (r for r in self.rows.values() if _sent_between(r, from_day, to_day, clinic_ids)),
            key=lambda r: (r.sent_at, r.id),
        )


def _sent_between(r: ReferralDTO, from_day: date, to_day: date, clinic_ids) -> bool:
    in_clinics = (
        clinic_ids is None or r.to_clinic_id in clinic_ids or r.from_clinic_id in clinic_ids
    )
    return in_clinics and from_day <= localdate(r.sent_at) <= to_day
