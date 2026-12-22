"""AcademicsFacadeService with in-memory ports: US-02, BR-05 (eligible students), the supervisor
scope (design section 8) and validate_grade."""

from decimal import Decimal

import pytest

from apps.academics.application.dtos import GradingType
from apps.academics.application.services import SetRecordActiveCommand
from apps.academics.domain.records import Table
from apps.core.domain.errors import DomainError, NotFoundError
from apps.workcards.application.dtos import ProgressDTO, WorkCardProgressDTO

from .helpers import (
    ADMIN,
    ANTERIOR,
    DIAGNOSIS_CLINIC,
    ENDO_CLINIC,
    MOLAR,
    OLD_TERM,
    STUDENT,
    STUDENT_2,
    SUPERVISOR,
    TERM,
    course,
    numeric_scheme,
    us02_course,
)


def _enroll(fakes, student_id, course_id) -> int:
    enrollment = fakes.save(Table.ENROLLMENT, student_id=student_id, course_id=course_id)
    fakes.workcards.enrollments[enrollment] = (student_id, course_id)
    return enrollment


class TestUS02:
    """US-02: a course with 2 case types, a required count for each, 4 steps and a 0-100
    grading type; a student enrolled in it gets a work card showing 0 of the required count."""

    def test_us02_the_course_follows_its_rules(self, fakes):
        ids = us02_course(fakes)
        academics = fakes.facade()

        found = academics.get_course(ids["course"])
        assert (found.code, found.clinic_ids, found.students_per_chair) == (
            "ENDO4",
            (ENDO_CLINIC,),
            1,
        )
        assert {
            (r.case_type_id, r.required_count) for r in academics.case_requirements(found.id)
        } == {
            (ANTERIOR, 3),
            (MOLAR, 2),
        }
        anterior = academics.step_templates(found.id, ANTERIOR)
        assert [(s.order, s.case_type_id) for s in anterior] == [
            (1, None),
            (2, None),
            (3, ANTERIOR),
            (4, None),
        ]
        assert [s.order for s in academics.step_templates(found.id, MOLAR)] == [1, 2, 4]
        assert academics.get_grading_scheme(ids["scheme"]).max_value == Decimal(100)

    def test_us02_an_enrolled_student_shows_0_of_the_required_count(self, fakes):
        ids = us02_course(fakes)
        enrollment = _enroll(fakes, STUDENT, ids["course"])
        # The work card (P1.6) counts the course's requirements; none is done yet.
        requirements = fakes.facade().case_requirements(ids["course"])
        card = fakes.workcards.create_work_card(enrollment)
        fakes.workcards.progress[enrollment] = WorkCardProgressDTO(
            card.id,
            enrollment,
            tuple(ProgressDTO(r.case_type_id, 0, r.required_count) for r in requirements),
        )

        [eligible] = fakes.facade().eligible_students(ENDO_CLINIC)

        assert (eligible.student_id, eligible.enrollment_id) == (STUDENT, enrollment)
        assert (eligible.completed_count, eligible.required_count) == (0, 5)


