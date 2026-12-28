"""``seed_demo`` (P1.12 step 1): development and staging only, every part of the demo, made
through the services, and nothing made twice."""

from collections import Counter, defaultdict
from datetime import UTC, datetime
from io import StringIO
from itertools import pairwise

import pytest
from django.core.management import CommandError, call_command

from apps.academics.models import Enrollment, SupervisorScope
from apps.accounts.models import User
from apps.core.models import AuditLog
from apps.diagnosis.models import Diagnosis
from apps.maintenance.models import Round, Ticket
from apps.media.models import MediaFile
from apps.notifications.models import Notification
from apps.patients.models import DiagnosisQueueEntry, Patient
from apps.referrals.models import Referral
from apps.scheduling.models import ChairAssignment, ChairBoardAccess
from apps.setup.models import Chair, Clinic
from apps.workcards.models import Case, StepRecord

pytestmark = pytest.mark.django_db

# 09:00 in Damascus on Tuesday 1 December 2026, in the current term of the default data.
MOMENT = datetime(2026, 12, 1, 6, 0, tzinfo=UTC)


@pytest.fixture(autouse=True)
def frozen_clock(monkeypatch):
    from apps.core import container as core
    from apps.core.testing import FixedClock

    clock = FixedClock(MOMENT)
    monkeypatch.setattr(core, "clock", lambda: clock)
    return clock


def seed() -> str:
    out = StringIO()
    call_command("seed_demo", stdout=out)
    return out.getvalue()


@pytest.fixture
def seeded(django_capture_on_commit_callbacks):
    with django_capture_on_commit_callbacks(execute=True):
        return seed()


def _statuses(queryset) -> Counter:
    return Counter(queryset.values_list("status", flat=True))


def test_refused_outside_development_and_staging(settings):
    settings.DEMO_DATA_ALLOWED = False

    with pytest.raises(CommandError, match="development and staging only"):
        seed()

    assert not Patient.objects.exists()


def test_production_settings_refuse_before_touching_the_database():
    from .test_settings import SERVER_ENV, run_python

    result = run_python("config.settings.prod", SERVER_ENV, "manage.py", "seed_demo")

    assert result.returncode != 0
    assert "development and staging only" in result.stderr


@pytest.mark.parametrize(
    ("module", "allowed"),
    [
        ("config.settings.dev", True),
        ("config.settings.staging", True),
        ("config.settings.prod", False),
    ],
)
def test_demo_data_is_allowed_in_development_and_staging_only(module, allowed):
    from .test_settings import SERVER_ENV, run_python

    script = "import django; from django.conf import settings; django.setup(); "
    script += "print(settings.DEMO_DATA_ALLOWED)"
    result = run_python(module, SERVER_ENV, "-c", script)

    assert result.stdout.strip() == str(allowed), result.stderr


def _users_for_every_role_students_and_supervisors(seeded):
    assert "Demo data loaded" in seeded
    roles = {
        code
        for user in User.objects.filter(username__startswith="demo_")
        for code in user.user_roles.values_list("role__code", flat=True)
    }
    assert {
        "dean",
        "super_admin",
        "management",
        "reception",
        "supervisor",
        "student",
        "technician",
    } <= roles
    students = User.objects.filter(username__startswith="demo_student_")
    assert students.count() == 20
    assert not students.filter(must_change_password=True).exists()
    assert students.first().check_password("Spu-Demo-2026")


def _supervisors_scoped_to_each_clinic_and_students_enrolled(seeded):
    scoped = set(SupervisorScope.objects.values_list("supervisor__username", "clinic__type"))
    assert scoped == {("demo_supervisor", "diagnosis"), ("demo_supervisor_endo", "treatment")}
    endo = Enrollment.objects.filter(course__course_clinics__clinic__type="treatment")
    assert endo.values("student").distinct().count() == 20


