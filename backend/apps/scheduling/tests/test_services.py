"""Scheduling services with in-memory fakes (P1.5b: SV-15, BR-12, BR-15, DB-24)."""

from datetime import datetime, timedelta

import pytest

from apps.core.domain.errors import DomainError, NotFoundError
from apps.scheduling.application.dtos import OccupancyEndReason
from apps.scheduling.domain.board import session_end
from apps.setup.application.dtos import ChairStatus

from .conftest import (
    ADMIN,
    ADMIN_ID,
    BETWEEN_SESSIONS,
    CHAIR_A,
    CHAIR_B,
    CHAIR_BROKEN,
    DEAN,
    MANAGER,
    MANAGER_ID,
    MORNING,
    MORNING_END,
    OTHER_CHAIR,
    OTHER_SUPERVISOR,
    RECEPTION_ID,
    S1,
    S2,
    S3,
    S4,
    SUPERVISOR,
    SUPERVISOR_ID,
)


def _code(call) -> str:
    with pytest.raises(DomainError) as caught:
        call()
    return caught.value.code


# --- SeatStudent ------------------------------------------------------------------------


def test_seat_allowed_path(fakes):
    occupancy = fakes.seat(CHAIR_A, (S1, S2))

    assert occupancy.is_open
    assert (occupancy.chair_id, occupancy.student_ids) == (CHAIR_A, (S1, S2))
    assert occupancy.session_id == MORNING
    assert occupancy.seated_by_id == SUPERVISOR_ID
    assert occupancy.day.isoformat() == "2026-12-01"
    # The end of the session in Damascus: 10:00 local = 07:00 UTC.
    assert occupancy.ends_at == MORNING_END
    assert fakes.uow.commits == 1
    entry = fakes.audit.entries[-1]
    assert (entry.action, entry.object_id) == ("seat", str(occupancy.id))


def test_seat_three_students_and_duplicates_counted_once(fakes):
    occupancy = fakes.seat(CHAIR_A, (S1, S2, S3, S1))

    assert occupancy.student_ids == (S1, S2, S3)


@pytest.mark.parametrize("students", [(), (S1, S2, S3, S4)])
def test_seat_needs_one_to_three_students(fakes, students):
    assert _code(lambda: fakes.seat(CHAIR_A, students)) == "students_count"


def test_seat_refuses_a_user_who_is_not_a_student(fakes):
    assert _code(lambda: fakes.seat(CHAIR_A, (S1, RECEPTION_ID))) == "not_a_student"
    assert _code(lambda: fakes.seat(CHAIR_A, (999,))) == "not_a_student"


def test_seat_outside_a_session(fakes):
    fakes.clock.set(BETWEEN_SESSIONS)

    assert _code(lambda: fakes.seat()) == "no_session_now"


def test_seat_out_of_service_chair(fakes):
    assert _code(lambda: fakes.seat(CHAIR_BROKEN)) == "chair_out_of_service"


def test_seat_busy_chair(fakes):
    fakes.seat(CHAIR_A, (S1,))

    assert _code(lambda: fakes.seat(CHAIR_A, (S2,))) == "chair_busy"


def test_seat_student_already_seated_elsewhere(fakes):
    fakes.seat(CHAIR_A, (S1,))

    with pytest.raises(DomainError) as caught:
        fakes.seat(CHAIR_B, (S2, S1))
    assert caught.value.code == "student_already_seated"
    assert caught.value.details["chair_id"] == CHAIR_A


@pytest.mark.parametrize("actor", [OTHER_SUPERVISOR, ADMIN, MANAGER, DEAN])
def test_seat_outside_the_scope_is_not_found(fakes, actor):
    with pytest.raises(NotFoundError):
        fakes.seat(CHAIR_A, (S1,), actor=actor)
    assert not fakes.occupancies.open_in_clinics()


def test_seat_in_another_clinic_is_not_found(fakes):
    with pytest.raises(NotFoundError):
        fakes.seat(OTHER_CHAIR, (S1,))


def test_seat_unknown_chair_is_not_found(fakes):
    with pytest.raises(NotFoundError):
        fakes.seat(999, (S1,))


# --- FreeChair --------------------------------------------------------------------------


def test_free_allowed_path(fakes):
    seated = fakes.seat(CHAIR_A, (S1,))
    fakes.clock.advance(minutes=20)

    freed = fakes.free(CHAIR_A)

    assert freed.id == seated.id
    assert not freed.is_open
    assert freed.end_reason == OccupancyEndReason.FREED
    assert freed.freed_by_id == SUPERVISOR_ID
    assert fakes.audit.entries[-1].action == "free"
    # The chair can be given again.
    assert fakes.seat(CHAIR_A, (S1,)).is_open