class TestEligibleStudents:
    """BR-05: only students enrolled, in the term, in a course that runs in the clinic."""

    def test_br05(self, fakes):
        endo = fakes.save(Table.COURSE, **course())
        fakes.save(Table.COURSE_CLINIC, course_id=endo, clinic_id=ENDO_CLINIC)
        other_clinic = fakes.save(Table.COURSE, **course(code="DIAG"))
        fakes.save(Table.COURSE_CLINIC, course_id=other_clinic, clinic_id=DIAGNOSIS_CLINIC)
        last_term = fakes.save(Table.COURSE, **course(term_id=OLD_TERM))
        fakes.save(Table.COURSE_CLINIC, course_id=last_term, clinic_id=ENDO_CLINIC)
        enrolled = _enroll(fakes, STUDENT, endo)
        _enroll(fakes, STUDENT_2, other_clinic)
        _enroll(fakes, STUDENT_2, last_term)

        eligible = fakes.facade().eligible_students(ENDO_CLINIC)

        assert [(e.student_id, e.enrollment_id) for e in eligible] == [(STUDENT, enrolled)]
        assert [
            e.student_id for e in fakes.facade().eligible_students(ENDO_CLINIC, term_id=OLD_TERM)
        ] == [STUDENT_2]

    def test_a_deactivated_enrollment_or_clinic_row_is_left_out(self, fakes):
        endo = fakes.save(Table.COURSE, **course())
        link = fakes.save(Table.COURSE_CLINIC, course_id=endo, clinic_id=ENDO_CLINIC)
        enrollment = _enroll(fakes, STUDENT, endo)
        service = fakes.set_record_active()

        service.execute(ADMIN, SetRecordActiveCommand(Table.ENROLLMENT, enrollment, False))
        assert fakes.facade().eligible_students(ENDO_CLINIC) == ()
        service.execute(ADMIN, SetRecordActiveCommand(Table.ENROLLMENT, enrollment, True))
        service.execute(ADMIN, SetRecordActiveCommand(Table.COURSE_CLINIC, link, False))
        assert fakes.facade().eligible_students(ENDO_CLINIC) == ()

    def test_the_diagnosis_course_makes_students_eligible_there(self, fakes):
        diagnosis = fakes.save(Table.COURSE, **course(code="DIAG"))
        fakes.save(Table.COURSE_CLINIC, course_id=diagnosis, clinic_id=DIAGNOSIS_CLINIC)
        _enroll(fakes, STUDENT, diagnosis)

        [eligible] = fakes.facade().eligible_students(DIAGNOSIS_CLINIC)

        assert (eligible.completed_count, eligible.required_count) == (0, 0)


class TestSupervisorScope:
    @pytest.fixture
    def endo(self, fakes):
        return fakes.save(Table.COURSE, **course())

    def test_by_course(self, fakes, endo):
        fakes.save(Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, course_id=endo)

        scope = fakes.facade().supervisor_scope(SUPERVISOR)

        assert (scope.course_ids, scope.clinic_ids) == ({endo}, frozenset())
        assert scope.covers(course_id=endo)
        assert not scope.covers(clinic_id=ENDO_CLINIC)

    def test_by_clinic(self, fakes):
        fakes.save(Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, clinic_id=ENDO_CLINIC)

        scope = fakes.facade().supervisor_scope(SUPERVISOR)

        assert (scope.course_ids, scope.clinic_ids) == (frozenset(), {ENDO_CLINIC})

    def test_both(self, fakes, endo):
        fakes.save(
            Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, course_id=endo, clinic_id=ENDO_CLINIC
        )
        fakes.save(Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, clinic_id=DIAGNOSIS_CLINIC)

        scope = fakes.facade().supervisor_scope(SUPERVISOR)

        assert scope.course_ids == {endo}
        assert scope.clinic_ids == {ENDO_CLINIC, DIAGNOSIS_CLINIC}

    def test_nobody_else_and_no_deactivated_course(self, fakes, endo):
        fakes.save(Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, course_id=endo)
        fakes.set_record_active().execute(ADMIN, SetRecordActiveCommand(Table.COURSE, endo, False))

        assert fakes.facade().supervisor_scope(SUPERVISOR).course_ids == frozenset()
        assert fakes.facade().supervisor_scope(STUDENT).clinic_ids == frozenset()

    def test_the_clinics_a_supervisor_works_in(self, fakes, endo):
        """P1.4: the scope's clinics and the clinics where the scope's courses run."""
        fakes.save(Table.COURSE_CLINIC, course_id=endo, clinic_id=ENDO_CLINIC)
        fakes.save(Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, course_id=endo)
        fakes.save(Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, clinic_id=DIAGNOSIS_CLINIC)

        assert fakes.facade().supervisor_clinic_ids(SUPERVISOR) == {ENDO_CLINIC, DIAGNOSIS_CLINIC}
        assert fakes.facade().supervisor_clinic_ids(STUDENT) == frozenset()

        fakes.set_record_active().execute(ADMIN, SetRecordActiveCommand(Table.COURSE, endo, False))
        assert fakes.facade().supervisor_clinic_ids(SUPERVISOR) == {DIAGNOSIS_CLINIC}


