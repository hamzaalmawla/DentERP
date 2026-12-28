"""Maintenance services (P1.9) with in-memory fakes of every port: the allowed path, each guard
failure by its code, and the permission scope."""

from datetime import datetime

import pytest

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.maintenance.application.dtos import RoundKind, TicketStatus
from apps.maintenance.application.services import (
    AmendRoundCheckCommand,
    MarkExternalCommand,
    ResolveTicketCommand,
    SetChairStatusCommand,
)
from apps.media.application.dtos import OwnerKind
from apps.setup.application.dtos import ChairStatus

from .conftest import (
    ADMIN,
    BROKEN,
    CHAIR_A,
    CHAIR_B,
    CLEAN,
    LIGHT,
    MANAGEMENT,
    OTHER,
    OTHER_CHAIR,
    OTHER_TECH,
    OTHER_TECH_ID,
    OUTSIDE_SUPERVISOR,
    PHOTO,
    SCRATCH,
    STUDENT,
    SUPERVISOR,
    SUPERVISOR_ID,
    TECH,
    TECH_ID,
    failed,
)


def _code(excinfo) -> str:
    return excinfo.value.code


# --- SubmitRound ------------------------------------------------------------------------------


def test_all_ok_round_checks_every_chair_against_every_item(fakes):
    round_ = fakes.submit()

    assert (round_.kind, round_.failed_checks, round_.ticket_ids) == (RoundKind.MORNING, 0, ())
    assert {(c.chair_id, c.item_id) for c in round_.checks} == {
        (CHAIR_A, CLEAN),
        (CHAIR_A, LIGHT),
        (CHAIR_B, CLEAN),
        (CHAIR_B, LIGHT),
    }
    assert all(c.ok for c in round_.checks)
    assert fakes.audit.entries[-1].model == "maintenance.Round"


def test_one_check_per_chair_when_the_checklist_is_empty(fakes):
    fakes.setup.checklist = []

    round_ = fakes.submit([failed(item=None)])

    assert {(c.chair_id, c.item_id, c.ok) for c in round_.checks} == {
        (CHAIR_A, None, False),
        (CHAIR_B, None, True),
    }


@pytest.mark.parametrize(
    ("kind", "submitted", "late"),
    [
        (RoundKind.MORNING, "08:00", False),  # before its hours: only a late round is marked
        (RoundKind.MORNING, "09:00", False),
        (RoundKind.MORNING, "09:30", False),  # the last minute still counts
        (RoundKind.MORNING, "09:31", True),
        (RoundKind.MORNING, "14:10", True),
        (RoundKind.AFTERNOON, "14:10", False),
        (RoundKind.AFTERNOON, "15:01", True),
    ],
)
def test_mt03_a_round_after_its_hours_is_accepted_and_marked_late(fakes, kind, submitted, late):
    fakes.setup.settings |= {"round_morning_end": "09:30", "round_afternoon_end": "15:00"}
    fakes.clock.set(datetime.fromisoformat(f"2026-12-01T{submitted}:30+03:00"))

    round_ = fakes.submit(kind=kind)

    assert round_.late is late
    assert fakes.audit.entries[-1].changes["late"]["new"] is late


def test_without_round_hours_no_round_is_late(fakes):
    fakes.clock.set(datetime.fromisoformat("2026-12-01T23:00:00+03:00"))
    assert fakes.submit().late is False


def test_other_round_hours_later_do_not_change_a_submitted_round(fakes):
    fakes.setup.settings["round_morning_end"] = "10:30"
    round_ = fakes.submit()  # at 10:00 in Damascus

    fakes.setup.settings["round_morning_end"] = "08:00"

    assert fakes.rounds.get(round_.id).late is False


def test_br11_second_round_same_clinic_kind_and_day_refused(fakes):
    fakes.submit()

    with pytest.raises(ConflictError) as error:
        fakes.submit()

    assert _code(error) == "round_exists"
    assert fakes.submit(kind=RoundKind.AFTERNOON).kind == RoundKind.AFTERNOON
    fakes.clock.advance(days=1)
    assert fakes.submit().day > fakes.rounds.rows[1].day


def test_failed_check_without_a_note_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.submit([failed(note="  ")])

    assert _code(error) == "note_required"
    assert fakes.rounds.rows == {}


def test_failed_check_without_a_category_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.submit([failed(category=None)])
    assert _code(error) == "category_required"

    with pytest.raises(DomainError) as error:
        fakes.submit([failed(category=999)])
    assert _code(error) == "fault_category_not_found"


