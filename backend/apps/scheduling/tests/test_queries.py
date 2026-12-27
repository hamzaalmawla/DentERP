"""The live chair board, the supervisor's chair table and the seatable students (P1.5b:
DB-22, DB-24, SV-15) with in-memory fakes."""

from dataclasses import fields, replace

import pytest

from apps.academics.application.dtos import EnrollmentDTO
from apps.core.domain.errors import NotFoundError
from apps.scheduling.application.dtos import BoardChairDTO, ChairState
from apps.setup.application.dtos import ChairDTO, ChairStatus, ClinicDTO, ClinicType

from .conftest import (
    ADMIN,
    ADMIN_ID,
    BETWEEN_SESSIONS,
    CHAIR_A,
    CHAIR_B,
    CHAIR_BROKEN,
    COURSE,
    DEAN,
    ENDO,
    MANAGER,
    MANAGER_ID,
    MORNING,
    OTHER_CLINIC,
    OTHER_COURSE,
    OTHER_SUPERVISOR,
    OUTSIDER,
    S1,
    S2,
    S3,
    S4,
    SUPERVISOR,
)


def _endo(board):
    return next(clinic for clinic in board.clinics if clinic.id == ENDO)


def _states(clinic) -> dict[int, ChairState]:
    return {chair.id: chair.state for chair in clinic.chairs}


def test_board_states_counts_and_session(fakes):
    fakes.seat(CHAIR_A, (S1, S2))

    clinic = _endo(fakes.board_query().board(DEAN))

    assert _states(clinic) == {
        CHAIR_A: ChairState.BUSY,
        CHAIR_B: ChairState.AVAILABLE,
        CHAIR_BROKEN: ChairState.OUT_OF_SERVICE,
    }
    assert (clinic.count(ChairState.BUSY), clinic.count(ChairState.AVAILABLE)) == (1, 1)
    assert clinic.count(ChairState.OUT_OF_SERVICE) == 1
    assert clinic.count(ChairState.RESERVED) == 0  # nothing planned
    assert (clinic.session_id, clinic.closed, clinic.session_name_en) == (MORNING, False, "First")


def test_board_busy_chair_shows_students_and_who_seated_them(fakes):
    fakes.seat(CHAIR_A, (S1, S2))

    chair = next(c for c in _endo(fakes.board_query().board(DEAN)).chairs if c.id == CHAIR_A)

    assert [s.name_ar for s in chair.students] == ["أحمد", "بشرى"]
    assert chair.students[0].university_id == "2021001"
    assert chair.seated_by_name_ar == "د. مشرف"
    assert chair.seated_at is not None
    assert (chair.display_name, chair.layout_row, chair.layout_col) == ("A1", 1, 1)


def test_board_out_of_service_shows_reason_and_since(fakes):
    chair = next(c for c in _endo(fakes.board_query().board(DEAN)).chairs if c.id == CHAIR_BROKEN)

    assert chair.status_reason == "Suction pump"
    assert chair.status_since is not None
    assert chair.display_name == "3"  # no label: the number


def test_out_of_service_wins_over_busy(fakes):
    fakes.seat(CHAIR_A, (S1,))
    fakes.setup.set_chair_status(
        CHAIR_A, ChairStatus.OUT_OF_SERVICE, reason="Light", by_user_id=None
    )

    assert _states(_endo(fakes.board_query().board(DEAN)))[CHAIR_A] == ChairState.OUT_OF_SERVICE


def test_board_clinics_by_number_and_closed_outside_sessions(fakes):
    fakes.setup.add_clinic(ClinicDTO(30, "10", "عاشرة", "Tenth", ClinicType.TREATMENT, None))
    fakes.setup.add_chair(ChairDTO(300, 30, 1, ChairStatus.IN_SERVICE))
    fakes.clock.set(BETWEEN_SESSIONS)

    board = fakes.board_query().board(DEAN)

    assert [c.number for c in board.clinics] == ["2", "9", "10"]
    assert all(clinic.closed for clinic in board.clinics)


def test_board_has_no_patient_fields():
    names = {f.name for f in fields(BoardChairDTO)}
    assert not {n for n in names if "patient" in n}


@pytest.mark.parametrize("actor", [ADMIN, MANAGER, SUPERVISOR])
def test_board_refused_without_a_grant(fakes, actor):
    with pytest.raises(NotFoundError):
        fakes.board_query().board(actor)
    with pytest.raises(NotFoundError):
        fakes.board_query().etag(actor)


@pytest.mark.parametrize(("actor", "user_id"), [(ADMIN, ADMIN_ID), (MANAGER, MANAGER_ID)])
def test_board_allowed_after_grant_refused_after_revoke(fakes, actor, user_id):
    fakes.grant(user_id)
    assert fakes.board_query().board(actor).clinics

    fakes.revoke(user_id)
    with pytest.raises(NotFoundError):
        fakes.board_query().board(actor)


def test_etag_changes_after_seat_free_status_and_layout(fakes):
    query = fakes.board_query()
    tags = [query.etag(DEAN)]
    assert query.etag(DEAN) == tags[0]  # stable while nothing changes

    fakes.seat(CHAIR_A, (S1,))
    tags.append(query.etag(DEAN))
    fakes.free(CHAIR_A)
    tags.append(query.etag(DEAN))
    fakes.setup.set_chair_status(CHAIR_B, ChairStatus.OUT_OF_SERVICE, reason="x", by_user_id=None)
    tags.append(query.etag(DEAN))
    fakes.setup.touch_layout()
    tags.append(query.etag(DEAN))
    fakes.clock.set(BETWEEN_SESSIONS)  # the session ended
    tags.append(query.etag(DEAN))

    assert len(set(tags)) == len(tags)


