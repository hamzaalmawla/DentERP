"""P1.14: the diagnoses of a patient in the student's record of them (ST-04), and the batch form
of ``can_read_diagnosis`` that media asks (design section 8)."""

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext
from rest_framework.test import APIClient

from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.diagnosis.application.dtos import DiagnosisStatus, PlanItemStatus
from apps.diagnosis.models import Diagnosis, PlanItem
from apps.patients.application.dtos import AssignmentPurpose
from apps.patients.models import PatientAssignment

from .helpers import (
    COURSE_SUPERVISOR,
    MANAGEMENT,
    OTHER_PATIENT,
    OTHER_STUDENT,
    OTHER_STUDENT_ACTOR,
    OTHER_SUPERVISOR,
    PATIENT,
    RECEPTION,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
)

EVERY_ACTOR = (
    STUDENT_ACTOR,
    OTHER_STUDENT_ACTOR,
    SUPERVISOR,
    OTHER_SUPERVISOR,
    COURSE_SUPERVISOR,
    MANAGEMENT,
    RECEPTION,
)


def _ids(fakes, actor=STUDENT_ACTOR, patient_id=PATIENT):
    return [d.id for d in fakes.queries().of_patient(actor, patient_id)]


def _treats(fakes, student_id=OTHER_STUDENT):
    fakes.patients.ensure_assignment(PATIENT, student_id, AssignmentPurpose.TREATMENT)


class TestOfPatient:
    def test_st04_my_diagnoses_newest_first_with_the_plan_and_its_status(self, fakes):
        approved = fakes.approved()
        revision = fakes.create(revise=True)
        item = approved.plan_items[0]
        fakes.facade().mark_plan_items([item.id], PlanItemStatus.REFERRED)

        found = fakes.queries().of_patient(STUDENT_ACTOR, PATIENT)

        assert [(d.id, d.version, d.status) for d in found] == [
            (revision.id, 2, DiagnosisStatus.DRAFT),
            (approved.id, 1, DiagnosisStatus.APPROVED),
        ]
        assert [(i.id, i.status) for i in found[1].plan_items] == [
            (item.id, PlanItemStatus.REFERRED)
        ]

    def test_none_yet(self, fakes):
        assert _ids(fakes) == []

    @pytest.mark.parametrize("state", ["filled", "submitted", "returned"])
    def test_another_students_diagnosis_in_progress_is_left_out(self, fakes, state):
        _treats(fakes)
        if state == "returned":
            fakes.return_(fakes.submitted().id)
        else:
            getattr(fakes, state)()

        assert len(_ids(fakes)) == 1
        assert _ids(fakes, OTHER_STUDENT_ACTOR) == []

    def test_a_student_treating_the_patient_reads_the_approved_ones(self, fakes):
        _treats(fakes)
        approved = fakes.approved()
        fakes.create(revise=True)

        assert _ids(fakes, OTHER_STUDENT_ACTOR) == [approved.id]

    def test_a_patient_who_is_not_mine_is_not_found(self, fakes):
        fakes.approved()

        for actor, patient_id in (
            (OTHER_STUDENT_ACTOR, PATIENT),
            (STUDENT_ACTOR, OTHER_PATIENT),
            (STUDENT_ACTOR, 999),
        ):
            with pytest.raises(NotFoundError):
                _ids(fakes, actor, patient_id)

    def test_br03_not_after_the_assignment_ended_even_what_i_wrote(self, fakes):
        fakes.approved()
        fakes.patients.end_assignments(PATIENT, student_id=STUDENT)

        with pytest.raises(NotFoundError):
            _ids(fakes)

    @pytest.mark.parametrize("actor", [SUPERVISOR, MANAGEMENT, RECEPTION])
    def test_only_students(self, fakes, actor):
        fakes.approved()

        with pytest.raises(AccessDeniedError):
            _ids(fakes, actor)


