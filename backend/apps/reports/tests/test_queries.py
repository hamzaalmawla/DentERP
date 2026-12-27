"""Reports query services against in-memory fakes of every facade they read (DB-15, DB-16):
the allowed path, each refusal and the scope of every role."""

from dataclasses import replace
from datetime import UTC, date, datetime, timedelta

import pytest

from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.diagnosis.application.dtos import DiagnosisStatus, DiagnosisSummaryDTO
from apps.maintenance.application.dtos import (
    ChairCheckDTO,
    RoundDTO,
    RoundKind,
    TicketDTO,
    TicketStatus,
)
from apps.referrals.application.dtos import ReferralDTO, ReferralStatus
from apps.reports.application.dtos import CheckResult, HomeFiguresDTO
from apps.scheduling.application.dtos import ChairAssignmentDTO
from apps.workcards.application.dtos import CaseDTO, CaseStatus, StepDTO, StepStatus

from .conftest import (
    ADMIN,
    BROKEN,
    CHAIR_A,
    CHAIR_B,
    COURSE,
    DEAN,
    DIAG,
    ENDO,
    LATE_STUDENT_ID,
    MANAGEMENT,
    MORNING_SESSION,
    NOON_SESSION,
    NOW,
    OTHER,
    OTHER_CHAIR,
    OTHER_STUDENT_ID,
    OUTSIDE_SUPERVISOR,
    RECEPTION,
    SCRATCH,
    STUDENT,
    STUDENT_ID,
    SUPERVISOR,
    SUPERVISOR_ID,
    TECH_ID,
    TODAY,
)

# --- Scope ----------------------------------------------------------------------------------


@pytest.mark.parametrize("actor", [ADMIN, DEAN, MANAGEMENT])
def test_the_system_administrator_and_management_read_every_clinic(fakes, actor):
    assert [c.id for c in fakes.scope().clinics(actor)] == [DIAG, ENDO, OTHER]


def test_a_supervisor_reads_only_their_clinics(fakes):
    assert [c.id for c in fakes.scope().clinics(SUPERVISOR)] == [ENDO]
    with pytest.raises(NotFoundError):
        fakes.scope().clinic(SUPERVISOR, OTHER)


@pytest.mark.parametrize("actor", [RECEPTION, STUDENT])
def test_reception_and_students_read_no_report(fakes, actor):
    with pytest.raises(AccessDeniedError):
        fakes.scope().clinics(actor)


# --- Home figures (DB-16) -----------------------------------------------------------------


def _home_data(fakes):
    from apps.patients.application.dtos import PatientSummaryDTO, Sex

    for pk, day in ((1, TODAY), (2, TODAY), (3, date(2026, 10, 15)), (4, date(2026, 9, 1))):
        fakes.patients.add_patient(
            PatientSummaryDTO(pk, f"2026-{pk}", f"مريض {pk}", Sex.FEMALE), registered_on=day
        )
    fakes.patients.queue = {1: DIAG, 2: DIAG, 3: ENDO}
    for pk, to_clinic, status in (
        (1, ENDO, ReferralStatus.SENT),
        (2, ENDO, ReferralStatus.COMPLETED),
        (3, OTHER, ReferralStatus.ACCEPTED),
    ):
        fakes.referrals.add_referral(
            ReferralDTO(pk, pk, DIAG, to_clinic, SUPERVISOR_ID, status, (pk,), NOW)
        )
    fakes.diagnosis.scope[SUPERVISOR_ID] = {ENDO}
    fakes.diagnosis.add_diagnosis(
        DiagnosisSummaryDTO(7, 1, STUDENT_ID, ENDO, DiagnosisStatus.SUBMITTED, 1)
    )
    fakes.workcards.waiting_steps[SUPERVISOR_ID] = 2
    fakes.workcards.waiting_everywhere = 4


def test_reception_sees_only_patients_and_the_queue(fakes):
    _home_data(fakes)

    figures = fakes.home().figures(RECEPTION)

    assert figures == HomeFiguresDTO(patients_today=2, patients_this_term=3, diagnosis_queue=3)


@pytest.mark.parametrize("actor", [ADMIN, DEAN, MANAGEMENT])
def test_the_administrator_and_management_see_every_clinic(fakes, actor):
    _home_data(fakes)

    figures = fakes.home().figures(actor)

    assert figures == HomeFiguresDTO(
        patients_today=2,
        patients_this_term=3,
        diagnosis_queue=3,
        open_referrals=2,
        approvals_waiting=5,  # every clinic: one diagnosis and four steps
        chairs_out_of_service=2,
    )


def test_a_supervisor_sees_their_own_clinics(fakes):
    _home_data(fakes)

    figures = fakes.home().figures(SUPERVISOR)

    assert figures == HomeFiguresDTO(
        diagnosis_queue=1, open_referrals=1, approvals_waiting=3, chairs_out_of_service=1
    )


