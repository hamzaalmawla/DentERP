"""ORM adapter of the referrals repository port."""

from collections.abc import Mapping, Sequence
from datetime import date
from typing import Any

from django.db import IntegrityError, transaction
from django.db.models import Prefetch, Q, QuerySet

from apps.core.domain.errors import ConflictError
from apps.core.domain.i18n import _
from apps.referrals.application.dtos import OPEN_STATUSES, ReferralDTO, ReferralStatus
from apps.referrals.application.ports import REFERRAL_FIELDS
from apps.referrals.models import Referral, ReferralItem

_OPEN = [s.value for s in OPEN_STATUSES]


def _in_use() -> ConflictError:
    return ConflictError(
        "plan_item_in_open_referral",
        _("A plan item is already in an open referral."),
        {"field": "plan_item_ids"},
    )


def referral_dto(row: Referral) -> ReferralDTO:
    """``row`` comes with its items (``referral_queryset``)."""
    return ReferralDTO(
        id=row.pk,
        patient_id=row.patient_id,
        from_clinic_id=row.from_clinic_id,
        to_clinic_id=row.to_clinic_id,
        referred_by_id=row.referred_by_id,
        status=ReferralStatus(row.status),
        plan_item_ids=tuple(item.plan_item_id for item in row.items.all()),
        sent_at=row.sent_at,
        assigned_student_id=row.assigned_student_id,
        accepted_at=row.accepted_at,
        completed_at=row.completed_at,
        diagnosis_id=row.diagnosis_id,
        procedure=row.procedure,
        note=row.note,
        accepted_by_id=row.accepted_by_id,
        reject_reason=row.reject_reason,
        rejected_at=row.rejected_at,
        assigned_at=row.assigned_at,
    )


def referral_queryset() -> QuerySet:
    return Referral.objects.prefetch_related(
        Prefetch("items", queryset=ReferralItem.objects.order_by("id"))
    )


class OrmReferralRepository:
    def get(self, referral_id: int, *, for_update: bool = False) -> ReferralDTO | None:
        if for_update:
            Referral.objects.select_for_update().filter(pk=referral_id).first()
        row = referral_queryset().filter(pk=referral_id).first()
        return referral_dto(row) if row else None

    def open_referral_of(self, plan_item_id: int) -> ReferralDTO | None:
        item = ReferralItem.objects.filter(plan_item_id=plan_item_id, is_open=True).first()
        return self.get(item.referral_id) if item else None

    def create(self, values: Mapping[str, Any], plan_item_ids: Sequence[int]) -> ReferralDTO:
        try:
            with transaction.atomic():
                row = Referral.objects.create(
                    **{k: values[k] for k in REFERRAL_FIELDS if k in values}
                )
                ReferralItem.objects.bulk_create(
                    [ReferralItem(referral=row, plan_item_id=pk) for pk in plan_item_ids]
                )
        except IntegrityError:
            raise _in_use() from None
        return self.get(row.pk)

    def update(self, referral_id: int, values: Mapping[str, Any]) -> ReferralDTO:
        row = Referral.objects.get(pk=referral_id)
        changed = [k for k in REFERRAL_FIELDS if k in values]
        for key in changed:
            setattr(row, key, values[key])
        row.save(update_fields=[*changed, "updated_at"])
        if "status" in values and values["status"] not in _OPEN:
            for item in ReferralItem.objects.filter(referral_id=referral_id, is_open=True):
                item.is_open = False
                item.save(update_fields=["is_open", "updated_at"])
        return self.get(referral_id)

    def find(
        self,
        *,
        patient_id: int | None = None,
        to_clinic_ids: Sequence[int] | None = None,
        from_clinic_ids: Sequence[int] | None = None,
        statuses: Sequence[ReferralStatus] | None = None,
    ) -> Sequence[ReferralDTO]:
        rows = referral_queryset()
        if patient_id is not None:
            rows = rows.filter(patient_id=patient_id)
        if to_clinic_ids is not None and from_clinic_ids is not None:
            rows = rows.filter(
                Q(to_clinic_id__in=list(to_clinic_ids))
                | Q(from_clinic_id__in=list(from_clinic_ids))
            )
        elif to_clinic_ids is not None:
            rows = rows.filter(to_clinic_id__in=list(to_clinic_ids))
        elif from_clinic_ids is not None:
            rows = rows.filter(from_clinic_id__in=list(from_clinic_ids))
        if statuses is not None:
            rows = rows.filter(status__in=[ReferralStatus(s).value for s in statuses])
        return [referral_dto(row) for row in rows.order_by("-sent_at", "-id")]

    def open_count(self, clinic_ids: Sequence[int] | None) -> int:
        rows = Referral.objects.filter(status__in=_OPEN)
        if clinic_ids is not None:
            rows = rows.filter(to_clinic_id__in=list(clinic_ids))
        return rows.count()

    def sent_between(
        self, from_day: date, to_day: date, clinic_ids: Sequence[int] | None
    ) -> Sequence[ReferralDTO]:
        # ``__date`` uses the current time zone (Asia/Damascus).
        rows = referral_queryset().filter(sent_at__date__range=(from_day, to_day))
        if clinic_ids is not None:
            ids = list(clinic_ids)
            rows = rows.filter(Q(to_clinic_id__in=ids) | Q(from_clinic_id__in=ids))
        return [referral_dto(row) for row in rows.order_by("sent_at", "id")]
