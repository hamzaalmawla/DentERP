"""The chair distribution and attendance (P1.8: DB-12, SV-11, ST-12, BR-12) with in-memory
fakes: SuggestDistribution, SaveDistribution, MoveStudent, MarkAttendance, the planner,
the clinic's day, the schedule, and what the distribution changes on the live chair board."""

from collections import Counter
from datetime import time, timedelta

import pytest

from apps.core.application.dtos import Actor
from apps.core.domain.errors import DomainError, NotFoundError
from apps.scheduling.application.dtos import ChairAssignmentDTO, ChairState
from apps.setup.application.dtos import ChairStatus, SessionDTO

from .conftest import (
    ADMIN,
    CHAIR_A,
    CHAIR_B,
    CHAIR_BROKEN,
    DEAN,
    ENDO,
    IN_MORNING,
    LATE,
    MANAGER,
    MORNING,
    OTHER_CHAIR,
    OTHER_CLINIC,
    OTHER_COURSE,
    OTHER_SUPERVISOR,
    S1,
    S2,
    S3,
    S4,
    SUPERVISOR,
    TODAY,
    TOMORROW,
    YESTERDAY,
)

STUDENT = Actor(S1, "student")


def _code(excinfo) -> str:
    return excinfo.value.code


def _break(fakes, chair_id):
    fakes.setup.set_chair_status(
        chair_id, ChairStatus.OUT_OF_SERVICE, reason="Broken", by_user_id=None
    )


# Sessions of the other clinic. Every clinic has its own, so their ids never match ENDO's.
SAME_HOURS, ACROSS, BETWEEN = 3, 5, 6


def _session(pk, start, end, clinic):
    return SessionDTO(pk, "جلسة", "Session", start, end, pk, clinic_id=clinic)


def _elsewhere(fakes, session, student=S1, day=TODAY):
    """The student is planned in the other clinic, for a session of that clinic."""
    fakes.setup.add_session(_session(ACROSS, time(9, 30), time(11), OTHER_CLINIC))
    fakes.setup.add_session(_session(BETWEEN, time(10), time(10, 30), OTHER_CLINIC))
    fakes.assignments.add(
        ChairAssignmentDTO(900, day, session, OTHER_CLINIC, OTHER_CHAIR, 99, student)
    )


def _overlap_in_the_clinic(fakes):
    """A third session of ENDO that overlaps its morning session (08:00 to 10:00)."""
    fakes.setup.add_session(_session(OVERLAP, time(9), time(10, 30), ENDO))


OVERLAP = 7


# --- SuggestDistribution ---------------------------------------------------------------------


def test_suggestion_never_uses_an_out_of_service_chair(fakes):
    suggestion = fakes.suggest()

    assert suggestion
    assert CHAIR_BROKEN not in {e.chair_id for e in suggestion}


def test_suggestion_respects_students_per_chair(fakes):
    _break(fakes, CHAIR_B)  # one chair left for three students, two per chair

    suggestion = fakes.suggest()

    per_chair = Counter((e.day, e.session_id, e.chair_id) for e in suggestion)
    assert set(per_chair.values()) == {2}


def test_suggestion_uses_only_enrolled_students(fakes):
    suggestion = fakes.suggest()

    assert {e.student_id for e in suggestion} == {S1, S2, S3}  # not S4 (other course)


def test_suggestion_is_fair_across_the_date_range(fakes):
    _break(fakes, CHAIR_B)  # 2 places per session, 3 students, 4 sessions

    suggestion = fakes.suggest(TODAY, TOMORROW)

    counts = Counter(e.student_id for e in suggestion)
    assert sum(counts.values()) == 8
    assert max(counts.values()) - min(counts.values()) <= 1
    per_slot = Counter((e.day, e.session_id, e.student_id) for e in suggestion)
    assert set(per_slot.values()) == {1}  # a student once per session


def test_suggestion_skips_past_days_and_saves_nothing(fakes):
    suggestion = fakes.suggest(YESTERDAY, TODAY)

    assert {e.day for e in suggestion} == {TODAY}
    assert fakes.facade().assignments_on(ENDO, TODAY) == ()


def test_suggestion_leaves_chairs_of_another_course_and_busy_students(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S4)], course=OTHER_COURSE)
    fakes.assignments.add(
        ChairAssignmentDTO(900, TODAY, MORNING, OTHER_CLINIC, OTHER_CHAIR, 99, S1)
    )

    morning = [e for e in fakes.suggest(TODAY, TODAY) if e.session_id == MORNING]

    assert {e.chair_id for e in morning} == {CHAIR_B}
    assert {e.student_id for e in morning} == {S2, S3}