@pytest.mark.parametrize(
    ("bad", "code"),
    [
        (failed(chair=OTHER_CHAIR), "chair_not_in_clinic"),
        (failed(item=999), "checklist_item_not_found"),
    ],
)
def test_failed_check_on_a_wrong_chair_or_item_refused(fakes, bad, code):
    with pytest.raises(DomainError) as error:
        fakes.submit([bad])
    assert _code(error) == code


def test_the_same_check_twice_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.submit([failed(), failed()])
    assert _code(error) == "check_twice"


def test_failed_check_opens_a_ticket_linked_to_chair_and_round(fakes):
    round_ = fakes.submit([failed(media=(PHOTO,))])

    assert round_.failed_checks == 1
    [ticket_id] = round_.ticket_ids
    ticket = fakes.tickets.get(ticket_id)
    check = next(c for c in round_.checks if not c.ok)
    assert (ticket.chair_id, ticket.round_id, ticket.chair_check_id) == (
        CHAIR_A,
        round_.id,
        check.id,
    )
    assert (ticket.status, ticket.description, ticket.opened_by_id) == (
        TicketStatus.OPEN,
        "متسخ",
        TECH_ID,
    )
    assert check.ticket_id == ticket.id
    assert fakes.media.files[PHOTO].owner.kind == OwnerKind.TICKET
    # A non-blocking category leaves the chair in service.
    assert fakes.setup.get_chair(CHAIR_A).status == ChairStatus.IN_SERVICE


def test_only_technicians_submit_rounds(fakes):
    for actor in (SUPERVISOR, ADMIN, STUDENT):
        with pytest.raises(AccessDeniedError):
            fakes.submit(actor=actor)


# --- AmendRoundCheck (BR-11) -----------------------------------------------------------------


def test_only_the_super_admin_changes_a_submitted_round(fakes):
    round_ = fakes.submit()
    check = round_.checks[0]

    for actor in (TECH, SUPERVISOR, MANAGEMENT):
        with pytest.raises(AccessDeniedError):
            fakes.amend_service().execute(
                actor, AmendRoundCheckCommand(check.id, False, "x", BROKEN)
            )

    with pytest.raises(DomainError) as error:
        fakes.amend_service().execute(ADMIN, AmendRoundCheckCommand(check.id, False, "", BROKEN))
    assert _code(error) == "note_required"

    changed = fakes.amend_service().execute(
        ADMIN, AmendRoundCheckCommand(check.id, False, "مكسور", BROKEN)
    )
    assert (changed.ok, changed.note) == (False, "مكسور")
    assert fakes.tickets.get(changed.ticket_id).chair_check_id == check.id
    assert fakes.setup.get_chair(check.chair_id).status == ChairStatus.OUT_OF_SERVICE

    with pytest.raises(NotFoundError):
        fakes.amend_service().execute(ADMIN, AmendRoundCheckCommand(999, True))


# --- OpenTicket --------------------------------------------------------------------------------


def test_br12_blocking_category_takes_the_chair_out_of_service(fakes):
    ticket = fakes.open(category=BROKEN)

    chair = fakes.setup.get_chair(CHAIR_A)
    assert ticket.blocks_chair
    assert chair.status == ChairStatus.OUT_OF_SERVICE
    assert f"#{ticket.id}" in chair.status_reason
    assert fakes.setup.status_changes[-1].by_user_id == TECH_ID


def test_non_blocking_category_keeps_the_chair_in_service(fakes):
    fakes.open(category=SCRATCH)
    assert fakes.setup.get_chair(CHAIR_A).status == ChairStatus.IN_SERVICE


def test_opening_a_ticket_needs_a_note_and_a_category(fakes):
    with pytest.raises(DomainError) as error:
        fakes.open(text=" ")
    assert _code(error) == "note_required"
    with pytest.raises(DomainError) as error:
        fakes.open(category=None)
    assert _code(error) == "category_required"


def test_supervisor_reports_a_fault_only_in_their_clinics(fakes):
    ticket = fakes.open(actor=SUPERVISOR)
    assert ticket.opened_by_id == SUPERVISOR_ID

    with pytest.raises(NotFoundError):
        fakes.open(actor=OUTSIDE_SUPERVISOR, chair=CHAIR_A)
    with pytest.raises(AccessDeniedError):
        fakes.open(actor=STUDENT)
    with pytest.raises(AccessDeniedError):
        fakes.open(actor=MANAGEMENT)


def test_opened_ticket_notifies_the_technicians_after_commit(fakes):
    ticket = fakes.open(actor=SUPERVISOR)

    [sent] = fakes.notifier.sent
    assert sent.type == "ticket_opened"
    assert set(sent.recipient_ids) == {TECH_ID, OTHER_TECH_ID}
    assert (sent.target.kind, sent.target.object_id) == ("ticket", ticket.id)


