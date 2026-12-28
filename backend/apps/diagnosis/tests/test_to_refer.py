"""T-CAGWW12G0Z48J (gap G3): the approved diagnoses that still have plan items to refer, so a
patient is not forgotten once their diagnosis leaves the approvals queue (SV-05, US-14)."""

from dataclasses import replace

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext
from rest_framework.test import APIClient

from apps.core.domain.errors import AccessDeniedError
from apps.diagnosis.application.dtos import PlanItemStatus
from apps.diagnosis.infrastructure.repositories import OrmDiagnosisRepository
from apps.diagnosis.models import Diagnosis, PlanItem
from apps.setup.application.dtos import ClinicDTO, ClinicType
from apps.setup.models import Clinic

from .helpers import (
    COURSE_SUPERVISOR,
    ENDO_DEPARTMENT,
    MANAGEMENT,
    OTHER_SUPERVISOR,
    PATIENT,
    RECEPTION,
    STUDENT_ACTOR,
    SUPERVISOR,
)

URL = "/api/v1/diagnoses/to-refer/"


@pytest.fixture
def clinic_for_root_canals(fakes):
    """A treatment clinic of the root canal's department: the item can be referred there."""
    fakes.setup.add_clinic(
        ClinicDTO(30, "7", "اللبية", "Endodontics", ClinicType.TREATMENT, ENDO_DEPARTMENT)
    )


def _ids(fakes, actor=SUPERVISOR):
    return [d.id for d in fakes.to_refer_queries().to_refer(actor)]


@pytest.mark.usefixtures("clinic_for_root_canals")
class TestToRefer:
    def test_sv05_an_approved_diagnosis_with_a_planned_item_is_listed(self, fakes):
        approved = fakes.approved()

        [found] = fakes.to_refer_queries().to_refer(SUPERVISOR)

        assert (found.id, found.patient_id, found.clinic_id) == (
            approved.id,
            PATIENT,
            approved.clinic_id,
        )
        assert (found.patient_name, found.patient_file_no) == ("مريض", "2026-000003")
        assert found.approved_at == approved.approved_at
        assert found.items_to_refer == 1

    @pytest.mark.parametrize("state", ["filled", "submitted"])
    def test_not_before_the_approval(self, fakes, state):
        getattr(fakes, state)()

        assert _ids(fakes) == []

    def test_it_leaves_the_list_once_referred_and_returns_after_a_rejection(self, fakes):
        approved = fakes.approved()
        item = approved.plan_items[0]

        fakes.facade().mark_plan_items([item.id], PlanItemStatus.REFERRED)
        assert _ids(fakes) == []

        # A rejected referral makes its items planned again (SV-06).
        fakes.facade().mark_plan_items([item.id], PlanItemStatus.PLANNED)
        assert _ids(fakes) == [approved.id]

    def test_only_the_new_version_after_a_revision(self, fakes):
        fakes.approved()
        revision = fakes.create(revise=True)
        fakes.submit(revision.id)
        fakes.approve(revision.id)

        assert _ids(fakes) == [revision.id]

    def test_only_the_supervisors_own_clinics(self, fakes):
        approved = fakes.approved()

        assert _ids(fakes, COURSE_SUPERVISOR) == [approved.id]
        assert _ids(fakes, OTHER_SUPERVISOR) == []

    @pytest.mark.parametrize("actor", [STUDENT_ACTOR, MANAGEMENT, RECEPTION])
    def test_only_supervisors(self, fakes, actor):
        fakes.approved()

        with pytest.raises(AccessDeniedError):
            _ids(fakes, actor)


def test_an_item_no_clinic_can_receive_is_not_waiting(fakes):
    """Release 1 has one treatment department: an item of another one could never be referred
    and would stay on the list for ever."""
    fakes.approved()

    assert _ids(fakes) == []


# --- PostgreSQL ------------------------------------------------------------------------------


@pytest.fixture
def treatment_clinic(world):
    return Clinic.objects.create(
        number="7", name_ar="اللبية", name_en="Endo", type="treatment", department=world.department
    )


def _approve(world, *, approved_at="2026-12-20T09:00:00Z", version=1, items=1, clinic=None):
    diagnosis = Diagnosis.objects.create(
        patient=world.patient,
        student=world.student,
        clinic=clinic or world.clinic,
        status="approved",
        version=version,
        approved_at=approved_at,
    )
    for _ in range(items):
        PlanItem.objects.create(
            diagnosis=diagnosis, treatment_type=world.root_canal, department=world.department
        )
    return diagnosis


@pytest.mark.django_db
class TestRepository:
    def _found(self, world, clinic_ids=None):
        found = OrmDiagnosisRepository().to_refer_in(
            clinic_ids or [world.clinic.pk], [world.department.pk]
        )
        return [(summary.id, count) for summary, count in found]

    def test_the_oldest_approval_comes_first_with_its_items(self, world):
        newer = _approve(world, version=2, items=2)
        older = _approve(world, approved_at="2026-12-19T09:00:00Z")

        assert self._found(world) == [(older.pk, 1), (newer.pk, 2)]

    def test_referred_and_removed_items_do_not_count(self, world):
        diagnosis = _approve(world, items=3)
        first, second, _third = diagnosis.plan_items.order_by("id")
        PlanItem.objects.filter(pk=first.pk).update(status="referred")
        second.deactivate()

        assert self._found(world) == [(diagnosis.pk, 1)]

    def test_other_clinics_departments_and_deactivated_diagnoses(self, world):
        _approve(world, clinic=world.other_clinic)
        _approve(world, version=2).deactivate()
        kept = _approve(world, version=3)

        assert self._found(world) == [(kept.pk, 1)]
        assert not OrmDiagnosisRepository().to_refer_in([world.clinic.pk], [])


@pytest.mark.django_db
class TestApi:
    def test_a_supervisor_reads_their_clinics_list(self, api_as, world, treatment_clinic):
        diagnosis = _approve(world)

        response = api_as(world.supervisor).get(URL)

        assert response.status_code == 200, response.json()
        assert response.json() == [
            {
                "id": diagnosis.pk,
                "patient_id": world.patient.pk,
                "patient_name": "مريض أول",
                "patient_file_no": "2026-000001",
                "clinic_id": world.clinic.pk,
                "approved_at": "2026-12-20T09:00:00Z",
                "items_to_refer": 1,
            }
        ]
        assert api_as(world.other_supervisor).get(URL).json() == []

    def test_only_a_supervisor(self, api_as, world):
        assert APIClient().get(URL).status_code == 401
        for user in (world.student, world.management, world.reception):
            assert api_as(user).get(URL).status_code == 403

    def test_the_queries_do_not_grow_with_the_list(self, api_as, world, treatment_clinic):
        client = api_as(world.supervisor)
        _approve(world)
        with CaptureQueriesContext(connection) as one:
            assert len(client.get(URL).json()) == 1
        for version in range(2, 6):
            _approve(world, version=version)
        with CaptureQueriesContext(connection) as many:
            assert len(client.get(URL).json()) == 5

        assert len(many) == len(one)


def test_a_patient_the_facade_does_not_return_has_no_name(fakes, clinic_for_root_canals):
    approved = fakes.approved()
    fakes.store.rows[approved.id] = replace(fakes.store.rows[approved.id], patient_id=999)

    [found] = fakes.to_refer_queries().to_refer(SUPERVISOR)

    assert (found.patient_name, found.patient_file_no) == ("", "")