@pytest.mark.parametrize(
    ("session", "without_s1"),
    [(SAME_HOURS, {MORNING}), (ACROSS, {MORNING, LATE}), (BETWEEN, set())],
    ids=["same hours", "across both", "only touching"],
)
def test_suggestion_skips_a_student_busy_in_another_clinic_at_that_hour(fakes, session, without_s1):
    _elsewhere(fakes, session)

    entries = fakes.suggest(TODAY, TOMORROW)

    today = {e.session_id for e in entries if e.student_id == S1 and e.day == TODAY}
    tomorrow = {e.session_id for e in entries if e.student_id == S1 and e.day == TOMORROW}
    assert today == {MORNING, LATE} - without_s1
    assert tomorrow == {MORNING, LATE}


def test_suggestion_never_gives_a_student_two_overlapping_sessions(fakes):
    _overlap_in_the_clinic(fakes)

    entries = fakes.suggest(TODAY, TODAY)

    by_session = {
        pk: {e.student_id for e in entries if e.session_id == pk} for pk in (MORNING, LATE, OVERLAP)
    }
    assert by_session[MORNING] == {S1, S2, S3}
    assert by_session[OVERLAP] == set()
    assert by_session[LATE] == {S1, S2, S3}


@pytest.mark.parametrize(("start", "end"), [(TOMORROW, TODAY), (TODAY, TODAY + timedelta(days=31))])
def test_suggestion_refuses_a_bad_range(fakes, start, end):
    with pytest.raises(DomainError) as excinfo:
        fakes.suggest(start, end)
    assert _code(excinfo) == "date_range_invalid"


def test_suggestion_refuses_a_course_of_another_clinic(fakes):
    with pytest.raises(DomainError) as excinfo:
        fakes.suggest(clinic=OTHER_CLINIC)
    assert _code(excinfo) == "course_not_in_clinic"


def test_suggestion_scope(fakes):
    assert fakes.suggest(actor=SUPERVISOR)
    assert fakes.suggest(actor=DEAN)
    with pytest.raises(NotFoundError):
        fakes.suggest(actor=OTHER_SUPERVISOR)
    with pytest.raises(NotFoundError):
        fakes.suggest(actor=STUDENT)
    with pytest.raises(DomainError) as excinfo:
        fakes.suggest(actor=MANAGER)
    assert _code(excinfo) == "permission_denied"


# --- SaveDistribution ------------------------------------------------------------------------


def test_save_stores_the_distribution_per_date_and_session(fakes):
    saved = fakes.save(
        [(TODAY, MORNING, CHAIR_A, S1), (TODAY, MORNING, CHAIR_A, S2), (TODAY, LATE, CHAIR_B, S3)]
    )

    assert (saved.added, saved.removed, saved.kept) == (3, 0, 0)
    rows = fakes.facade().assignments_on(ENDO, TODAY)
    assert [(a.session_id, a.chair_id, a.student_id, a.course_id) for a in rows] == [
        (MORNING, CHAIR_A, S1, 7),
        (MORNING, CHAIR_A, S2, 7),
        (LATE, CHAIR_B, S3, 7),
    ]
    assert fakes.audit.actions() == ["save_distribution"]
    assert fakes.uow.commits == 1


def test_save_replaces_only_the_slots_it_names(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, LATE, CHAIR_A, S2)])
    first = fakes.facade().assignments_on(ENDO, TODAY)[0]

    saved = fakes.save([(TODAY, MORNING, CHAIR_B, S1), (TODAY, MORNING, CHAIR_B, S3)])

    assert (saved.added, saved.removed, saved.kept) == (1, 0, 1)
    rows = fakes.facade().assignments_on(ENDO, TODAY)
    assert {(a.session_id, a.chair_id, a.student_id) for a in rows} == {
        (MORNING, CHAIR_B, S1),
        (MORNING, CHAIR_B, S3),
        (LATE, CHAIR_A, S2),  # the late session was not named: kept as it was
    }
    assert first.id in {a.id for a in rows}  # S1 kept their row, on the new chair


def test_save_with_an_empty_slot_clears_it(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])

    saved = fakes.save([], slots=[(TODAY, MORNING)])

    assert saved.removed == 1
    assert fakes.facade().assignments_on(ENDO, TODAY) == ()