def test_the_reporting_technician_is_not_notified(fakes):
    fakes.open(actor=TECH)
    assert fakes.notifier.sent[-1].recipient_ids == (OTHER_TECH_ID,)


# --- Ticket transitions ----------------------------------------------------------------------


def test_each_ticket_transition_allowed(fakes):
    ticket = fakes.open()

    started = fakes.start_service().execute(TECH, ticket.id)
    assert started.status == TicketStatus.IN_PROGRESS
    external = fakes.external_service().execute(TECH, MarkExternalCommand(ticket.id, "الوكيل"))
    assert (external.status, external.is_external) == (TicketStatus.EXTERNAL_REPAIR, True)
    resolved = fakes.resolve_service().execute(
        OTHER_TECH, ResolveTicketCommand(ticket.id, "بدّل المحرك")
    )
    assert (resolved.status, resolved.resolved_by_id, resolved.resolution) == (
        TicketStatus.RESOLVED,
        OTHER_TECH.user_id,
        "بدّل المحرك",
    )
    assert resolved.resolved_at == fakes.clock.now()
    events = fakes.tickets.events(ticket.id)
    assert [(e.from_status, e.to_status) for e in events] == [
        (None, TicketStatus.OPEN),
        (TicketStatus.OPEN, TicketStatus.IN_PROGRESS),
        (TicketStatus.IN_PROGRESS, TicketStatus.EXTERNAL_REPAIR),
        (TicketStatus.EXTERNAL_REPAIR, TicketStatus.RESOLVED),
    ]


def test_resolve_straight_from_in_progress(fakes):
    ticket = fakes.open()
    fakes.start_service().execute(TECH, ticket.id)
    resolved = fakes.resolve_service().execute(TECH, ResolveTicketCommand(ticket.id, "تم"))
    assert resolved.status == TicketStatus.RESOLVED
    assert not resolved.is_external


def test_each_ticket_transition_refused_from_the_wrong_state(fakes):
    ticket = fakes.open()
    with pytest.raises(ConflictError) as error:
        fakes.external_service().execute(TECH, MarkExternalCommand(ticket.id, "x"))
    assert _code(error) == "ticket_status"
    with pytest.raises(ConflictError):
        fakes.resolve_service().execute(TECH, ResolveTicketCommand(ticket.id, "x"))

    fakes.start_service().execute(TECH, ticket.id)
    with pytest.raises(ConflictError):
        fakes.start_service().execute(TECH, ticket.id)

    fakes.resolve_service().execute(TECH, ResolveTicketCommand(ticket.id, "تم"))
    for call in (
        lambda: fakes.start_service().execute(TECH, ticket.id),
        lambda: fakes.external_service().execute(TECH, MarkExternalCommand(ticket.id, "x")),
        lambda: fakes.resolve_service().execute(TECH, ResolveTicketCommand(ticket.id, "x")),
    ):
        with pytest.raises(ConflictError):
            call()


def test_external_and_resolve_need_a_note(fakes):
    ticket = fakes.open()
    fakes.start_service().execute(TECH, ticket.id)

    with pytest.raises(DomainError) as error:
        fakes.external_service().execute(TECH, MarkExternalCommand(ticket.id, " "))
    assert _code(error) == "note_required"
    with pytest.raises(DomainError) as error:
        fakes.resolve_service().execute(TECH, ResolveTicketCommand(ticket.id, ""))
    assert _code(error) == "note_required"
    assert fakes.tickets.get(ticket.id).status == TicketStatus.IN_PROGRESS


def test_only_workers_move_tickets(fakes):
    ticket = fakes.open()
    for actor in (SUPERVISOR, MANAGEMENT, STUDENT):
        with pytest.raises(AccessDeniedError):
            fakes.start_service().execute(actor, ticket.id)
    assert fakes.start_service().execute(ADMIN, ticket.id).status == TicketStatus.IN_PROGRESS
    with pytest.raises(NotFoundError):
        fakes.start_service().execute(TECH, 999)


def test_resolve_returns_the_chair_only_when_no_other_blocking_ticket_is_open(fakes):
    first = fakes.open(category=BROKEN)
    second = fakes.open(category=BROKEN, text="الضوء لا يعمل")
    for ticket in (first, second):
        fakes.start_service().execute(TECH, ticket.id)

    fakes.resolve_service().execute(TECH, ResolveTicketCommand(first.id, "تم"))
    assert fakes.setup.get_chair(CHAIR_A).status == ChairStatus.OUT_OF_SERVICE

    fakes.resolve_service().execute(TECH, ResolveTicketCommand(second.id, "تم"))
    assert fakes.setup.get_chair(CHAIR_A).status == ChairStatus.IN_SERVICE