def test_free_a_chair_nobody_sits_at(fakes):
    assert _code(lambda: fakes.free(CHAIR_A)) == "chair_not_busy"


def test_free_outside_the_scope_is_not_found(fakes):
    fakes.seat(CHAIR_A, (S1,))

    with pytest.raises(NotFoundError):
        fakes.free(CHAIR_A, actor=OTHER_SUPERVISOR)
    assert fakes.occupancies.open_on_chair(CHAIR_A) is not None


# --- EndFinishedOccupancies (beat job) ---------------------------------------------------


def test_end_finished_ends_only_occupancies_whose_session_is_over(fakes):
    morning = fakes.seat(CHAIR_A, (S1,))
    fakes.clock.set(MORNING_END - timedelta(seconds=1))
    assert fakes.end_finished() == 0

    fakes.clock.set(MORNING_END)
    assert fakes.end_finished() == 1

    ended = fakes.occupancies.on_day(morning.clinic_id, morning.day)[0]
    assert ended.end_reason == OccupancyEndReason.SESSION_END
    assert ended.freed_by_id is None
    assert ended.freed_at == MORNING_END
    entry = fakes.audit.entries[-1]
    assert (entry.action, entry.user_id) == ("session_end", None)


def test_end_finished_leaves_a_running_session_and_is_safe_twice(fakes):
    fakes.seat(CHAIR_A, (S1,))
    fakes.clock.set(MORNING_END + timedelta(minutes=45))  # 10:45, the late session runs
    late = fakes.seat(CHAIR_B, (S2,))

    assert fakes.end_finished() == 1
    assert fakes.end_finished() == 0
    assert fakes.occupancies.open_on_chair(CHAIR_A) is None
    assert fakes.occupancies.open_on_chair(CHAIR_B).id == late.id


def test_session_end_is_damascus_time():
    from datetime import date, time

    assert session_end(date(2026, 12, 1), time(12, 30)) == datetime.fromisoformat(
        "2026-12-01T12:30:00+03:00"
    )


# --- Board access -------------------------------------------------------------------------


@pytest.mark.parametrize("user_id", [ADMIN_ID, MANAGER_ID])
def test_dean_grants_and_revokes(fakes, user_id):
    facade = fakes.facade()
    assert not facade.can_view_board(user_id)

    grant = fakes.grant(user_id)
    assert facade.can_view_board(user_id)
    assert fakes.grant(user_id) == grant  # again: nothing changes
    assert [e.action for e in fakes.audit.entries] == ["grant"]

    fakes.revoke(user_id)
    assert not facade.can_view_board(user_id)
    fakes.revoke(user_id)  # again: nothing changes
    assert [e.action for e in fakes.audit.entries] == ["grant", "revoke"]


def test_dean_sees_the_board_without_a_grant(fakes):
    assert fakes.facade().can_view_board(DEAN.user_id)


@pytest.mark.parametrize("user_id", [SUPERVISOR_ID, S1, RECEPTION_ID])
def test_grant_only_to_super_admin_or_management(fakes, user_id):
    assert _code(lambda: fakes.grant(user_id)) == "not_an_admin"


@pytest.mark.parametrize("actor", [ADMIN, MANAGER, SUPERVISOR])
def test_only_the_dean_grants_or_revokes(fakes, actor):
    assert _code(lambda: fakes.grant(MANAGER_ID, actor=actor)) == "permission_denied"
    assert _code(lambda: fakes.revoke(MANAGER_ID, actor=actor)) == "permission_denied"


# --- Facade -----------------------------------------------------------------------------


def test_facade_occupancies_on(fakes):
    seated = fakes.seat(CHAIR_A, (S1,))
    fakes.free(CHAIR_A)
    again = fakes.seat(CHAIR_A, (S2,))

    found = fakes.facade().occupancies_on(seated.clinic_id, seated.day)
    assert [o.id for o in found] == [seated.id, again.id]


def test_facade_unbuilt_functions_wait_for_p18(fakes):
    with pytest.raises(NotImplementedError):
        fakes.facade().assignments_on(1, MORNING_END.date())


def test_out_of_service_chair_set_after_seating_still_frees(fakes):
    fakes.seat(CHAIR_A, (S1,))
    fakes.setup.set_chair_status(
        CHAIR_A, ChairStatus.OUT_OF_SERVICE, reason="Light broken", by_user_id=SUPERVISOR_ID
    )

    assert fakes.free(CHAIR_A).end_reason == OccupancyEndReason.FREED
