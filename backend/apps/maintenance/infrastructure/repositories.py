"""ORM adapters of the maintenance repository ports."""

from collections.abc import Mapping, Sequence
from datetime import date, datetime
from typing import Any

from django.db import IntegrityError, transaction
from django.db.models import Count, Prefetch, Q

from apps.core.domain.errors import ConflictError
from apps.core.domain.i18n import _
from apps.maintenance.application.dtos import (
    UNRESOLVED,
    ChairCheckDTO,
    RoundDTO,
    RoundKind,
    TicketDTO,
    TicketEventDTO,
    TicketStatus,
)
from apps.maintenance.application.ports import TICKET_FIELDS, NewCheck
from apps.maintenance.models import ChairCheck, Round, Ticket, TicketEvent

_UNRESOLVED = [s.value for s in UNRESOLVED]


def _check_dto(row: ChairCheck) -> ChairCheckDTO:
    tickets = [t.pk for t in getattr(row, "ticket_rows", [])]
    return ChairCheckDTO(
        id=row.pk,
        round_id=row.round_id,
        chair_id=row.chair_id,
        item_id=row.item_id,
        ok=row.ok,
        note=row.note,
        ticket_id=tickets[0] if tickets else None,
    )


def _round_dto(row: Round, *, with_checks: bool = False) -> RoundDTO:
    checks: tuple[ChairCheckDTO, ...] = ()
    if with_checks:
        checks = tuple(_check_dto(c) for c in row.checks.all())
    failed = getattr(row, "failed", None)
    if failed is None:
        failed = sum(1 for c in checks if not c.ok)
    return RoundDTO(
        id=row.pk,
        clinic_id=row.clinic_id,
        day=row.day,
        kind=RoundKind(row.kind),
        by_id=row.by_id,
        submitted_at=row.submitted_at,
        failed_checks=failed,
        late=row.late,
        checks=checks,
        ticket_ids=tuple(c.ticket_id for c in checks if c.ticket_id is not None),
    )


def _checks_prefetch(queryset=None) -> Prefetch:
    return Prefetch(
        "checks",
        queryset=(queryset or ChairCheck.objects.all())
        .order_by("chair_id", "item_id", "id")
        .prefetch_related(
            Prefetch("tickets", queryset=Ticket.objects.order_by("id"), to_attr="ticket_rows")
        ),
    )


def _rounds_with_failed():
    return Round.objects.annotate(
        failed=Count("checks", filter=Q(checks__ok=False, checks__is_active=True), distinct=True)
    )


class OrmRoundRepository:
    def find(self, clinic_id: int, day: date, kind: RoundKind) -> RoundDTO | None:
        row = (
            _rounds_with_failed()
            .filter(clinic_id=clinic_id, day=day, kind=RoundKind(kind).value)
            .first()
        )
        return _round_dto(row) if row else None

    def get(self, round_id: int) -> RoundDTO | None:
        row = Round.objects.prefetch_related(_checks_prefetch()).filter(pk=round_id).first()
        return _round_dto(row, with_checks=True) if row else None

    def on_day(self, clinic_id: int, day: date) -> Sequence[RoundDTO]:
        rows = (
            _rounds_with_failed()
            .filter(clinic_id=clinic_id, day=day)
            .prefetch_related(_checks_prefetch())
        )
        # With the checks: the chair status report (F6/F18) reads each chair's result.
        found = [_round_dto(row, with_checks=True) for row in rows]
        return sorted(found, key=lambda r: (r.kind != RoundKind.MORNING, r.id))

    def create(
        self,
        *,
        clinic_id: int,
        day: date,
        kind: RoundKind,
        by_id: int,
        submitted_at: datetime,
        late: bool,
        checks: Sequence[NewCheck],
    ) -> RoundDTO:
        try:
            with transaction.atomic():
                row = Round.objects.create(
                    clinic_id=clinic_id,
                    day=day,
                    kind=RoundKind(kind).value,
                    by_id=by_id,
                    submitted_at=submitted_at,
                    late=late,
                )
                ChairCheck.objects.bulk_create(
                    [
                        ChairCheck(
                            round=row,
                            chair_id=c.chair_id,
                            item_id=c.item_id,
                            ok=c.ok,
                            note=c.note,
                        )
                        for c in checks
                    ]
                )
        except IntegrityError:
            raise ConflictError(
                "round_exists", _("This round was already submitted for the clinic today.")
            ) from None
        return self.get(row.pk)

    def get_check(self, check_id: int, *, for_update: bool = False) -> ChairCheckDTO | None:
        if for_update:
            ChairCheck.objects.select_for_update().filter(pk=check_id).first()
        row = (
            ChairCheck.objects.prefetch_related(
                Prefetch("tickets", queryset=Ticket.objects.order_by("id"), to_attr="ticket_rows")
            )
            .filter(pk=check_id)
            .first()
        )
        return _check_dto(row) if row else None

    def update_check(self, check_id: int, *, ok: bool, note: str) -> ChairCheckDTO:
        row = ChairCheck.objects.get(pk=check_id)
        row.ok, row.note = ok, note
        row.save(update_fields=["ok", "note", "updated_at"])
        return self.get_check(check_id)

    def checks_of_chair(
        self, chair_id: int
    ) -> Sequence[tuple[RoundDTO, tuple[ChairCheckDTO, ...]]]:
        rows = (
            _rounds_with_failed()
            .filter(checks__chair_id=chair_id, checks__is_active=True)
            .distinct()
            .prefetch_related(_checks_prefetch(ChairCheck.objects.filter(chair_id=chair_id)))
            .order_by("-day", "-submitted_at", "-id")
        )
        return [(_round_dto(row), tuple(_check_dto(c) for c in row.checks.all())) for row in rows]


