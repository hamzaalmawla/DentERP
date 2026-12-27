"""The ORM adapters against PostgreSQL: the constraints, the section replacement without
deleting rows, and the alert query."""

import pytest
from django.db import IntegrityError, transaction

from apps.core.domain.errors import ConflictError
from apps.diagnosis.application.dtos import (
    DiagnosisStatus,
    HistoryAnswer,
    PlanEntry,
    PlanItemStatus,
    ToothFinding,
)
from apps.diagnosis.infrastructure.repositories import (
    OrmDiagnosisRepository,
    OrmPlanItemRepository,
)
from apps.diagnosis.models import MedicalHistoryAnswer, PlanItem
from apps.diagnosis.models import ToothFinding as ToothRow

pytestmark = pytest.mark.django_db


@pytest.fixture
def repo():
    return OrmDiagnosisRepository()


def _create(repo, world, **values):
    return repo.create(
        {
            "patient_id": world.patient.pk,
            "student_id": world.student.pk,
            "clinic_id": world.clinic.pk,
            "status": "draft",
            "version": 1,
            **values,
        }
    )


def test_br02_one_diagnosis_in_progress_per_patient_in_the_database(repo, world):
    _create(repo, world)

    with pytest.raises(ConflictError, match="diagnosis_in_progress"):
        _create(repo, world, version=2)


def test_an_approved_one_and_one_in_progress_may_coexist(repo, world):
    first = _create(repo, world)
    repo.update(first.id, {"status": "approved"})

    second = _create(repo, world, version=2, previous_id=first.id)

    assert repo.in_progress_for(world.patient.pk).id == second.id
    assert repo.latest_for(world.patient.pk).id == second.id
    assert repo.latest_for(world.patient.pk, status=DiagnosisStatus.APPROVED).id == first.id


def test_an_invalid_tooth_is_refused_by_the_database(repo, world):
    diagnosis = _create(repo, world)

    with pytest.raises(IntegrityError), transaction.atomic():
        ToothRow.objects.create(diagnosis_id=diagnosis.id, tooth=19, code=world.caries)


def test_sections_are_replaced_without_deleting_rows(repo, world):
    diagnosis = _create(repo, world)
    repo.replace_history(
        diagnosis.id,
        [HistoryAnswer(world.smoking.pk, "yes"), HistoryAnswer(world.anticoagulant.pk, "no")],
    )

    repo.replace_history(diagnosis.id, [HistoryAnswer(world.smoking.pk, "no")])
    assert repo.get(diagnosis.id).medical_history == (HistoryAnswer(world.smoking.pk, "no"),)
    assert MedicalHistoryAnswer.all_objects.filter(diagnosis_id=diagnosis.id).count() == 2

    repo.replace_history(
        diagnosis.id,
        [HistoryAnswer(world.smoking.pk, "no"), HistoryAnswer(world.anticoagulant.pk, "yes")],
    )
    assert len(repo.get(diagnosis.id).medical_history) == 2
    assert MedicalHistoryAnswer.all_objects.filter(diagnosis_id=diagnosis.id).count() == 2


def test_several_codes_on_one_tooth(repo, world):
    from apps.setup.models import ToothCode

    missing = ToothCode.objects.create(letter="M", meaning_ar="م", meaning_en="M", color="#000")
    diagnosis = _create(repo, world)

    repo.replace_teeth(
        diagnosis.id, [ToothFinding(36, world.caries.pk), ToothFinding(36, missing.pk)]
    )

    assert len(repo.get(diagnosis.id).tooth_findings) == 2


def test_latest_answers_of_many_patients_in_one_query(repo, world, django_assert_num_queries):
    first = _create(repo, world)
    repo.replace_history(first.id, [HistoryAnswer(world.anticoagulant.pk, "yes", "old")])
    repo.update(first.id, {"status": "approved"})
    second = _create(repo, world, version=2)
    repo.replace_history(second.id, [HistoryAnswer(world.anticoagulant.pk, "yes", "new")])

    with django_assert_num_queries(2):
        answers = repo.latest_answers([world.patient.pk, 999_999])

    assert answers == {world.patient.pk: (HistoryAnswer(world.anticoagulant.pk, "yes", "new"),)}


def test_plan_items_replace_copy_and_sources(repo, world):
    plans = OrmPlanItemRepository()
    diagnosis = _create(repo, world)
    [item] = plans.replace(
        diagnosis.id, [(PlanEntry(world.root_canal.pk, (36,)), world.department.pk)]
    )

    changed = plans.replace(
        diagnosis.id,
        [
            (PlanEntry(world.root_canal.pk, (46,), "", item.id), world.department.pk),
            (PlanEntry(world.root_canal.pk, (11,)), world.department.pk),
        ],
    )
    assert [(i.id == item.id, i.teeth) for i in changed] == [(True, (46,)), (False, (11,))]

    plans.replace(diagnosis.id, [])
    assert plans.of_diagnosis(diagnosis.id) == []
    assert PlanItem.all_objects.filter(diagnosis_id=diagnosis.id).count() == 2

    plans.replace(diagnosis.id, [(PlanEntry(world.root_canal.pk, (21,)), world.department.pk)])
    repo.update(diagnosis.id, {"status": "approved"})
    revision = _create(repo, world, version=2, previous_id=diagnosis.id)
    [copy] = plans.copy(diagnosis.id, revision.id)
    [source] = plans.of_diagnosis(diagnosis.id)
    assert copy.teeth == (21,)
    assert copy.patient_id == world.patient.pk
    assert plans.sources(revision.id) == {copy.id: source.id}

    plans.set_status([source.id], PlanItemStatus.REFERRED)
    assert plans.get_many([source.id])[0].status == PlanItemStatus.REFERRED


def test_the_submitted_ones_of_every_clinic_are_counted(repo, world):
    assert repo.submitted_count() == 0
    _create(repo, world, status="submitted")
    assert repo.submitted_count() == 1
