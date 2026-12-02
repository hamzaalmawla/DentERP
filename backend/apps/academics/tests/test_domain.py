"""The academic record rules and the grading rule (domain only, no database)."""

from decimal import Decimal

import pytest

from apps.academics.domain.errors import InvalidValueError
from apps.academics.domain.grading import check_grade
from apps.academics.domain.records import Table, clean
from apps.academics.domain.values import CourseType, GradingType
from apps.core.domain.errors import DomainError

from .helpers import course, numeric_scheme


def _error(table, values) -> InvalidValueError:
    with pytest.raises(InvalidValueError) as error:
        clean(table, values)
    return error.value


class TestCourse:
    def test_values_are_normalised(self):
        cleaned = clean(Table.COURSE, course(code=" endo4 ", any_step_order=1))

        assert cleaned["code"] == "ENDO4"
        assert cleaned["type"] == CourseType.CLINICAL
        assert cleaned["any_step_order"] is True

    @pytest.mark.parametrize("count", [0, 4, "2", True])
    def test_students_per_chair_is_1_to_3(self, count):
        error = _error(Table.COURSE, course(students_per_chair=count))

        assert (error.code, error.details["field"]) == ("number_invalid", "students_per_chair")

    @pytest.mark.parametrize("field", ["code", "name_ar", "name_en", "department_id", "term_id"])
    def test_required_values(self, field):
        error = _error(Table.COURSE, course(**{field: None}))

        assert (error.code, error.details["field"]) == ("value_required", field)

    def test_type_is_clinical_or_lab(self):
        assert _error(Table.COURSE, course(type="seminar")).code == "choice_invalid"


class TestGradingScheme:
    def test_numeric_needs_a_range(self):
        cleaned = clean(Table.GRADING_SCHEME, numeric_scheme())

        assert (cleaned["min_value"], cleaned["max_value"]) == (Decimal(0), Decimal(100))
        assert cleaned["codes"] == []

    def test_highest_score_above_lowest(self):
        error = _error(Table.GRADING_SCHEME, numeric_scheme(min_value=50, max_value=50))

        assert (error.code, error.details["field"]) == ("grading_range_invalid", "max_value")

    def test_numeric_without_a_number(self):
        error = _error(Table.GRADING_SCHEME, numeric_scheme(max_value="many"))

        assert (error.code, error.details["field"]) == ("number_invalid", "max_value")

    def test_code_list_from_text(self):
        cleaned = clean(
            Table.GRADING_SCHEME, numeric_scheme(type="code", codes=" A, B ,C,", min_value=None)
        )

        assert cleaned["codes"] == ["A", "B", "C"]
        assert cleaned["min_value"] is None

    def test_code_list_needs_codes(self):
        error = _error(Table.GRADING_SCHEME, numeric_scheme(type="code", codes=" , "))

        assert error.code == "grading_codes_required"

    def test_a_code_appears_once(self):
        error = _error(Table.GRADING_SCHEME, numeric_scheme(type="code", codes=["A", "a"]))

        assert error.code == "grading_code_repeated"

    def test_pass_fail_holds_no_range(self):
        cleaned = clean(Table.GRADING_SCHEME, numeric_scheme(type="pass_fail"))

        assert (cleaned["min_value"], cleaned["max_value"], cleaned["codes"]) == (None, None, [])


class TestSupervisorScope:
    def test_needs_a_course_or_a_clinic(self):
        error = _error(Table.SUPERVISOR_SCOPE, {"supervisor_id": 5})

        assert error.code == "scope_target_required"

    @pytest.mark.parametrize(
        "target", [{"course_id": 1}, {"clinic_id": 2}, {"course_id": 1, "clinic_id": 2}]
    )
    def test_course_clinic_or_both(self, target):
        assert clean(Table.SUPERVISOR_SCOPE, {"supervisor_id": 5, **target})["supervisor_id"] == 5


def test_step_number_is_1_to_99():
    values = {"course_id": 1, "order": 0, "name_ar": "خطوة", "name_en": "Step"}

    assert _error(Table.STEP_TEMPLATE, {**values, "grading_scheme_id": 1}).details["field"] == (
        "order"
    )


def test_required_count_is_at_least_1():
    values = {"course_id": 1, "case_type_id": 2, "required_count": 0}

    assert _error(Table.CASE_REQUIREMENT, values).code == "number_invalid"


class TestCheckGrade:
    """validate_grade for each scheme type, in and out of range."""

    numeric = {"min_value": Decimal(0), "max_value": Decimal(100), "codes": ()}

    @pytest.mark.parametrize("value", [0, 100, Decimal("72.5"), "88"])
    def test_numeric_in_range(self, value):
        check_grade(GradingType.NUMERIC, value=value, **self.numeric)

    @pytest.mark.parametrize("value", [-1, Decimal("100.01"), None, "A", True])
    def test_numeric_out_of_range(self, value):
        with pytest.raises(DomainError) as error:
            check_grade(GradingType.NUMERIC, value=value, **self.numeric)

        assert error.value.code == "invalid_grade"

    def test_code_in_the_list(self):
        check_grade(GradingType.CODE, min_value=None, max_value=None, codes=("A", "B"), code="b")

    @pytest.mark.parametrize("code", ["C", "", None])
    def test_code_not_in_the_list(self, code):
        with pytest.raises(DomainError):
            check_grade(GradingType.CODE, min_value=None, max_value=None, codes=("A",), code=code)

    @pytest.mark.parametrize("code", ["pass", "fail", "PASS"])
    def test_pass_fail(self, code):
        check_grade(GradingType.PASS_FAIL, min_value=None, max_value=None, codes=(), code=code)

    @pytest.mark.parametrize("code", ["A", None, "passed"])
    def test_pass_fail_refuses_anything_else(self, code):
        with pytest.raises(DomainError):
            check_grade(GradingType.PASS_FAIL, min_value=None, max_value=None, codes=(), code=code)
