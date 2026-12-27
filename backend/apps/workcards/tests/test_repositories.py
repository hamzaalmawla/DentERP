"""The workcards ORM adapters against PostgreSQL (P1.6)."""

import importlib

import pytest
from django.apps import apps as django_apps

from apps.core.domain.errors import ConflictError
from apps.workcards.application.dtos import StepStatus
from apps.workcards.infrastructure.repositories import (
    OrmCaseRepository,
    OrmStepRepository,
    OrmWorkCardRepository,
)
from apps.workcards.models import WorkCard

pytestmark = pytest.mark.django_db


def test_card_numbers_per_term_and_one_per_enrollment(world):
    from apps.academics.models import Enrollment

    other = Enrollment.objects.get(student=world.other_student)
    cards = OrmWorkCardRepository()
    second = cards.create(other.pk, world.other_student.pk, world.course.pk, world.term.pk)
    again = cards.create(other.pk, world.other_student.pk, world.course.pk, world.term.pk)
    assert (world.card.card_no, second.card_no) == ("1", "2")
    assert again == second
    assert [c.id for c in cards.find(term_id=world.term.pk)] == [world.card.id, second.id]
    assert cards.find(student_id=world.student.pk, course_ids=[]) == []


def test_case_reads_the_card_student_and_course(world):
    cases = OrmCaseRepository()
    case = cases.get(world.case.id)
    assert (case.student_id, case.course_id, case.tooth) == (
        world.student.pk,
        world.course.pk,
        11,
    )
    assert cases.open_for(world.patient.pk, world.student.pk) == [case]
    assert cases.count_on_card(world.card.id, world.case_type.pk) == 1
    cases.update(case.id, {"status": "completed"})
    assert cases.completed_counts(world.card.id) == {world.case_type.pk: 1}
    assert cases.open_for(world.patient.pk, world.student.pk) == []


def test_one_case_per_referral(world):
    cases = OrmCaseRepository()
    values = {
        "work_card_id": world.card.id,
        "case_type_id": world.case_type.pk,
        "patient_id": world.patient.pk,
        "clinic_id": world.clinic.pk,
        "referral_id": 77,
        "status": "open",
    }
    assert cases.create(values).referral_id == 77
    assert cases.for_referral(77) is not None
    with pytest.raises(ConflictError) as error:
        cases.create(values)
    assert error.value.code == "case_exists"


def test_steps_copy_the_templates_and_the_queue_reads_by_clinic_or_course(world):
    steps = OrmStepRepository()
    first, second = steps.of_case(world.case.id)
    assert [(s.order, s.name_en, s.photo_required, s.xray_required) for s in (first, second)] == [
        (1, "Access", True, False),
        (2, "Obturation", False, True),
    ]
    assert steps.waiting(clinic_ids=[world.clinic.pk], course_ids=[]) == []
    assert steps.waiting_count() == 0
    steps.update(first.id, {"status": "submitted", "student_id": world.student.pk})
    assert steps.get(first.id).status == StepStatus.SUBMITTED
    assert steps.waiting_count() == 1
    assert [w.step.id for w in steps.waiting(clinic_ids=[world.clinic.pk], course_ids=[])] == [
        first.id
    ]
    assert [w.step.id for w in steps.waiting(clinic_ids=[], course_ids=[world.course.pk])] == [
        first.id
    ]
    assert steps.waiting(clinic_ids=[999_999], course_ids=[]) == []


def test_migration_gives_cards_to_earlier_enrollments(world):
    from apps.academics.models import Enrollment

    other = Enrollment.objects.get(student=world.other_student)
    assert not WorkCard.objects.filter(enrollment=other).exists()
    migration = importlib.import_module(
        "apps.workcards.migrations.0002_cards_for_existing_enrollments"
    )
    migration.create_cards(django_apps, None)
    migration.create_cards(django_apps, None)  # safe to run twice
    card = WorkCard.objects.get(enrollment=other)
    assert (card.card_no, card.student_id) == ("2", world.other_student.pk)


def test_enrolling_a_student_creates_the_card(world, make_user):
    from apps.academics import container as academics
    from apps.academics.application.services import SaveRecordCommand
    from apps.academics.domain.records import Table
    from apps.core.application.dtos import Actor

    admin = make_user("admin", "super_admin")
    third = make_user("2021003", "student")
    saved = academics.save_record().execute(
        Actor(admin.pk, "super_admin"),
        SaveRecordCommand(Table.ENROLLMENT, {"student_id": third.pk, "course_id": world.course.pk}),
    )
    card = WorkCard.objects.get(enrollment_id=saved.id)
    assert card.student_id == third.pk


def test_approved_on_reads_the_clinic_and_day(world):
    """P1.11: the steps approved on a day in a clinic (F8 report)."""
    from django.utils import timezone

    steps = OrmStepRepository()
    first, second = steps.of_case(world.case.id)
    now = timezone.now()
    steps.update(
        first.id, {"status": "approved", "student_id": world.student.pk, "approved_at": now}
    )
    steps.update(second.id, {"status": "submitted", "student_id": world.student.pk})
    today = timezone.localdate()

    assert [s.id for s in steps.approved_on(world.clinic.pk, today)] == [first.id]
    assert steps.approved_on(world.clinic.pk, today - timezone.timedelta(days=1)) == []
    assert steps.approved_on(999_999, today) == []