class TestValidateGrade:
    @pytest.mark.parametrize(
        ("scheme", "good", "bad"),
        [
            (numeric_scheme(), {"value": Decimal(75)}, {"value": Decimal(101)}),
            (numeric_scheme(type="code", codes="A,B,C"), {"code": "B"}, {"code": "D"}),
            (numeric_scheme(type="pass_fail"), {"code": "pass"}, {"code": "excellent"}),
        ],
        ids=[t.value for t in GradingType],
    )
    def test_each_scheme_type(self, fakes, scheme, good, bad):
        scheme_id = fakes.save(Table.GRADING_SCHEME, **scheme)
        academics = fakes.facade()

        academics.validate_grade(scheme_id, **good)
        with pytest.raises(DomainError) as error:
            academics.validate_grade(scheme_id, **bad)
        assert error.value.code == "invalid_grade"

    def test_unknown_scheme(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.facade().validate_grade(99, value=Decimal(1))


class TestReads:
    def test_missing_rows_are_not_found(self, fakes):
        academics = fakes.facade()
        for read in (
            lambda: academics.get_course(9),
            lambda: academics.get_enrollment(9),
            lambda: academics.get_grading_scheme(9),
            lambda: academics.case_requirements(9),
            lambda: academics.step_templates(9, ANTERIOR),
        ):
            with pytest.raises(NotFoundError):
                read()

    def test_p1_14_get_courses_reads_the_active_ones_by_id(self, fakes):
        first, second, gone = (
            fakes.save(Table.COURSE, **course(code=code)) for code in ("A1", "A2", "A3")
        )
        fakes.set_record_active().execute(ADMIN, SetRecordActiveCommand(Table.COURSE, gone, False))

        found = fakes.facade().get_courses([second, first, first, gone, 999])

        assert {pk: c.code for pk, c in found.items()} == {first: "A1", second: "A2"}
        assert found[first] == fakes.facade().get_course(first)
        assert fakes.facade().get_courses([]) == {}

    def test_enrollments_default_to_the_current_term(self, fakes):
        now = fakes.save(Table.COURSE, **course())
        before = fakes.save(Table.COURSE, **course(term_id=OLD_TERM))
        current = _enroll(fakes, STUDENT, now)
        old = _enroll(fakes, STUDENT, before)
        academics = fakes.facade()

        assert [e.id for e in academics.enrollments_of_student(STUDENT)] == [current]
        assert [e.id for e in academics.enrollments_of_student(STUDENT, term_id=OLD_TERM)] == [old]
        assert [e.id for e in academics.enrollments_of_course(now)] == [current]
        assert academics.get_enrollment(current).term_id == TERM

    def test_courses_in_clinic_and_students_per_chair(self, fakes):
        endo = fakes.save(Table.COURSE, **course(students_per_chair=2))
        fakes.save(Table.COURSE_CLINIC, course_id=endo, clinic_id=ENDO_CLINIC)
        academics = fakes.facade()

        assert [c.id for c in academics.courses_in_clinic(ENDO_CLINIC)] == [endo]
        assert academics.courses_in_clinic(DIAGNOSIS_CLINIC) == ()
        assert academics.students_per_chair(endo) == 2


class TestListGradingSchemes:
    """P1.15: the active schemes, for GET /lookups/ (ADR-DS9AA4EBQNDGB)."""

    def test_active_schemes_by_id_with_range_and_codes(self, fakes):
        numeric = fakes.save(Table.GRADING_SCHEME, **numeric_scheme())
        codes = fakes.save(
            Table.GRADING_SCHEME, **numeric_scheme(name_en="Letters", type="code", codes="A,B,C")
        )
        old = fakes.save(Table.GRADING_SCHEME, **numeric_scheme(name_en="Old", type="pass_fail"))
        passed = fakes.save(Table.GRADING_SCHEME, **numeric_scheme(name_en="P", type="pass_fail"))
        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.GRADING_SCHEME, old, False)
        )

        schemes = fakes.facade().list_grading_schemes()

        assert [s.id for s in schemes] == [numeric, codes, passed]
        assert (schemes[0].type, schemes[0].min_value, schemes[0].max_value) == (
            GradingType.NUMERIC,
            Decimal(0),
            Decimal(100),
        )
        assert (schemes[1].type, schemes[1].codes) == (GradingType.CODE, ("A", "B", "C"))
        assert schemes[2].type == GradingType.PASS_FAIL

    def test_none_yet(self, fakes):
        assert tuple(fakes.facade().list_grading_schemes()) == ()
