"""Maintenance use cases: one class per use case, built in ``container.py`` (design section 5).

- ``SubmitRound`` (MT-03, MT-04, US-18, BR-11): a technician checks every chair of a clinic
  against the checklist in one call; what is not reported failed is OK, so "all OK" is an
  empty list. A failed check needs a note and a fault category and opens a ticket linked to
  the chair and the round.
- ``AmendRoundCheck`` (BR-11): after submission only the super admin (or the dean) changes a
  check; a check that becomes failed opens its ticket.
- ``OpenTicket`` (SV-13, MT-05, MT-06, BR-12): a technician, a supervisor of the chair's
  clinic, or the system (a failed check) reports a fault. A blocking category takes the chair
  out of service through the setup facade. The technicians are told.
- ``StartTicket`` / ``MarkExternal`` / ``ResolveTicket`` (MT-05, MT-06, US-19): the ticket
  moves through its states; external repair and resolving need a note; resolving records who
  fixed it and how, returns the chair to service when no other blocking ticket is open on it,
  and tells whoever reported it.
- ``SetChairStatus`` (MT-07): a technician sets a chair in or out of service by hand, with a
  reason. A chair with an open blocking ticket stays out (BR-12).

Every change is audited; notifications go out only after the transaction commits.
"""

from collections.abc import Sequence
from dataclasses import dataclass
from datetime import time

from apps.core.application.dtos import Actor, NotificationTarget
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError
from apps.core.domain.i18n import _
from apps.maintenance.domain import roles
from apps.maintenance.domain.workflow import (
    Action,
    chair_may_return,
    check_round_free,
    check_unique_checks,
    clean_note,
    round_is_late,
    transition,
)
from apps.media.application.dtos import MediaOwner, OwnerKind
from apps.setup.application.dtos import ChairStatus

from .dtos import ChairCheckDTO, RoundDTO, RoundKind, TicketDTO, TicketStatus
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AuditLogger,
    Clock,
    MediaFacade,
    NewCheck,
    Notifier,
    RoundRepository,
    SetupFacade,
    TicketRepository,
    UnitOfWork,
)

ROUND = "maintenance.Round"
CHAIR_CHECK = "maintenance.ChairCheck"
TICKET = "maintenance.Ticket"


def _require(actor: Actor, allowed: frozenset[str]) -> None:
    if actor.role not in allowed:
        raise AccessDeniedError()


def _notify_after_commit(
    uow: UnitOfWork,
    notifier: Notifier,
    recipient_ids: Sequence[int],
    event: str,
    ticket: TicketDTO,
) -> None:
    recipients = sorted(set(recipient_ids))
    if not recipients:
        return
    params = {
        "ticket_id": ticket.id,
        "clinic_id": ticket.clinic_id,
        "chair_id": ticket.chair_id,
        "category_id": ticket.category_id,
    }

    def send() -> None:
        notifier.notify(
            recipients,
            event,
            f"notifications.{event}.title",
            f"notifications.{event}.body",
            params,
            NotificationTarget("ticket", ticket.id),
        )

    uow.on_commit(send)