def test_resolving_a_non_blocking_ticket_leaves_the_chair_status(fakes):
    fakes.open(category=BROKEN)
    scratch = fakes.open(category=SCRATCH)
    fakes.start_service().execute(TECH, scratch.id)
    fakes.resolve_service().execute(TECH, ResolveTicketCommand(scratch.id, "تم"))
    assert fakes.setup.get_chair(CHAIR_A).status == ChairStatus.OUT_OF_SERVICE


def test_resolved_notifies_whoever_reported_it(fakes):
    ticket = fakes.open(actor=SUPERVISOR)
    fakes.start_service().execute(TECH, ticket.id)
    fakes.notifier.sent.clear()

    fakes.resolve_service().execute(TECH, ResolveTicketCommand(ticket.id, "تم", (PHOTO,)))

    [sent] = fakes.notifier.sent
    assert (sent.type, sent.recipient_ids) == ("ticket_resolved", (SUPERVISOR_ID,))
    assert fakes.media.files[PHOTO].owner.object_id == ticket.id


def test_resolver_who_reported_it_gets_no_notification(fakes):
    ticket = fakes.open(actor=TECH)
    fakes.start_service().execute(TECH, ticket.id)
    fakes.notifier.sent.clear()
    fakes.resolve_service().execute(TECH, ResolveTicketCommand(ticket.id, "تم"))
    assert fakes.notifier.sent == []


# --- SetChairStatus ----------------------------------------------------------------------------


def test_manual_status_change_needs_a_reason(fakes):
    with pytest.raises(DomainError) as error:
        fakes.status_service().execute(
            TECH, SetChairStatusCommand(CHAIR_A, ChairStatus.OUT_OF_SERVICE, " ")
        )
    assert _code(error) == "reason_required"

    chair = fakes.status_service().execute(
        TECH, SetChairStatusCommand(CHAIR_A, ChairStatus.OUT_OF_SERVICE, "صيانة دورية")
    )
    assert (chair.status, chair.status_reason) == (ChairStatus.OUT_OF_SERVICE, "صيانة دورية")
    back = fakes.status_service().execute(
        TECH, SetChairStatusCommand(CHAIR_A, ChairStatus.IN_SERVICE, "انتهت")
    )
    assert back.status == ChairStatus.IN_SERVICE


def test_a_chair_with_a_blocking_ticket_stays_out_of_service(fakes):
    ticket = fakes.open(category=BROKEN)
    with pytest.raises(ConflictError) as error:
        fakes.status_service().execute(
            TECH, SetChairStatusCommand(CHAIR_A, ChairStatus.IN_SERVICE, "تم")
        )
    assert _code(error) == "chair_has_blocking_ticket"
    assert error.value.details["ticket_ids"] == [ticket.id]


def test_only_workers_set_chair_status(fakes):
    for actor in (SUPERVISOR, MANAGEMENT, STUDENT):
        with pytest.raises(AccessDeniedError):
            fakes.status_service().execute(
                actor, SetChairStatusCommand(CHAIR_A, ChairStatus.OUT_OF_SERVICE, "x")
            )


# --- Facade ------------------------------------------------------------------------------------


def test_facade_blocking_tickets_of(fakes):
    first = fakes.open(chair=CHAIR_A, category=BROKEN)
    fakes.open(chair=CHAIR_A, category=BROKEN, text="ثانٍ")
    fakes.open(chair=CHAIR_B, category=SCRATCH)

    found = fakes.facade().blocking_tickets_of([CHAIR_A, CHAIR_B, OTHER_CHAIR])

    assert list(found) == [CHAIR_A]
    assert found[CHAIR_A].id == first.id


def test_facade_rounds_and_open_tickets(fakes):
    fakes.submit([failed()])
    fakes.submit(kind=RoundKind.AFTERNOON)
    facade = fakes.facade()

    rounds = facade.rounds_on(2, fakes.clock.today())
    assert [(r.kind, r.failed_checks) for r in rounds] == [
        (RoundKind.MORNING, 1),
        (RoundKind.AFTERNOON, 0),
    ]
    # P1.11: with their checks, for the chair status report (F6/F18).
    assert [c.ok for c in rounds[0].checks if c.chair_id == CHAIR_A] == [False, True]
    assert len(facade.open_tickets(clinic_id=2)) == 1
    assert facade.open_tickets(clinic_id=OTHER) == ()
