"""Gap G14: the open cases whose steps are all approved, so that none is forgotten when the
supervisor leaves the last step without confirming (SV-08, US-16)."""

from dataclasses import replace
from datetime import UTC, datetime, timedelta

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext
from rest_framework.test import APIClient

from apps.academics.application.dtos import SupervisorScopeDTO
from apps.core.application.dtos import Actor
from apps.workcards.infrastructure.repositories import OrmCaseRepository
from apps.workcards.models import Case, StepRecord

from .conftest import NOW
from .helpers import (
    ENDO_CLINIC,
    MANAGEMENT,
    OTHER_SUPERVISOR,
    PATIENT,
    PHOTO,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
)

URL = "/api/v1/cases/to-complete/"


def _ids(fakes, actor=SUPERVISOR):
    return [c.id for c in fakes.queries().cases_to_complete(actor)]


class TestCasesToComplete:
    def test_sv08_a_case_with_every_step_approved_is_listed(self, fakes):
        case = fakes.all_approved()

        [found] = fakes.queries().cases_to_complete(SUPERVISOR)

        last = fakes.steps(case.id)[-1]
        assert (found.id, found.clinic_id, found.tooth) == (case.id, ENDO_CLINIC, case.tooth)
        assert (found.last_step_id, found.approved_at) == (last.id, NOW)
        assert (found.patient_id, found.patient_name, found.patient_file_no) == (
            PATIENT,
            "مريض",
            "2026-000003",
        )
        assert (found.student_id, found.student_name_ar, found.student_name_en) == (
            STUDENT,
            "طالب",
            "Student",
        )

    def test_a_case_with_a_step_left_is_not(self, fakes):
        case = fakes.case()
        assert _ids(fakes) == []

        fakes.submit(fakes.steps(case.id)[0].id, (PHOTO,))
        assert _ids(fakes) == []

    def test_us16_confirming_takes_it_off(self, fakes):
        case = fakes.all_approved()
        fakes.complete(case.id)

        assert _ids(fakes) == []

    def test_a_supervisor_of_the_course_sees_it_too(self, fakes):
        case = fakes.all_approved()
        fakes.academics.set_scope(
            SupervisorScopeDTO(OTHER_SUPERVISOR.user_id, course_ids=frozenset({case.course_id}))
        )

        assert _ids(fakes, OTHER_SUPERVISOR) == [case.id]

    def test_other_supervisors_and_roles_get_none(self, fakes):
        fakes.all_approved()

        for actor in (OTHER_SUPERVISOR, STUDENT_ACTOR, MANAGEMENT):
            assert _ids(fakes, actor) == []

    def test_br07_never_my_own_work(self, fakes):
        case = fakes.all_approved()
        fakes.academics.set_scope(
            SupervisorScopeDTO(STUDENT, clinic_ids=frozenset({case.clinic_id}))
        )

        assert _ids(fakes, Actor(STUDENT, "supervisor")) == []

    def test_a_patient_the_facade_does_not_return_has_no_name(self, fakes):
        case = fakes.all_approved()
        fakes.store.case_rows[case.id]["patient_id"] = 999

        [found] = fakes.queries().cases_to_complete(SUPERVISOR)

        assert (found.patient_name, found.patient_file_no) == ("", "")


def _approve_all(case_id, at="2026-12-20T09:00:00Z"):
    StepRecord.objects.filter(case_id=case_id).update(status="approved", approved_at=at)


def _another_case(world, exercise_no):
    case = Case.objects.get(pk=world.case.id)
    steps = list(StepRecord.objects.filter(case=case).order_by("order"))
    case.pk, case.exercise_no = None, exercise_no
    case._state.adding = True
    case.save()
    for step in steps:
        step.pk, step.case = None, case
        step._state.adding = True
        step.save()
    return case


@pytest.mark.django_db
class TestRepository:
    def _found(self, clinic_ids=(), course_ids=()):
        rows = OrmCaseRepository().ready_to_complete(clinic_ids=clinic_ids, course_ids=course_ids)
        return [case.id for case in rows]

    def test_by_clinic_or_course(self, world):
        _approve_all(world.case.id)

        assert self._found(clinic_ids=[world.clinic.pk]) == [world.case.id]
        assert self._found(course_ids=[world.course.pk]) == [world.case.id]
        assert self._found(clinic_ids=[world.clinic.pk], course_ids=[world.course.pk]) == [
            world.case.id
        ]
        assert self._found() == []

    @pytest.mark.parametrize("status", ["pending", "submitted", "returned"])
    def test_one_step_left_is_enough_to_leave_it_out(self, world, status):
        _approve_all(world.case.id)
        StepRecord.objects.filter(pk=world.steps[0].id).update(status=status)

        assert self._found(clinic_ids=[world.clinic.pk]) == []

    def test_closed_and_deactivated_cases_and_cases_without_steps(self, world):
        completed, deactivated, empty = (_another_case(world, n) for n in (2, 3, 4))
        for case in (completed, deactivated):
            _approve_all(case.pk)
        Case.objects.filter(pk=completed.pk).update(status="completed")
        deactivated.deactivate()
        StepRecord.objects.filter(case=empty).update(is_active=False)

        assert self._found(clinic_ids=[world.clinic.pk]) == []


@pytest.mark.django_db
class TestApi:
    def test_a_supervisor_reads_their_list_oldest_first(self, api_as, world):
        _approve_all(world.case.id, "2026-12-20T09:00:00Z")
        older = _another_case(world, 2)
        _approve_all(older.pk, "2026-12-18T09:00:00Z")

        response = api_as(world.supervisor).get(URL)

        assert response.status_code == 200, response.json()
        assert [c["id"] for c in response.json()] == [older.pk, world.case.id]
        assert response.json()[1] == {
            "id": world.case.id,
            "clinic_id": world.clinic.pk,
            "patient_id": world.patient.pk,
            "patient_name": "مريض أول",
            "patient_file_no": "2026-000001",
            "student_id": world.student.pk,
            "student_name_ar": world.student.full_name_ar,
            "student_name_en": "First student",
            "tooth": 11,
            "last_step_id": world.steps[1].id,
            "approved_at": "2026-12-20T09:00:00Z",
        }
        assert api_as(world.other_supervisor).get(URL).json() == []

    def test_only_a_supervisor(self, api_as, world):
        assert APIClient().get(URL).status_code == 401
        for user in (world.student, world.management):
            assert api_as(user).get(URL).status_code == 403

    def test_the_queries_do_not_grow_with_the_list(self, api_as, world):
        client = api_as(world.supervisor)
        _approve_all(world.case.id)
        with CaptureQueriesContext(connection) as one:
            assert len(client.get(URL).json()) == 1
        for number in range(2, 6):
            _approve_all(_another_case(world, number).pk)
        with CaptureQueriesContext(connection) as many:
            assert len(client.get(URL).json()) == 5

        assert len(many) == len(one)


def test_the_time_is_that_of_the_last_approval(fakes):
    case = fakes.all_approved()
    first, second = fakes.steps(case.id)
    later = datetime(2026, 12, 2, tzinfo=UTC)
    # Any order allowed (BR-06): the first step may be approved last.
    fakes.store.step_rows[first.id] = replace(first, approved_at=later)
    fakes.store.step_rows[second.id] = replace(second, approved_at=later - timedelta(days=1))

    [found] = fakes.queries().cases_to_complete(SUPERVISOR)

    assert (found.last_step_id, found.approved_at) == (second.id, later)
