"""The ORM adapters against PostgreSQL: the facade the container builds, and the unique and check
constraints of design section 6."""

from datetime import date
from decimal import Decimal

import pytest
from django.core.management import call_command
from django.db import IntegrityError, transaction

from apps.academics import container
from apps.academics.application.services import SaveRecordCommand
from apps.academics.domain.records import Table
from apps.academics.infrastructure.repositories import OrmRecordRepository
from apps.academics.models import (
    Course,
    CourseClinic,
    Enrollment,
    GradingScheme,
    StepTemplate,
    SupervisorScope,
)
from apps.core.application.dtos import Actor
from apps.setup.models import CaseType, Clinic, Department, Term

pytestmark = pytest.mark.django_db


@pytest.fixture
def world(make_user):
    term = Term.objects.create(
        name="2026-2027 Fall",
        start_date=date(2026, 9, 14),
        end_date=date(2027, 1, 29),
        is_current=True,
    )
    department = Department.objects.create(name_ar="اللبية", name_en="Endodontics")
    clinic = Clinic.objects.create(number="2", name_ar="لبية", name_en="Endo", type="treatment")
    case_type = CaseType.objects.create(name_ar="أمامية", name_en="Anterior", kind="clinical")
    admin = make_user("admin", "super_admin")
    student = make_user("2021001", "student", university_id="2021001")
    supervisor = make_user("dr.sami", "supervisor")
    return {
        "term": term,
        "department": department,
        "clinic": clinic,
        "case_type": case_type,
        "admin": Actor(admin.pk, "super_admin"),
        "student": student,
        "supervisor": supervisor,
    }


def _save(world, table, record_id=None, **values) -> int:
    return (
        container.save_record()
        .execute(world["admin"], SaveRecordCommand(table, values, record_id))
        .id
    )


def _course(world, **values) -> int:
    return _save(
        world,
        Table.COURSE,
        code="endo4",
        name_ar="لبية",
        name_en="Endo",
        type="clinical",
        department_id=world["department"].pk,
        term_id=world["term"].pk,
        **values,
    )


def test_the_facade_reads_what_the_services_saved(world):
    course_id = _course(world)
    scheme_id = _save(
        world,
        Table.GRADING_SCHEME,
        name_ar="0-100",
        name_en="0-100",
        type="numeric",
        min_value=0,
        max_value=100,
    )
    _save(world, Table.COURSE_CLINIC, course_id=course_id, clinic_id=world["clinic"].pk)
    _save(
        world,
        Table.CASE_REQUIREMENT,
        course_id=course_id,
        case_type_id=world["case_type"].pk,
        required_count=3,
    )
    for order, case_type in ((1, None), (2, world["case_type"].pk)):
        _save(
            world,
            Table.STEP_TEMPLATE,
            course_id=course_id,
            case_type_id=case_type,
            order=order,
            name_ar="خطوة",
            name_en="Step",
            grading_scheme_id=scheme_id,
            xray_required=True,
        )
    enrollment = _save(world, Table.ENROLLMENT, student_id=world["student"].pk, course_id=course_id)
    _save(world, Table.SUPERVISOR_SCOPE, supervisor_id=world["supervisor"].pk, course_id=course_id)
    academics = container.facade()

    course = academics.get_course(course_id)
    assert (course.code, course.clinic_ids) == ("ENDO4", (world["clinic"].pk,))
    assert [c.id for c in academics.courses_in_clinic(world["clinic"].pk)] == [course_id]
    assert [r.required_count for r in academics.case_requirements(course_id)] == [3]
    assert [s.order for s in academics.step_templates(course_id, world["case_type"].pk)] == [1, 2]
    assert academics.get_grading_scheme(scheme_id).max_value == Decimal(100)
    academics.validate_grade(scheme_id, value=Decimal("99.5"))
    assert academics.get_enrollment(enrollment).term_id == world["term"].pk
    assert [e.id for e in academics.enrollments_of_student(world["student"].pk)] == [enrollment]
    assert academics.supervisor_scope(world["supervisor"].pk).course_ids == {course_id}


def test_records_find_matches_empty_values(world):
    course_id = _course(world)
    scheme = GradingScheme.objects.create(name_ar="ن", name_en="P", type="pass_fail")
    step = StepTemplate.objects.create(
        course_id=course_id, order=1, name_ar="خ", name_en="S", grading_scheme=scheme
    )
    records = OrmRecordRepository()

    assert (
        records.find(
            Table.STEP_TEMPLATE, {"course_id": course_id, "case_type_id": None, "order": 1}
        )
        == step.pk
    )
    assert (
        records.find(Table.STEP_TEMPLATE, {"course_id": course_id, "order": 1}, exclude_id=step.pk)
        is None
    )