# --- Supervisor's chairs now ----------------------------------------------------------------


def test_chairs_now_for_the_supervisor(fakes):
    fakes.seat(CHAIR_A, (S1,))

    clinic = fakes.chairs_now().chairs_now(SUPERVISOR, ENDO)

    assert clinic.id == ENDO
    assert _states(clinic)[CHAIR_A] == ChairState.BUSY


@pytest.mark.parametrize(
    ("actor", "clinic_id"),
    [(OTHER_SUPERVISOR, ENDO), (SUPERVISOR, OTHER_CLINIC), (ADMIN, ENDO), (DEAN, ENDO)],
)
def test_chairs_now_outside_the_scope(fakes, actor, clinic_id):
    with pytest.raises(NotFoundError):
        fakes.chairs_now().chairs_now(actor, clinic_id)


# --- Seatable students ----------------------------------------------------------------------


def test_seatable_lists_course_students_and_where_they_sit(fakes):
    fakes.seat(CHAIR_A, (S2,))

    found = fakes.seatable().seatable(SUPERVISOR, ENDO)

    # S4 is in the clinic's second course (P1.8 fixture).
    assert [s.id for s in found] == [S1, S2, S3, S4]
    assert all(s.in_clinic_course for s in found)
    assert {s.id: s.chair_id for s in found}[S2] == CHAIR_A


def test_seatable_search_adds_other_students(fakes):
    found = fakes.seatable().seatable(SUPERVISOR, ENDO, "2022")

    assert [(s.id, s.in_clinic_course) for s in found] == [(OUTSIDER, False)]


def test_seatable_says_how_many_students_the_course_allows_at_a_chair(fakes):
    """Gap G15: the app warns when more students are chosen, or one of no course here."""
    course = fakes.academics.courses[COURSE]
    fakes.academics.add_course(replace(course, students_per_chair=1))

    found = {s.id: s for s in fakes.seatable().seatable(SUPERVISOR, ENDO, "202")}

    other = fakes.academics.courses[OTHER_COURSE].students_per_chair
    assert found[S1].students_per_chair == 1
    assert found[S4].students_per_chair == other
    assert found[OUTSIDER].students_per_chair is None


def test_seatable_a_student_of_two_courses_gets_the_larger_number(fakes):
    fakes.academics.add_course(replace(fakes.academics.courses[COURSE], students_per_chair=1))
    fakes.academics.add_course(replace(fakes.academics.courses[OTHER_COURSE], students_per_chair=3))
    fakes.academics.add_enrollment(EnrollmentDTO(190, S1, OTHER_COURSE, 1))

    found = {s.id: s for s in fakes.seatable().seatable(SUPERVISOR, ENDO)}

    assert found[S1].students_per_chair == 3


def test_seatable_search_filters_course_students_by_name(fakes):
    found = fakes.seatable().seatable(SUPERVISOR, ENDO, "جود")

    assert [s.id for s in found] == [S3]


def test_seatable_outside_the_scope(fakes):
    with pytest.raises(NotFoundError):
        fakes.seatable().seatable(OTHER_SUPERVISOR, ENDO)


def _blocking_ticket(fakes, ticket_id, chair_id, opened_at):
    from apps.maintenance.application.dtos import TicketDTO, TicketStatus
    from apps.setup.application.dtos import FaultCategoryDTO

    fakes.setup.add_fault_category(FaultCategoryDTO(5, "عطل", "Broken", True))
    return fakes.maintenance.add_ticket(
        TicketDTO(
            ticket_id,
            ENDO,
            chair_id,
            5,
            TicketStatus.OPEN,
            False,
            opened_at,
            blocks_chair=True,
        )
    )


def test_board_shows_the_blocking_ticket_as_the_reason(fakes):
    """P1.9: an out-of-service chair with an open blocking ticket shows the ticket and its
    fault category; its time is the ticket's."""
    fakes.setup.set_chair_status(CHAIR_B, ChairStatus.OUT_OF_SERVICE, reason="#7", by_user_id=None)
    ticket = _blocking_ticket(fakes, 7, CHAIR_B, fakes.clock.now())

    board = fakes.board_query().board(DEAN)
    chair = next(c for clinic in board.clinics for c in clinic.chairs if c.id == CHAIR_B)

    assert (chair.ticket_id, chair.fault_name_ar, chair.fault_name_en) == (7, "عطل", "Broken")
    assert chair.status_since == ticket.opened_at


def test_etag_changes_when_a_blocking_ticket_changes(fakes):
    from dataclasses import replace

    from apps.maintenance.application.dtos import TicketStatus

    fakes.setup.set_chair_status(CHAIR_B, ChairStatus.OUT_OF_SERVICE, reason="x", by_user_id=None)
    query = fakes.board_query()
    before = query.etag(DEAN)
    ticket = _blocking_ticket(fakes, 7, CHAIR_B, fakes.clock.now())
    opened = query.etag(DEAN)
    fakes.maintenance.tickets[7] = replace(ticket, status=TicketStatus.RESOLVED)

    assert before != opened
    assert query.etag(DEAN) == before