def test_a_supervisor_outside_the_clinics_sees_their_own_figures(fakes):
    _home_data(fakes)

    figures = fakes.home().figures(OUTSIDE_SUPERVISOR)

    assert figures == HomeFiguresDTO(
        diagnosis_queue=0, open_referrals=1, approvals_waiting=0, chairs_out_of_service=1
    )


def test_a_supervisor_with_no_clinics_sees_zeros(fakes):
    fakes.academics.scopes.pop(SUPERVISOR_ID)
    _home_data(fakes)

    figures = fakes.home().figures(SUPERVISOR)

    assert figures.diagnosis_queue == 0
    assert figures.chairs_out_of_service == 0


def test_a_role_without_home_gets_no_figures(fakes):
    assert fakes.home().figures(STUDENT) == HomeFiguresDTO()


def test_without_a_current_term_the_term_figure_is_left_out(fakes):
    fakes.setup.term = None

    figures = fakes.home().figures(RECEPTION)

    assert figures.patients_this_term is None
    assert figures.patients_today == 0


# --- Daily clinic report (F8) -------------------------------------------------------------


def _assign(fakes, pk, student, chair, session, present):
    fakes.scheduling.add_assignment(
        ChairAssignmentDTO(pk, TODAY, session, ENDO, chair, COURSE, student, present)
    )


def _approved_step(fakes, pk, student, clinic=ENDO, at=NOW):
    case_id = 100 + pk
    fakes.workcards.cases[case_id] = CaseDTO(case_id, 1, student, 1, 1, clinic, CaseStatus.OPEN)
    fakes.workcards.steps[pk] = StepDTO(
        pk, case_id, 1, 1, StepStatus.APPROVED, student_id=student, approved_at=at
    )


def test_f8_lists_each_student_with_session_chair_attendance_and_steps(fakes):
    _assign(fakes, 1, OTHER_STUDENT_ID, CHAIR_A, NOON_SESSION, None)
    _assign(fakes, 2, STUDENT_ID, CHAIR_A, MORNING_SESSION, True)
    _assign(fakes, 3, OTHER_STUDENT_ID, CHAIR_B, MORNING_SESSION, False)
    _approved_step(fakes, 1, STUDENT_ID)
    _approved_step(fakes, 2, STUDENT_ID)
    _approved_step(fakes, 3, LATE_STUDENT_ID)  # treated without a place in the distribution
    _approved_step(fakes, 4, STUDENT_ID, clinic=OTHER)  # another clinic
    _approved_step(fakes, 5, STUDENT_ID, at=NOW - timedelta(days=1))  # another day

    report = fakes.daily().report(SUPERVISOR, ENDO, TODAY)

    rows = [
        (r.session.en if r.session else None, r.chair, r.student.en, r.present, r.steps_done)
        for r in report.rows
    ]
    assert rows == [
        ("Morning", "A1", "Samer", True, 2),
        ("Morning", "2", "Rana", False, 0),
        ("Noon", "A1", "Rana", None, 0),
        (None, "", "Layla", None, 1),
    ]
    assert report.rows[0].university_id == "2021001"
    assert report.rows[0].course.en == "Endo 4"
    assert (report.students, report.chairs, report.sessions) == (3, 2, 2)
    assert (report.present, report.absent, report.steps_done) == (1, 1, 3)


def test_f8_for_an_empty_day(fakes):
    report = fakes.daily().report(ADMIN, ENDO, TODAY)

    assert report.rows == ()
    assert report.students == 0


def test_f8_of_a_clinic_outside_the_supervisor_scope_is_not_found(fakes):
    with pytest.raises(NotFoundError):
        fakes.daily().report(SUPERVISOR, OTHER, TODAY)


def test_f8_is_refused_to_reception(fakes):
    with pytest.raises(AccessDeniedError):
        fakes.daily().report(RECEPTION, ENDO, TODAY)


# --- Chair status report (F6/F18) ----------------------------------------------------------


def _round(fakes, pk, kind, checks):
    fakes.maintenance.add_round(
        RoundDTO(
            pk,
            ENDO,
            TODAY,
            kind,
            TECH_ID,
            NOW,
            failed_checks=sum(1 for c in checks if not c.ok),
            checks=tuple(checks),
        )
    )


def _ticket(fakes, pk, chair, category, status=TicketStatus.OPEN, at=NOW, clinic=ENDO):
    fakes.maintenance.add_ticket(
        TicketDTO(pk, clinic, chair, category, status, False, at, blocks_chair=category == BROKEN)
    )


