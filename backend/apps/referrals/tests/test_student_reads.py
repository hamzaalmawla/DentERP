"""P1.14: the referrals of a patient in the student's record of them (ST-04)."""

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext
from rest_framework.test import APIClient

from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.patients.application.dtos import AssignmentPurpose, PatientSummaryDTO, Sex
from apps.patients.models import Patient, PatientAssignment
from apps.referrals.application.dtos import ReferralStatus
from apps.referrals.models import Referral, ReferralItem

from .helpers import (
    DIAG_SUPERVISOR,
    MANAGEMENT,
    PATIENT,
    PLAN_ITEM,
    RECEPTION,
    SECOND_ITEM,
    STUDENT,
    STUDENT_ACTOR,
)

OTHER_PATIENT = 4


@pytest.fixture
def mine(fakes):
    """The patient is the student's, with a rejected referral and a newer one just sent."""
    fakes.patients.ensure_assignment(PATIENT, STUDENT, AssignmentPurpose.DIAGNOSIS)
    first = fakes.create(items=(PLAN_ITEM,))
    fakes.reject(first.id)
    fakes.clock.advance(hours=1)
    second = fakes.create(items=(SECOND_ITEM,))
    return first, second


def test_st04_every_referral_of_my_patient_newest_first(fakes, mine):
    first, second = mine

    found = fakes.queries().of_patient(STUDENT_ACTOR, PATIENT)

    assert [(r.id, r.status) for r in found] == [
        (second.id, ReferralStatus.SENT),
        (first.id, ReferralStatus.REJECTED),
    ]


def test_another_patients_referrals_are_left_out(fakes, mine):
    fakes.patients.add_patient(PatientSummaryDTO(OTHER_PATIENT, "2026-000004", "م", Sex.MALE))
    fakes.patients.ensure_assignment(OTHER_PATIENT, STUDENT, AssignmentPurpose.TREATMENT)

    assert fakes.queries().of_patient(STUDENT_ACTOR, OTHER_PATIENT) == ()


def test_br03_a_patient_who_is_not_mine_is_not_found(fakes, mine):
    with pytest.raises(NotFoundError):
        fakes.queries().of_patient(STUDENT_ACTOR, 999)
    fakes.patients.end_assignments(PATIENT, student_id=STUDENT)
    with pytest.raises(NotFoundError):
        fakes.queries().of_patient(STUDENT_ACTOR, PATIENT)


@pytest.mark.parametrize("actor", [DIAG_SUPERVISOR, MANAGEMENT, RECEPTION])
def test_only_students(fakes, mine, actor):
    with pytest.raises(AccessDeniedError):
        fakes.queries().of_patient(actor, PATIENT)


# --- Against PostgreSQL ------------------------------------------------------------------------


def _url(patient):
    return f"/api/v1/patients/{patient.pk}/referrals/"


def _assign(world, student):
    return PatientAssignment.objects.create(
        patient=world.patient, student=student, purpose="treatment"
    )


def _refer(world, item, patient=None, **values):
    from django.utils import timezone

    referral = Referral.objects.create(
        patient=patient or world.patient,
        diagnosis=world.diagnosis,
        from_clinic=world.diag_clinic,
        to_clinic=world.endo_clinic,
        referred_by=world.diag_supervisor,
        status="sent",
        sent_at=timezone.now(),
        procedure="معالجة لبية",
        **values,
    )
    ReferralItem.objects.create(referral=referral, plan_item=item)
    return referral


@pytest.mark.django_db
def test_st04_a_student_reads_the_referrals_of_their_patient(world, api_as):
    stranger = Patient.objects.create(file_no="2026-000002", full_name="مريض ثان", sex="male")
    first, second = _refer(world, world.items[0]), _refer(world, world.items[1])
    _refer(world, world.items[2], patient=stranger)
    _assign(world, world.student)

    response = api_as(world.student).get(_url(world.patient))

    assert response.status_code == 200, response.json()
    assert [r["id"] for r in response.json()] == [second.pk, first.pk]
    row = response.json()[1]
    assert (row["patient_name"], row["status"], row["plan_item_ids"], row["age_days"]) == (
        "مريض أول",
        "sent",
        [world.items[0].pk],
        0,
    )
    # The same body the supervisor reads in the inbox.
    inbox = api_as(world.endo_supervisor).get("/api/v1/referrals/?direction=in").json()
    assert row in inbox


@pytest.mark.django_db
def test_another_student_and_an_ended_assignment_get_404(world, api_as):
    _refer(world, world.items[0])
    mine = _assign(world, world.student)
    client = api_as(world.student)
    assert client.get(_url(world.patient)).status_code == 200
    assert api_as(world.other_student).get(_url(world.patient)).status_code == 404
    assert client.get("/api/v1/patients/99999/referrals/").status_code == 404

    mine.active = False
    mine.save()
    assert client.get(_url(world.patient)).status_code == 404


@pytest.mark.django_db
def test_the_endpoint_is_for_students_only(world, api_as, make_user):
    assert APIClient().get(_url(world.patient)).status_code == 401
    for user in (
        world.diag_supervisor,
        world.management,
        make_user("reception", "reception"),
        make_user("tech", "technician"),
    ):
        assert api_as(user).get(_url(world.patient)).status_code == 403, user.username
    # The supervisors' list stays theirs.
    assert api_as(world.student).get("/api/v1/referrals/").status_code == 403


@pytest.mark.django_db
def test_the_queries_do_not_grow_with_the_referrals(world, api_as):
    _assign(world, world.student)
    client = api_as(world.student)
    _refer(world, world.items[0])
    with CaptureQueriesContext(connection) as one:
        assert len(client.get(_url(world.patient)).json()) == 1
    for item in world.items[1:]:
        _refer(world, item)
    with CaptureQueriesContext(connection) as three:
        assert len(client.get(_url(world.patient)).json()) == 3

    assert len(three.captured_queries) == len(one.captured_queries)