@pytest.mark.parametrize(
    ("entries", "code"),
    [
        ([(YESTERDAY, MORNING, CHAIR_A, S1)], "day_in_past"),
        ([(TODAY, 3, CHAIR_A, S1)], "session_not_in_clinic"),
        ([(TODAY, MORNING, OTHER_CHAIR, S1)], "chair_not_in_clinic"),
        ([(TODAY, MORNING, CHAIR_BROKEN, S1)], "chair_out_of_service"),
        ([(TODAY, MORNING, CHAIR_A, S4)], "not_enrolled"),
        (
            [
                (TODAY, MORNING, CHAIR_A, S1),
                (TODAY, MORNING, CHAIR_A, S2),
                (TODAY, MORNING, CHAIR_A, S3),
            ],
            "chair_full",
        ),
        ([(TODAY, MORNING, CHAIR_A, S1), (TODAY, MORNING, CHAIR_B, S1)], "student_twice"),
    ],
)
def test_save_guards(fakes, entries, code):
    with pytest.raises(DomainError) as excinfo:
        fakes.save(entries)

    assert _code(excinfo) == code
    assert fakes.facade().assignments_on(ENDO, TODAY) == ()


def test_save_refuses_a_student_planned_in_another_clinic_in_the_same_session(fakes):
    fakes.assignments.add(
        ChairAssignmentDTO(900, TODAY, MORNING, OTHER_CLINIC, OTHER_CHAIR, 99, S1)
    )

    with pytest.raises(DomainError) as excinfo:
        fakes.save([(TODAY, MORNING, CHAIR_A, S1)])
    assert _code(excinfo) == "student_twice"


@pytest.mark.parametrize("session", [SAME_HOURS, ACROSS], ids=["same hours", "overlapping"])
def test_save_refuses_a_student_busy_in_another_clinic_at_that_hour(fakes, session):
    _elsewhere(fakes, session)

    with pytest.raises(DomainError) as excinfo:
        fakes.save([(TODAY, MORNING, CHAIR_A, S2), (TODAY, MORNING, CHAIR_A, S1)])

    assert _code(excinfo) == "student_twice"
    details = excinfo.value.details
    hours = {SAME_HOURS: ("08:00", "10:00"), ACROSS: ("09:30", "11:00")}[session]
    assert (details["university_id"], details["clinic_number"]) == ("2021001", "9")
    assert (details["start_time"], details["end_time"]) == hours
    assert details["day"] == TODAY.isoformat()
    assert fakes.facade().assignments_on(ENDO, TODAY) == ()


def test_save_allows_hours_that_only_touch_and_other_days(fakes):
    _elsewhere(fakes, BETWEEN)

    saved = fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, LATE, CHAIR_A, S1)])

    assert saved.added == 2


def test_save_allows_the_same_hours_on_another_day(fakes):
    _elsewhere(fakes, SAME_HOURS, day=TOMORROW)

    assert fakes.save([(TODAY, MORNING, CHAIR_A, S1)]).added == 1


def test_save_refuses_overlapping_sessions_of_the_same_clinic(fakes):
    _overlap_in_the_clinic(fakes)

    with pytest.raises(DomainError) as together:
        fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, OVERLAP, CHAIR_B, S1)])
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])
    with pytest.raises(DomainError) as later:
        fakes.save([(TODAY, OVERLAP, CHAIR_B, S1)])

    assert (_code(together), _code(later)) == ("student_twice", "student_twice")


def test_save_can_swap_a_student_between_overlapping_sessions(fakes):
    """The plan being replaced does not count against the new one."""
    _overlap_in_the_clinic(fakes)
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])

    saved = fakes.save([(TODAY, OVERLAP, CHAIR_A, S1)], slots=[(TODAY, MORNING)])

    assert (saved.added, saved.removed) == (1, 1)


def test_save_ignores_a_session_the_other_clinic_no_longer_has(fakes):
    """Nobody can see or clear such a row in the planner, so it blocks nothing."""
    _elsewhere(fakes, 999)

    assert fakes.save([(TODAY, MORNING, CHAIR_A, S1)]).added == 1


def test_save_refuses_clearly_when_the_other_clinic_is_gone(fakes):
    """A clinic that was deactivated: its place cannot be named, the rule still holds."""
    fakes.assignments.add(ChairAssignmentDTO(900, TODAY, MORNING, 404, OTHER_CHAIR, 99, S1))

    with pytest.raises(DomainError) as excinfo:
        fakes.save([(TODAY, MORNING, CHAIR_A, S1)])

    assert _code(excinfo) == "student_twice"