class TestConstraints:
    """The database holds the unique rules too, deactivated rows included (design section 6)."""

    def _fails(self, create):
        with pytest.raises(IntegrityError), transaction.atomic():
            create()

    def test_course_code_per_term(self, world):
        course_id = _course(world)
        Course.all_objects.filter(pk=course_id).update(is_active=False)

        self._fails(
            lambda: Course.objects.create(
                code="ENDO4",
                name_ar="ل",
                name_en="E",
                type="clinical",
                department=world["department"],
                term=world["term"],
            )
        )

    def test_students_per_chair_1_to_3(self, world):
        course_id = _course(world)

        self._fails(lambda: Course.all_objects.filter(pk=course_id).update(students_per_chair=4))

    def test_course_clinic_pair(self, world):
        course_id = _course(world)
        CourseClinic.objects.create(course_id=course_id, clinic=world["clinic"])

        self._fails(
            lambda: CourseClinic.objects.create(course_id=course_id, clinic=world["clinic"])
        )

    def test_step_number_with_no_case_type(self, world):
        course_id = _course(world)
        scheme = GradingScheme.objects.create(name_ar="ن", name_en="P", type="pass_fail")
        values = {
            "course_id": course_id,
            "order": 1,
            "name_ar": "خ",
            "name_en": "S",
            "grading_scheme": scheme,
        }
        StepTemplate.objects.create(**values)

        self._fails(lambda: StepTemplate.objects.create(**values))

    def test_enrollment_per_student_course_and_term(self, world):
        course_id = _course(world)
        values = {"student": world["student"], "course_id": course_id, "term": world["term"]}
        Enrollment.objects.create(**values)

        self._fails(lambda: Enrollment.objects.create(**values))

    def test_scope_needs_a_course_or_a_clinic(self, world):
        self._fails(lambda: SupervisorScope.objects.create(supervisor=world["supervisor"]))

    def test_scope_once_with_no_course(self, world):
        values = {"supervisor": world["supervisor"], "clinic": world["clinic"]}
        SupervisorScope.objects.create(**values)

        self._fails(lambda: SupervisorScope.objects.create(**values))

    def test_grading_range(self, world):
        self._fails(
            lambda: GradingScheme.objects.create(
                name_ar="ن", name_en="N", type="numeric", min_value=10, max_value=5
            )
        )


class TestSeedCommand:
    def test_seed_defaults_then_seed_academics_safe_to_run_twice(self, db, capsys):
        call_command("seed_defaults")
        call_command("seed_academics")
        assert "Default academic data loaded." in capsys.readouterr().out

        call_command("seed_academics")

        assert "nothing changed" in capsys.readouterr().out
        assert set(Course.objects.values_list("code", flat=True)) == {"DIAG", "ENDO"}
        endo = Course.objects.get(code="ENDO")
        assert endo.step_templates.count() == 7
        assert endo.case_requirements.count() == 4
        assert endo.term.is_current

    def test_seed_academics_needs_seed_defaults(self, db):
        from django.core.management.base import CommandError

        with pytest.raises(CommandError, match="seed_defaults"):
            call_command("seed_academics")


def test_list_grading_schemes_active_by_id(db):
    """P1.15: the schemes GET /lookups/ sends, read through the facade the container builds."""
    numeric = GradingScheme.objects.create(
        name_ar="ع", name_en="N", type="numeric", min_value=Decimal("0"), max_value=Decimal("20")
    )
    letters = GradingScheme.objects.create(name_ar="أ", name_en="L", type="code", codes=["A", "B"])
    GradingScheme.objects.create(name_ar="ق", name_en="Old", type="pass_fail", is_active=False)

    schemes = container.facade().list_grading_schemes()

    assert [s.id for s in schemes] == [numeric.pk, letters.pk]
    assert (schemes[0].min_value, schemes[0].max_value, schemes[0].codes) == (
        Decimal("0.00"),
        Decimal("20.00"),
        (),
    )
    assert (schemes[1].min_value, schemes[1].codes) == (None, ("A", "B"))


def test_p1_14_courses_by_id_in_one_read(world, django_assert_num_queries):
    values = {
        "name_ar": "لبية",
        "name_en": "Endo",
        "type": "clinical",
        "department": world["department"],
        "term": world["term"],
    }
    first, second, gone = (Course.objects.create(code=code, **values) for code in ("A", "B", "C"))
    CourseClinic.objects.create(course=first, clinic=world["clinic"])
    gone.deactivate()

    with django_assert_num_queries(2):  # the courses, their clinics
        found = container.facade().get_courses([first.pk, second.pk, gone.pk])

    assert {pk: c.name_en for pk, c in found.items()} == {first.pk: "Endo", second.pk: "Endo"}
    assert found[first.pk].clinic_ids == (world["clinic"].pk,)