def test_chair_status_report_shows_rounds_faults_and_status(fakes):
    _round(
        fakes,
        1,
        RoundKind.MORNING,
        [
            ChairCheckDTO(1, 1, CHAIR_A, 1, True),
            ChairCheckDTO(2, 1, CHAIR_B, 1, False, note="متسخ"),
        ],
    )
    _ticket(fakes, 1, CHAIR_B, BROKEN)
    _ticket(fakes, 2, CHAIR_A, SCRATCH, status=TicketStatus.RESOLVED)
    _ticket(fakes, 3, CHAIR_A, SCRATCH, at=NOW - timedelta(days=2))  # another day
    _ticket(fakes, 4, OTHER_CHAIR, SCRATCH, clinic=OTHER)  # another clinic

    report = fakes.chairs().report(SUPERVISOR, ENDO, TODAY)

    a, b = report.rows
    assert (a.chair, a.morning, a.afternoon, a.in_service) == (
        "A1",
        CheckResult.OK,
        CheckResult.NOT_CHECKED,
        True,
    )
    assert [(f.ticket_id, f.category.en, f.status) for f in a.faults] == [
        (2, "Scratch", "resolved")
    ]
    assert (b.chair, b.morning, b.notes, b.in_service, b.status_reason) == (
        "2",
        CheckResult.FAULT,
        "متسخ",
        False,
        "المضخة معطلة",
    )
    assert [f.blocks_chair for f in b.faults] == [True]
    assert [(r.kind, r.technician.en, r.failed_checks) for r in report.rounds] == [
        ("morning", "Tech", 1)
    ]
    assert (report.faults_reported, report.out_of_service) == (2, 1)


def test_chair_status_report_without_rounds(fakes):
    report = fakes.chairs().report(MANAGEMENT, ENDO, TODAY)

    assert {(r.morning, r.afternoon) for r in report.rows} == {
        (CheckResult.NOT_CHECKED, CheckResult.NOT_CHECKED)
    }
    assert report.rounds == ()


def test_chair_status_report_outside_scope_is_not_found(fakes):
    with pytest.raises(NotFoundError):
        fakes.chairs().report(OUTSIDE_SUPERVISOR, ENDO, TODAY)


# --- Referral statistics ---------------------------------------------------------------------


def _referral(fakes, pk, from_clinic, to_clinic, status, sent_at, accepted_at=None):
    fakes.referrals.add_referral(
        ReferralDTO(
            pk,
            pk,
            from_clinic,
            to_clinic,
            SUPERVISOR_ID,
            status,
            (pk,),
            sent_at,
            accepted_at=accepted_at,
        )
    )


def test_referral_statistics_per_clinic(fakes):
    day = datetime(2026, 11, 20, 8, tzinfo=UTC)
    _referral(fakes, 1, DIAG, ENDO, ReferralStatus.SENT, day)
    _referral(fakes, 2, DIAG, ENDO, ReferralStatus.ASSIGNED, day, day + timedelta(days=2))
    _referral(fakes, 3, DIAG, ENDO, ReferralStatus.COMPLETED, day, day + timedelta(days=1))
    _referral(fakes, 4, DIAG, OTHER, ReferralStatus.REJECTED, day)
    _referral(fakes, 5, DIAG, ENDO, ReferralStatus.SENT, datetime(2026, 9, 1, tzinfo=UTC))

    stats = fakes.referral_statistics().statistics(ADMIN, date(2026, 11, 1), TODAY)

    rows = {r.clinic.id: r for r in stats.rows}
    assert list(rows) == [DIAG, ENDO, OTHER]
    assert (rows[DIAG].received, rows[DIAG].sent) == (0, 4)
    endo = rows[ENDO]
    assert (endo.received, endo.sent, endo.average_days_to_accept) == (3, 0, 1.5)
    assert dict(endo.by_status) == {
        "sent": 1,
        "accepted": 0,
        "assigned": 1,
        "in_treatment": 0,
        "completed": 1,
        "rejected": 0,
    }
    assert dict(rows[OTHER].by_status)["rejected"] == 1


def test_a_supervisor_gets_the_statistics_of_their_clinics(fakes):
    _referral(fakes, 1, DIAG, ENDO, ReferralStatus.SENT, NOW)
    _referral(fakes, 2, DIAG, OTHER, ReferralStatus.SENT, NOW)

    stats = fakes.referral_statistics().statistics(SUPERVISOR, TODAY, TODAY)

    assert [(r.clinic.id, r.received) for r in stats.rows] == [(ENDO, 1)]
    with pytest.raises(NotFoundError):
        fakes.referral_statistics().statistics(SUPERVISOR, TODAY, TODAY, clinic_id=OTHER)


def test_the_default_period_is_the_current_term(fakes):
    assert fakes.referral_statistics().default_period() == (date(2026, 10, 1), TODAY)
    fakes.setup.term = None
    assert fakes.referral_statistics().default_period() == (TODAY - timedelta(days=30), TODAY)


def test_statistics_are_refused_to_reception(fakes):
    with pytest.raises(AccessDeniedError):
        fakes.referral_statistics().statistics(RECEPTION, TODAY, TODAY)


def test_text_picks_the_language():
    from apps.reports.domain.values import Text

    assert Text("عربي", "English").pick(arabic=True) == "عربي"
    assert Text("عربي", "English").pick(arabic=False) == "English"
    assert Text("عربي").pick(arabic=False) == "عربي"
    assert replace(Text("a"), en="b").pick(False) == "b"