class TestReadable:
    @pytest.mark.parametrize("state", ["filled", "submitted", "approved"])
    @pytest.mark.parametrize("treats", [False, True])
    def test_it_agrees_with_can_read_for_everyone(self, fakes, state, treats):
        if treats:
            _treats(fakes)
        pk = getattr(fakes, state)().id
        facade = fakes.facade()

        for actor in EVERY_ACTOR:
            expected = {pk} if facade.can_read_diagnosis(actor, pk) else set()
            assert facade.readable_diagnoses(actor, [pk, 999]) == expected, actor

    def test_no_ids_read_nothing(self, fakes):
        assert fakes.facade().readable_diagnoses(STUDENT_ACTOR, []) == frozenset()


# --- Against PostgreSQL ------------------------------------------------------------------------


def _url(world, patient_id=None):
    return f"/api/v1/patients/{patient_id or world.patient.pk}/diagnoses/"


def _diagnosis(world, version, status="approved", student=None):
    row = Diagnosis.objects.create(
        patient=world.patient,
        student=student or world.student,
        clinic=world.clinic,
        status=status,
        version=version,
        diagnosis_text=f"نخر {version}",
    )
    PlanItem.objects.create(
        diagnosis=row,
        treatment_type=world.root_canal,
        department=world.department,
        teeth=[36],
        status="referred",
    )
    return row


@pytest.mark.django_db
class TestApi:
    def test_st04_a_student_reads_the_diagnoses_of_their_patient(self, api_as, world):
        first, second = _diagnosis(world, 1), _diagnosis(world, 2, "draft")
        client = api_as(world.student)

        response = client.get(_url(world))

        assert response.status_code == 200, response.json()
        assert [(d["id"], d["status"]) for d in response.json()] == [
            (second.pk, "draft"),
            (first.pk, "approved"),
        ]
        # The same body as the diagnosis read on its own.
        assert response.json()[1] == client.get(f"/api/v1/diagnoses/{first.pk}/").json()
        [item] = response.json()[1]["plan_items"]
        assert (item["treatment_type_id"], item["teeth"], item["status"]) == (
            world.root_canal.pk,
            [36],
            "referred",
        )

    def test_another_student_gets_404_until_the_patient_is_theirs(self, api_as, world):
        approved = _diagnosis(world, 1)
        _diagnosis(world, 2, "submitted")
        client = api_as(world.other_student)
        assert client.get(_url(world)).status_code == 404

        mine = PatientAssignment.objects.create(
            patient=world.patient, student=world.other_student, purpose="treatment"
        )
        assert [d["id"] for d in client.get(_url(world)).json()] == [approved.pk]

        mine.active = False
        mine.save()
        assert client.get(_url(world)).status_code == 404

    def test_a_missing_or_deactivated_patient_is_404(self, api_as, world):
        client = api_as(world.student)
        assert client.get(_url(world, 99999)).status_code == 404

        world.patient.deactivate()
        assert client.get(_url(world)).status_code == 404

    def test_students_only(self, api_as, world, make_user):
        assert APIClient().get(_url(world)).status_code == 401
        for user in (
            world.supervisor,
            world.reception,
            world.management,
            make_user("tech", "technician"),
        ):
            assert api_as(user).get(_url(world)).status_code == 403, user.username

    def test_the_queries_do_not_grow_with_the_diagnoses(self, api_as, world):
        # Read by a student who wrote none of them: each one needs the assignment check.
        PatientAssignment.objects.create(
            patient=world.patient, student=world.other_student, purpose="treatment"
        )
        client = api_as(world.other_student)
        _diagnosis(world, 1)
        with CaptureQueriesContext(connection) as one:
            assert len(client.get(_url(world)).json()) == 1
        for version in (2, 3, 4):
            _diagnosis(world, version)
        with CaptureQueriesContext(connection) as four:
            assert len(client.get(_url(world)).json()) == 4

        assert len(four.captured_queries) == len(one.captured_queries)