class TicketOpener:
    """Opens one ticket: stores it with its first event, attaches its photos, takes the chair
    out of service for a blocking category (BR-12) and tells the technicians. Shared by
    ``OpenTicket``, ``SubmitRound`` and ``AmendRoundCheck``; runs inside their unit of work."""

    def __init__(
        self,
        tickets: TicketRepository,
        setup: SetupFacade,
        accounts: AccountsFacade,
        media: MediaFacade,
        notifier: Notifier,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._tickets = tickets
        self._setup = setup
        self._accounts = accounts
        self._media = media
        self._notifier = notifier
        self._audit = audit
        self._uow = uow

    def category(self, category_id: int | None, field: str = "category_id"):
        if category_id is None:
            raise DomainError("category_required", _("Choose the kind of fault."), {"field": field})
        try:
            return self._setup.get_fault_category(category_id)
        except NotFoundError:
            raise DomainError(
                "fault_category_not_found",
                _("Choose a fault category that exists."),
                {"field": field},
            ) from None

    def open(
        self,
        *,
        chair,
        category,
        description: str,
        by_id: int | None,
        at,
        media_ids: Sequence[int] = (),
        chair_check_id: int | None = None,
    ) -> TicketDTO:
        values = {
            "clinic_id": chair.clinic_id,
            "chair_id": chair.id,
            "category_id": category.id,
            "blocks_chair": category.blocks_chair,
            "status": TicketStatus.OPEN.value,
            "is_external": False,
            "description": description,
            "opened_by_id": by_id,
            "opened_at": at,
            "chair_check_id": chair_check_id,
        }
        ticket = self._tickets.create(values)
        self._tickets.add_event(
            ticket.id,
            from_status=None,
            to_status=TicketStatus.OPEN,
            by_id=by_id,
            note=description,
            at=at,
        )
        if media_ids:
            self._media.attach(
                list(media_ids), MediaOwner(OwnerKind.TICKET, ticket.id), by_user_id=by_id
            )
        self._audit.log(
            AuditAction.CREATE,
            model=TICKET,
            object_id=ticket.id,
            changes=diff({}, {**values, "opened_at": at.isoformat()}),
            user_id=by_id,
        )
        if category.blocks_chair:
            self._setup.set_chair_status(
                chair.id,
                ChairStatus.OUT_OF_SERVICE,
                reason=_ticket_reason(ticket, category),
                by_user_id=by_id,
            )
        technicians = [
            user.id for user in self._accounts.users_with_role(roles.TECHNICIAN) if user.id != by_id
        ]
        _notify_after_commit(self._uow, self._notifier, technicians, "ticket_opened", ticket)
        return ticket


def _plain(values: dict) -> dict:
    """Values the audit log can store as JSON."""
    return {
        key: value.isoformat()
        if hasattr(value, "isoformat")
        else str(value)
        if hasattr(value, "value")
        else value
        for key, value in values.items()
    }


def _ticket_reason(ticket: TicketDTO, category) -> str:
    """The chair status reason a blocking ticket writes (setup keeps it in the chair's
    history; the live chair board shows the ticket itself)."""
    name = category.name_ar or category.name_en
    text = f"#{ticket.id} {name}"
    return f"{text}: {ticket.description}"[:500] if ticket.description else text


# --- Rounds ------------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class FailedCheck:
    """A chair that failed a checklist item: why (``note``), the kind of fault
    (``category_id``) and optional photos."""

    chair_id: int
    item_id: int | None
    note: str
    category_id: int | None
    media_ids: tuple[int, ...] = ()


@dataclass(frozen=True, slots=True)
class SubmitRoundCommand:
    clinic_id: int
    kind: RoundKind
    failed: tuple[FailedCheck, ...] = ()


class SubmitRound:
    """MT-03, MT-04, US-18, BR-11: a technician's morning or afternoon round of one clinic.
    Every active chair is checked against every checklist item in one call (one check per
    chair when the checklist is empty); the checks not listed in ``failed`` are OK. One round
    per clinic, kind and day. A round sent after its hours is accepted and marked late."""

    def __init__(
        self,
        rounds: RoundRepository,
        opener: TicketOpener,
        setup: SetupFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._rounds = rounds
        self._opener = opener
        self._setup = setup
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: SubmitRoundCommand) -> RoundDTO:
        _require(actor, frozenset({roles.TECHNICIAN}))
        kind = RoundKind(command.kind)
        with self._uow:
            clinic = self._setup.get_clinic(command.clinic_id)
            now = self._clock.now()
            day = self._clock.today()
            existing = self._rounds.find(clinic.id, day, kind)
            check_round_free(existing.id if existing else None)
            late = round_is_late(now, self._end_of(kind))
            chairs = {chair.id: chair for chair in self._setup.list_chairs(clinic.id)}
            item_ids: list[int | None] = [i.id for i in self._setup.list_checklist_items()] or [
                None
            ]
            failed = self._clean(command.failed, chairs, item_ids)
            checks = []
            for chair_id in chairs:
                for item_id in item_ids:
                    bad = failed.get((chair_id, item_id))
                    checks.append(NewCheck(chair_id, item_id, bad is None, bad[0] if bad else ""))
            round_ = self._rounds.create(
                clinic_id=clinic.id,
                day=day,
                kind=kind,
                by_id=actor.user_id,
                submitted_at=now,
                late=late,
                checks=checks,
            )
            for check in round_.checks:
                if check.ok:
                    continue
                note, category, media_ids = failed[(check.chair_id, check.item_id)]
                self._opener.open(
                    chair=chairs[check.chair_id],
                    category=category,
                    description=note,
                    by_id=actor.user_id,
                    at=now,
                    media_ids=media_ids,
                    chair_check_id=check.id,
                )
            self._audit.log(
                AuditAction.CREATE,
                model=ROUND,
                object_id=round_.id,
                changes=diff(
                    {},
                    {
                        "clinic_id": clinic.id,
                        "day": day.isoformat(),
                        "kind": kind.value,
                        "checks": len(checks),
                        "failed": len(failed),
                        "late": late,
                    },
                ),
                user_id=actor.user_id,
            )
            return self._rounds.get(round_.id)

    def _end_of(self, kind: RoundKind) -> time | None:
        """When the hours of this round end (system settings), if they are set."""
        value = self._setup.get_setting(f"round_{kind.value}_end")
        return time.fromisoformat(value) if value else None

    def _clean(self, failed: Sequence[FailedCheck], chairs, item_ids):
        """(chair, item) → (note, category, media ids) of each failed check, checked."""
        check_unique_checks((f.chair_id, f.item_id) for f in failed)
        cleaned = {}
        for f in failed:
            if f.chair_id not in chairs:
                raise DomainError(
                    "chair_not_in_clinic",
                    _("The chair is not in this clinic."),
                    {"field": "failed", "chair_id": f.chair_id},
                )
            if f.item_id not in item_ids:
                raise DomainError(
                    "checklist_item_not_found",
                    _("Choose an item of the round checklist."),
                    {"field": "failed", "item_id": f.item_id},
                )
            note = clean_note(
                f.note,
                field="failed",
                required=True,
                message=_("Write what is wrong with the chair."),
            )
            category = self._opener.category(f.category_id, field="failed")
            cleaned[(f.chair_id, f.item_id)] = (note, category, tuple(f.media_ids))
        return cleaned


@dataclass(frozen=True, slots=True)
class AmendRoundCheckCommand:
    check_id: int
    ok: bool
    note: str = ""
    category_id: int | None = None


class AmendRoundCheck:
    """BR-11: after a round is submitted only the super admin (or the dean) changes one of its
    checks. A check that becomes failed needs a note and a category and opens its ticket
    (BR-12); a failed check marked OK keeps its ticket, which is resolved the usual way."""

    def __init__(
        self,
        rounds: RoundRepository,
        opener: TicketOpener,
        setup: SetupFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._rounds = rounds
        self._opener = opener
        self._setup = setup
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: AmendRoundCheckCommand) -> ChairCheckDTO:
        _require(actor, roles.ADMIN_ROLES)
        with self._uow:
            check = self._rounds.get_check(command.check_id, for_update=True)
            if check is None:
                raise NotFoundError()
            note = clean_note(
                command.note,
                field="note",
                required=not command.ok,
                message=_("Write what is wrong with the chair."),
            )
            opens = not command.ok and check.ok
            category = self._opener.category(command.category_id) if opens else None
            updated = self._rounds.update_check(check.id, ok=command.ok, note=note)
            self._audit.log(
                AuditAction.UPDATE,
                model=CHAIR_CHECK,
                object_id=check.id,
                changes=diff(
                    {"ok": check.ok, "note": check.note}, {"ok": command.ok, "note": note}
                ),
                user_id=actor.user_id,
            )
            if opens:
                ticket = self._opener.open(
                    chair=self._setup.get_chair(check.chair_id),
                    category=category,
                    description=note,
                    by_id=actor.user_id,
                    at=self._clock.now(),
                    chair_check_id=check.id,
                )
                updated = ChairCheckDTO(
                    updated.id,
                    updated.round_id,
                    updated.chair_id,
                    updated.item_id,
                    updated.ok,
                    updated.note,
                    ticket.id,
                )
            return updated


# --- Tickets -----------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class OpenTicketCommand:
    chair_id: int
    category_id: int | None
    description: str
    media_ids: tuple[int, ...] = ()


class OpenTicket:
    """SV-13, MT-05, MT-06, BR-12: a technician, or a supervisor of the chair's clinic (a
    chair of another clinic is not found), reports a fault with a note and optional photos."""

    def __init__(
        self,
        opener: TicketOpener,
        setup: SetupFacade,
        academics: AcademicsFacade,
        clock: Clock,
        uow: UnitOfWork,
    ) -> None:
        self._opener = opener
        self._setup = setup
        self._academics = academics
        self._clock = clock
        self._uow = uow

    def execute(self, actor: Actor, command: OpenTicketCommand) -> TicketDTO:
        _require(actor, roles.REPORTERS)
        description = clean_note(
            command.description,
            field="description",
            required=True,
            message=_("Write what is wrong with the chair."),
        )
        with self._uow:
            chair = self._setup.get_chair(command.chair_id)
            if actor.role == roles.SUPERVISOR and chair.clinic_id not in (
                self._academics.supervisor_clinic_ids(actor.user_id)
            ):
                raise NotFoundError()
            category = self._opener.category(command.category_id)
            return self._opener.open(
                chair=chair,
                category=category,
                description=description,
                by_id=actor.user_id,
                at=self._clock.now(),
                media_ids=command.media_ids,
            )


class _TicketMove:
    """Locks the ticket, checks the move and writes the change with its event."""

    def __init__(
        self, tickets: TicketRepository, clock: Clock, audit: AuditLogger, uow: UnitOfWork
    ) -> None:
        self._tickets = tickets
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def _load(self, actor: Actor, ticket_id: int) -> TicketDTO:
        _require(actor, roles.WORKERS)
        ticket = self._tickets.get(ticket_id, for_update=True)
        if ticket is None:
            raise NotFoundError()
        return ticket

    def _move(
        self, actor: Actor, ticket: TicketDTO, action: Action, note: str, extra: dict | None = None
    ) -> TicketDTO:
        target = transition(action, ticket.status)
        now = self._clock.now()
        values = {"status": target.value, **(extra or {})}
        if target == TicketStatus.RESOLVED:
            values |= {"resolved_by_id": actor.user_id, "resolved_at": now}
        updated = self._tickets.update(ticket.id, values)
        self._tickets.add_event(
            ticket.id,
            from_status=ticket.status,
            to_status=target,
            by_id=actor.user_id,
            note=note,
            at=now,
        )
        self._audit.log(
            AuditAction.UPDATE,
            model=TICKET,
            object_id=ticket.id,
            changes={
                **diff(_plain({k: getattr(ticket, k) for k in values}), _plain(values)),
                "action": action.value,
            },
            user_id=actor.user_id,
        )
        return updated


class StartTicket(_TicketMove):
    """MT-05: open → in progress."""

    def execute(self, actor: Actor, ticket_id: int) -> TicketDTO:
        with self._uow:
            ticket = self._load(actor, ticket_id)
            return self._move(actor, ticket, Action.START, "")


@dataclass(frozen=True, slots=True)
class MarkExternalCommand:
    ticket_id: int
    note: str


class MarkExternal(_TicketMove):
    """MT-05: in progress → external repair; the ticket becomes external. A note is required
    (who repairs it and why)."""

    def execute(self, actor: Actor, command: MarkExternalCommand) -> TicketDTO:
        with self._uow:
            ticket = self._load(actor, command.ticket_id)
            transition(Action.EXTERNAL, ticket.status)
            note = clean_note(
                command.note,
                field="note",
                required=True,
                message=_("Write why the repair is done outside."),
            )
            return self._move(actor, ticket, Action.EXTERNAL, note, {"is_external": True})


@dataclass(frozen=True, slots=True)
class ResolveTicketCommand:
    ticket_id: int
    resolution: str
    media_ids: tuple[int, ...] = ()


class ResolveTicket(_TicketMove):
    """MT-05, MT-06, US-19: in progress or external repair → resolved with a repair note
    (``note_required``) and optional photos; records who fixed it. The chair goes back into
    service when no other blocking ticket is open on it (BR-12). Whoever reported it is
    told."""

    def __init__(
        self,
        tickets: TicketRepository,
        setup: SetupFacade,
        media: MediaFacade,
        notifier: Notifier,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        super().__init__(tickets, clock, audit, uow)
        self._setup = setup
        self._media = media
        self._notifier = notifier

    def execute(self, actor: Actor, command: ResolveTicketCommand) -> TicketDTO:
        with self._uow:
            ticket = self._load(actor, command.ticket_id)
            transition(Action.RESOLVE, ticket.status)
            resolution = clean_note(
                command.resolution,
                field="resolution",
                required=True,
                message=_("Write how the fault was repaired."),
            )
            resolved = self._move(
                actor, ticket, Action.RESOLVE, resolution, {"resolution": resolution}
            )
            if command.media_ids:
                self._media.attach(
                    list(command.media_ids),
                    MediaOwner(OwnerKind.TICKET, ticket.id),
                    by_user_id=actor.user_id,
                )
            if ticket.blocks_chair and not self._tickets.open_blocking([ticket.chair_id]):
                self._setup.set_chair_status(
                    ticket.chair_id,
                    ChairStatus.IN_SERVICE,
                    reason=f"#{ticket.id}: {resolution}"[:500],
                    by_user_id=actor.user_id,
                )
            if ticket.opened_by_id is not None and ticket.opened_by_id != actor.user_id:
                _notify_after_commit(
                    self._uow, self._notifier, [ticket.opened_by_id], "ticket_resolved", resolved
                )
            return resolved


# --- Chair status ------------------------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class SetChairStatusCommand:
    chair_id: int
    status: ChairStatus
    reason: str


class SetChairStatus:
    """MT-07: a technician (or the system administrator) puts a chair in or out of service by
    hand with a reason (``reason_required``). A chair with an open blocking ticket cannot go
    back into service (BR-12, ``chair_has_blocking_ticket``)."""

    def __init__(self, tickets: TicketRepository, setup: SetupFacade, uow: UnitOfWork) -> None:
        self._tickets = tickets
        self._setup = setup
        self._uow = uow

    def execute(self, actor: Actor, command: SetChairStatusCommand):
        _require(actor, roles.WORKERS)
        status = ChairStatus(command.status)
        reason = (command.reason or "").strip()
        if not reason:
            raise DomainError(
                "reason_required", _("Write why the chair status changes."), {"field": "reason"}
            )
        with self._uow:
            chair = self._setup.get_chair(command.chair_id)
            if status == ChairStatus.IN_SERVICE:
                chair_may_return(t.id for t in self._tickets.open_blocking([chair.id]))
            self._setup.set_chair_status(
                chair.id, status, reason=reason[:500], by_user_id=actor.user_id
            )
            return self._setup.get_chair(chair.id)  # with the newest reason and time