def _patients_with_arabic_names(seeded):
    assert Patient.objects.count() == 30
    assert all("؀" <= p.full_name[0] <= "ۿ" for p in Patient.objects.all())
    assert _statuses(DiagnosisQueueEntry.objects)["waiting"] == 4


def _diagnoses_referrals_cases_and_steps_in_each_state(seeded):
    assert set(_statuses(Diagnosis.objects)) == {"draft", "submitted", "returned", "approved"}
    assert set(_statuses(Referral.objects)) >= {
        "sent",
        "accepted",
        "rejected",
        "assigned",
        "in_treatment",
        "completed",
    }
    assert _statuses(Case.objects)["completed"] == 2
    assert set(_statuses(StepRecord.objects)) == {"pending", "submitted", "returned", "approved"}
    assert MediaFile.objects.exists()


def _rounds_tickets_and_chairs(seeded):
    assert Round.objects.count() == 3
    assert set(_statuses(Ticket.objects)) == {"open", "in_progress", "resolved"}
    assert Chair.objects.filter(status="out_of_service").count() == 1


def _nobody_is_in_two_places_at_once():
    planned = defaultdict(list)
    for row in ChairAssignment.objects.select_related("session"):
        planned[row.student_id, row.date].append((row.session.start_time, row.session.end_time))
    clashes = 0
    for hours in planned.values():
        hours.sort()
        clashes += sum(later[0] < earlier[1] for earlier, later in pairwise(hours))
    assert clashes == 0


def _floor_plans_distribution_and_board_grant(seeded):
    for clinic in Clinic.objects.all():
        assert (clinic.layout_rows, clinic.layout_cols) == (3, 4)
        labels = set(clinic.chairs.values_list("label", flat=True))
        assert {"A1", "C4"} <= labels
        assert not clinic.chairs.filter(layout_row__isnull=True).exists()
    assert ChairAssignment.objects.filter(date__gte=MOMENT.date()).count() > 0
    assert set(ChairAssignment.objects.values_list("clinic__type", flat=True)) == {
        "diagnosis",
        "treatment",
    }
    _nobody_is_in_two_places_at_once()
    assert list(ChairBoardAccess.objects.values_list("user__username", flat=True)) == [
        "demo_management"
    ]


def _made_through_the_services_with_audit_and_notifications(seeded):
    actions = set(AuditLog.objects.values_list("model", "action"))
    assert {
        ("patients.Patient", "create"),
        ("diagnosis.Diagnosis", "approve"),
        ("diagnosis.Diagnosis", "return"),
    } <= actions
    types = set(Notification.objects.values_list("type", flat=True))
    assert {
        "patient_assigned",
        "diagnosis_submitted",
        "diagnosis_returned",
        "diagnosis_approved",
        "referral_received",
        "referral_rejected",
        "referral_assigned",
        "step_approved",
        "step_returned",
        "case_completed",
        "ticket_opened",
    } <= types


def test_the_demo_has_every_part(seeded):
    """One seed checked part by part (seeding takes a while, so it runs once here)."""
    _users_for_every_role_students_and_supervisors(seeded)
    _supervisors_scoped_to_each_clinic_and_students_enrolled(seeded)
    _patients_with_arabic_names(seeded)
    _diagnoses_referrals_cases_and_steps_in_each_state(seeded)
    _rounds_tickets_and_chairs(seeded)
    _floor_plans_distribution_and_board_grant(seeded)
    _made_through_the_services_with_audit_and_notifications(seeded)


def test_running_it_twice_makes_no_duplicates(seeded, django_capture_on_commit_callbacks):
    counts = [m.objects.count() for m in (User, Patient, Diagnosis, Referral, Case, Ticket)]

    with django_capture_on_commit_callbacks(execute=True):
        again = seed()

    assert "already loaded" in again
    assert [m.objects.count() for m in (User, Patient, Diagnosis, Referral, Case, Ticket)] == (
        counts
    )