def test_save_locks_every_clinic_before_it_checks(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])

    assert fakes.assignments.locked == ["all", ENDO]


def test_save_refuses_a_chair_another_course_holds(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S4)], course=OTHER_COURSE)

    with pytest.raises(DomainError) as excinfo:
        fakes.save([(TODAY, MORNING, CHAIR_A, S1)])
    assert _code(excinfo) == "chair_taken"


def test_save_scope(fakes):
    entries = [(TODAY, MORNING, CHAIR_A, S1)]
    assert fakes.save(entries, actor=SUPERVISOR).added == 1
    assert fakes.save(entries, actor=DEAN).kept == 1
    with pytest.raises(NotFoundError):
        fakes.save(entries, actor=OTHER_SUPERVISOR)
    with pytest.raises(DomainError) as excinfo:
        fakes.save(entries, actor=MANAGER)
    assert _code(excinfo) == "permission_denied"


# --- MoveStudent -----------------------------------------------------------------------------


def _planned(fakes, *entries):
    fakes.save(list(entries))
    return {a.student_id: a for a in fakes.facade().assignments_on(ENDO, entries[0][0])}


def test_move_a_student_to_another_chair_for_the_session(fakes):
    rows = _planned(fakes, (TODAY, MORNING, CHAIR_A, S1))

    moved = fakes.move(rows[S1].id, CHAIR_B)

    assert (moved.id, moved.chair_id) == (rows[S1].id, CHAIR_B)
    assert fakes.audit.actions()[-1] == "move"


def test_move_guards(fakes):
    rows = _planned(
        fakes,
        (TODAY, MORNING, CHAIR_A, S1),
        (TODAY, MORNING, CHAIR_A, S2),
        (TODAY, MORNING, CHAIR_B, S3),
    )
    fakes.save([(TODAY, LATE, CHAIR_A, S4)], course=OTHER_COURSE)
    late = fakes.save([(TODAY, LATE, CHAIR_B, S1)])
    assert late.added == 1
    late_s1 = next(
        a
        for a in fakes.facade().assignments_on(ENDO, TODAY)
        if a.session_id == LATE and a.student_id == S1
    )

    for chair, code, assignment in [
        (CHAIR_BROKEN, "chair_out_of_service", rows[S3].id),
        (OTHER_CHAIR, "chair_not_in_clinic", rows[S3].id),
        (CHAIR_A, "chair_full", rows[S3].id),
        (CHAIR_A, "chair_taken", late_s1.id),
    ]:
        with pytest.raises(DomainError) as excinfo:
            fakes.move(assignment, chair)
        assert _code(excinfo) == code


def test_move_refuses_a_past_day_and_other_scopes(fakes):
    fakes.assignments.add(ChairAssignmentDTO(900, YESTERDAY, MORNING, ENDO, CHAIR_A, 7, S1))
    with pytest.raises(DomainError) as excinfo:
        fakes.move(900, CHAIR_B)
    assert _code(excinfo) == "day_in_past"

    rows = _planned(fakes, (TODAY, MORNING, CHAIR_A, S1))
    with pytest.raises(NotFoundError):
        fakes.move(rows[S1].id, CHAIR_B, actor=OTHER_SUPERVISOR)
    with pytest.raises(NotFoundError):
        fakes.move(12345, CHAIR_B)


# --- MarkAttendance --------------------------------------------------------------------------


def test_mark_attendance_in_bulk(fakes):
    rows = _planned(fakes, (TODAY, MORNING, CHAIR_A, S1), (TODAY, MORNING, CHAIR_A, S2))

    marked = fakes.mark([(rows[S1].id, True), (rows[S2].id, False)])

    assert [(a.student_id, a.present) for a in marked] == [(S1, True), (S2, False)]
    assert {a.student_id: a.present for a in fakes.facade().assignments_on(ENDO, TODAY)} == {
        S1: True,
        S2: False,
    }
    assert fakes.audit.actions().count("mark_attendance") == 2


def test_mark_attendance_again_changes_only_what_changed(fakes):
    rows = _planned(fakes, (TODAY, MORNING, CHAIR_A, S1))
    fakes.mark([(rows[S1].id, True)])

    fakes.mark([(rows[S1].id, True)])
    fakes.mark([(rows[S1].id, False)], actor=DEAN)

    assert fakes.audit.actions().count("mark_attendance") == 2
    assert fakes.facade().assignments_on(ENDO, TODAY)[0].present is False


