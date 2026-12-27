"""Who hears that a chair went out of service (gap G10, SYS-03, BR-12)."""

from datetime import timedelta

from apps.core.application.dtos import NotificationTarget

from .conftest import (
    BETWEEN_SESSIONS,
    CHAIR_A,
    CHAIR_B,
    LATE,
    MORNING,
    S1,
    S2,
    S3,
    SUPERVISOR_ID,
    TODAY,
)

TECHNICIAN_ID = 90


def tell(fakes, by=TECHNICIAN_ID, chair=CHAIR_A) -> dict[str, tuple[int, ...]]:
    """The recipients of each notification type."""
    fakes.facade().tell_chair_out(chair, by_user_id=by)
    sent = {n.type: n.recipient_ids for n in fakes.notifier.sent}
    assert len(sent) == len(fakes.notifier.sent)
    return sent


def test_planned_students_and_the_clinics_supervisors_are_told_once(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, LATE, CHAIR_B, S3)])
    fakes.save([(TODAY + timedelta(days=1), MORNING, CHAIR_A, S1)])
    fakes.save([(TODAY + timedelta(days=2), MORNING, CHAIR_A, S2)])

    sent = tell(fakes)

    assert sent == {"chair_out_student": (S1, S2), "chair_out_supervisor": (SUPERVISOR_ID,)}
    student, supervisor = fakes.notifier.sent
    names = {"chair": "A1", "clinic_name_ar": "اللبية", "clinic_name_en": "Endo"}
    assert student.params.items() >= names.items()
    assert supervisor.params.items() >= {**names, "students": 2}.items()
    assert student.target == supervisor.target == NotificationTarget("chair", CHAIR_A)


def test_a_chair_without_a_label_is_named_by_its_number(fakes):
    tell(fakes, chair=CHAIR_B)

    assert fakes.notifier.sent[0].params["chair"] == "2"


def test_the_students_sitting_there_now_are_told(fakes):
    fakes.seat(CHAIR_A, [S3])

    assert tell(fakes)["chair_out_student"] == (S3,)


def test_a_session_that_is_over_does_not_count(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1), (TODAY, LATE, CHAIR_A, S2)])
    fakes.clock.set(BETWEEN_SESSIONS)

    assert tell(fakes)["chair_out_student"] == (S2,)


def test_students_planned_more_than_seven_days_ahead_are_not_told(fakes):
    fakes.save([(TODAY + timedelta(days=7), MORNING, CHAIR_A, S1)])
    fakes.save([(TODAY + timedelta(days=8), MORNING, CHAIR_A, S2)])

    assert tell(fakes)["chair_out_student"] == (S1,)


def test_nobody_planned_only_the_supervisors_are_told(fakes):
    assert tell(fakes) == {"chair_out_supervisor": (SUPERVISOR_ID,)}
    assert fakes.notifier.sent[0].params["students"] == 0


def test_the_person_who_did_it_is_not_told(fakes):
    fakes.save([(TODAY, MORNING, CHAIR_A, S1)])

    assert tell(fakes, by=SUPERVISOR_ID) == {"chair_out_student": (S1,)}