def _ticket_dto(row: Ticket) -> TicketDTO:
    check = row.chair_check
    return TicketDTO(
        id=row.pk,
        clinic_id=row.clinic_id,
        chair_id=row.chair_id,
        category_id=row.category_id,
        status=TicketStatus(row.status),
        is_external=row.is_external,
        opened_at=row.opened_at,
        opened_by_id=row.opened_by_id,
        resolved_by_id=row.resolved_by_id,
        resolved_at=row.resolved_at,
        blocks_chair=row.blocks_chair,
        description=row.description,
        resolution=row.resolution,
        chair_check_id=row.chair_check_id,
        round_id=check.round_id if check else None,
    )


def _event_dto(row: TicketEvent) -> TicketEventDTO:
    return TicketEventDTO(
        id=row.pk,
        ticket_id=row.ticket_id,
        from_status=TicketStatus(row.from_status) if row.from_status else None,
        to_status=TicketStatus(row.to_status),
        by_id=row.by_id,
        note=row.note,
        at=row.at,
    )


def _tickets():
    return Ticket.objects.select_related("chair_check").order_by("opened_at", "id")


class OrmTicketRepository:
    def get(self, ticket_id: int, *, for_update: bool = False) -> TicketDTO | None:
        if for_update:
            Ticket.objects.select_for_update().filter(pk=ticket_id).first()
        row = _tickets().filter(pk=ticket_id).first()
        return _ticket_dto(row) if row else None

    def create(self, values: Mapping[str, Any]) -> TicketDTO:
        row = Ticket.objects.create(**{k: values[k] for k in TICKET_FIELDS if k in values})
        return self.get(row.pk)

    def update(self, ticket_id: int, values: Mapping[str, Any]) -> TicketDTO:
        row = Ticket.objects.get(pk=ticket_id)
        changed = [k for k in TICKET_FIELDS if k in values]
        for key in changed:
            setattr(row, key, values[key])
        row.save(update_fields=[*changed, "updated_at"])
        return self.get(ticket_id)

    def add_event(
        self,
        ticket_id: int,
        *,
        from_status: TicketStatus | None,
        to_status: TicketStatus,
        by_id: int | None,
        note: str,
        at: datetime,
    ) -> TicketEventDTO:
        row = TicketEvent.objects.create(
            ticket_id=ticket_id,
            from_status=TicketStatus(from_status).value if from_status else "",
            to_status=TicketStatus(to_status).value,
            by_id=by_id,
            note=note,
            at=at,
        )
        return _event_dto(row)

    def events(self, ticket_id: int) -> Sequence[TicketEventDTO]:
        return [
            _event_dto(row)
            for row in TicketEvent.objects.filter(ticket_id=ticket_id).order_by("at", "id")
        ]

    def find(
        self,
        *,
        clinic_ids: Sequence[int] | None = None,
        statuses: Sequence[TicketStatus] | None = None,
        chair_id: int | None = None,
        opened_by_id: int | None = None,
    ) -> Sequence[TicketDTO]:
        rows = _tickets()
        if clinic_ids is not None and opened_by_id is not None:
            rows = rows.filter(Q(clinic_id__in=list(clinic_ids)) | Q(opened_by_id=opened_by_id))
        elif clinic_ids is not None:
            rows = rows.filter(clinic_id__in=list(clinic_ids))
        elif opened_by_id is not None:
            rows = rows.filter(opened_by_id=opened_by_id)
        if statuses is not None:
            rows = rows.filter(status__in=[TicketStatus(s).value for s in statuses])
        if chair_id is not None:
            rows = rows.filter(chair_id=chair_id)
        return [_ticket_dto(row) for row in rows]

    def open_tickets(self, clinic_id: int | None) -> Sequence[TicketDTO]:
        rows = _tickets().filter(status__in=_UNRESOLVED)
        if clinic_id is not None:
            rows = rows.filter(clinic_id=clinic_id)
        return [_ticket_dto(row) for row in rows]

    def open_blocking(self, chair_ids: Sequence[int]) -> Sequence[TicketDTO]:
        rows = _tickets().filter(
            status__in=_UNRESOLVED, blocks_chair=True, chair_id__in=list(chair_ids)
        )
        return [_ticket_dto(row) for row in rows]

    def opened_on(self, clinic_id: int, day: date) -> Sequence[TicketDTO]:
        # ``__date`` uses the current time zone (Asia/Damascus).
        rows = _tickets().filter(clinic_id=clinic_id, opened_at__date=day)
        return [_ticket_dto(row) for row in rows]