def test_mark_attendance_refuses_a_future_day(fakes):
    rows = _planned(fakes, (TOMORROW, MORNING, CHAIR_A, S1))

    with pytest.raises(DomainError) as excinfo:
        fakes.mark([(rows[S1].id, True)])
    assert _code(excinfo) == "attendance_in_future"


def test_mark_attendance_outside_the_scope_is_not_found(fakes):
    rows = _planned(fakes, (TODAY, MORNING, CHAIR_A, S1))

    with pytest.raises(NotFoundError):
        fakes.mark([(rows[S1].id, True)], actor=OTHER_SUPERVISOR)
    with pytest.raises(NotFoundError):
        fakes.mark([(999, True)])
    with pytest.raises(DomainError) as excinfo:
        fakes.mark([(rows[S1].id, True)], actor=MANAGER)
    assert _code(excinfo) == "permission_denied"


# --- A chair goes out of service (BR-12) ------------------------------------------------------


def test_a_chair_going_out_of_service_lists_the_affected_assignments(fakes):
    fakes.assignments.add(ChairAssignmentDTO(900, YESTERDAY, MORNING, ENDO, CHAIR_A, 7, S2))
    fakes.save(
        [
            (TODAY, MORNING, CHAIR_A, S1),
            (TODAY, MORNING, CHAIR_B, S2),
            (TOMORROW, LATE, CHAIR_A, S3),
        ]
    )

    _break(fakes, CHAIR_A)

    affected = fakes.facade().affected_assignments(CHAIR_A, from_day=TODAY)
    assert [(a.day, a.student_id) for a in affected] == [(TODAY, S1), (TOMORROW, S3)]
    plan = fakes.distribution().plan(SUPERVISOR, ENDO, 7, TODAY, TOMORROW)
    assert [(a.day, a.student_id) for a in plan.affected] == [(TODAY, S1), (TOMORROW, S3)]
    assert {s.id for s in plan.affected_students} == {S1, S3}
    assert fakes.distribution().affected_assignments(SUPERVISOR, CHAIR_A) == tuple(affected)


# --- The planner, the clinic's day and the schedule ------------------------------------------


def test_planner_shows_the_course_other_courses_and_busy_students(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])
    fakes.save([(TODAY, MORNING, CHAIR_B, S4)], course=OTHER_COURSE)
    fakes.assignments.add(ChairAssignmentDTO(900, TODAY, LATE, OTHER_CLINIC, OTHER_CHAIR, 99, S2))

    plan = fakes.distribution().plan(SUPERVISOR, ENDO, 7, TODAY, TOMORROW)

    assert plan.days == (TODAY, TOMORROW)
    assert [s.id for s in plan.sessions] == [MORNING, LATE]
    assert [(c.id, c.in_service) for c in plan.chairs] == [
        (CHAIR_A, True),
        (CHAIR_B, True),
        (CHAIR_BROKEN, False),
    ]
    assert [s.id for s in plan.students] == [S1, S2, S3]
    assert [(e.chair_id, e.student_id) for e in plan.entries] == [(CHAIR_A, S1)]
    assert plan.taken == ((TODAY, MORNING, CHAIR_B, OTHER_COURSE),)
    assert plan.busy == ((TODAY, LATE, S2),)
    assert {c.id for c in plan.courses} == {7, OTHER_COURSE}
    assert plan.course.students_per_chair == 2
    assert plan.can_change


def test_planner_shows_who_is_busy_in_another_clinic_at_that_hour(fakes):
    _elsewhere(fakes, ACROSS, student=S2)

    plan = fakes.distribution().plan(SUPERVISOR, ENDO, 7, TODAY, TOMORROW)

    assert plan.busy == ((TODAY, MORNING, S2), (TODAY, LATE, S2))


def test_planner_scope(fakes):
    assert not fakes.distribution().plan(MANAGER, ENDO, None, TODAY, TODAY).can_change
    assert fakes.distribution().plan(ADMIN, ENDO, None, TODAY, TODAY).can_change
    with pytest.raises(NotFoundError):
        fakes.distribution().plan(OTHER_SUPERVISOR, ENDO, None, TODAY, TODAY)
    assert [c.id for c in fakes.distribution().clinics(SUPERVISOR)] == [ENDO]
    assert {c.id for c in fakes.distribution().clinics(DEAN)} == {ENDO, OTHER_CLINIC}
    assert fakes.distribution().clinics(STUDENT) == ()


def test_clinic_day_grid_matches_the_saved_distribution(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, MORNING, CHAIR_A, S2)])
    fakes.save([(TODAY, LATE, CHAIR_B, S4)], course=OTHER_COURSE)
    rows = {a.student_id: a for a in fakes.facade().assignments_on(ENDO, TODAY)}
    fakes.mark([(rows[S1].id, True)])

    day = fakes.clinic_day().day(SUPERVISOR, ENDO, TODAY)

    cells = {(c.session_id, c.chair_id): c for c in day.cells}
    assert set(cells) == {(MORNING, CHAIR_A), (LATE, CHAIR_B)}
    morning = cells[(MORNING, CHAIR_A)]
    assert morning.course_id == 7
    assert [(s.student_id, s.name_ar, s.present) for s in morning.students] == [
        (S1, "أحمد", True),
        (S2, "بشرى", None),
    ]
    assert cells[(LATE, CHAIR_B)].course_id == OTHER_COURSE
    with pytest.raises(NotFoundError):
        fakes.clinic_day().day(OTHER_SUPERVISOR, ENDO, TODAY)


def test_schedule_returns_only_my_own_chairs(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, MORNING, CHAIR_A, S2)])
    fakes.save([(TOMORROW, LATE, CHAIR_B, S1)])

    mine = fakes.schedule().schedule(STUDENT)

    assert [(e.day, e.session_id, e.chair_display_name, e.course_code) for e in mine] == [
        (TODAY, MORNING, "A1", "ENDO"),
        (TOMORROW, LATE, "2", "ENDO"),
    ]
    assert {e.student_id for e in mine} == {S1}
    assert mine[0].session_name_en == "First"
    assert fakes.schedule().schedule(STUDENT, TOMORROW)[0].day == TOMORROW


def test_schedule_of_a_supervisor_is_their_clinics_day(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])

    assert [e.student_id for e in fakes.schedule().schedule(SUPERVISOR)] == [S1]
    assert fakes.schedule().schedule(OTHER_SUPERVISOR) == ()


# --- The live chair board and seating (P1.5b hooks) -----------------------------------------


def _board_states(fakes):
    clinic = next(c for c in fakes.board_query().board(DEAN).clinics if c.id == ENDO)
    return {chair.id: chair.state for chair in clinic.chairs}


def test_board_shows_a_planned_unseated_chair_reserved_and_a_seated_one_busy(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, MORNING, CHAIR_B, S2)])
    fakes.save([(TODAY, LATE, CHAIR_B, S3)])  # another session: not reserved now

    assert _board_states(fakes)[CHAIR_A] == ChairState.RESERVED

    fakes.seat(CHAIR_A, (S1,))
    states = _board_states(fakes)
    assert states[CHAIR_A] == ChairState.BUSY
    assert states[CHAIR_B] == ChairState.RESERVED
    assert states[CHAIR_BROKEN] == ChairState.OUT_OF_SERVICE


def test_board_etag_changes_after_a_distribution_change(fakes):
    before = fakes.board_query().etag(DEAN)
    assert fakes.board_query().etag(DEAN) == before

    fakes.save([(TOMORROW, MORNING, CHAIR_A, S1)])

    assert fakes.board_query().etag(DEAN) != before


def test_seating_a_planned_student_marks_them_present(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, MORNING, CHAIR_B, S2)])

    fakes.seat(CHAIR_A, (S1, S3))  # S3 is not planned: no attendance
    fakes.seat(CHAIR_B, (S2,))

    present = {a.student_id: a.present for a in fakes.facade().assignments_on(ENDO, TODAY)}
    assert present == {S1: True, S2: True}
    assert fakes.audit.actions().count("mark_attendance") == 2


def test_seating_a_planned_student_at_another_chair_still_marks_them_present(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])

    fakes.seat(CHAIR_B, (S1,))

    assert fakes.facade().assignments_on(ENDO, TODAY)[0].present is True


def test_seatable_lists_the_students_planned_now_first(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_B, S3)])
    fakes.save([(TODAY, LATE, CHAIR_A, S2)])  # the late session is not running

    found = fakes.seatable().seatable(SUPERVISOR, ENDO)

    assert [s.id for s in found][:1] == [S3]
    assert {s.id: s.planned_chair_id for s in found} == {S3: CHAIR_B, S1: None, S2: None, S4: None}


def test_nothing_is_reserved_outside_a_session(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])
    fakes.clock.set(IN_MORNING + timedelta(hours=1, minutes=15))  # between the sessions

    assert ChairState.RESERVED not in _board_states(fakes).values()
