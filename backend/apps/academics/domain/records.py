"""The academic records and their rules (SRS section 4, design section 6, DB-03 to DB-07).

Every record the super admin edits in the Academic setup screens is described here once: the
values it holds, how each value is checked (``clean``), which values must be unique, which
values never change after the record is created, and which records its values point to. The
services apply these rules the same way for every table, so the dashboard, the Excel import and
the seed command cannot save a record that breaks them (as setup does, P1.1 #1).

Values are plain Python (``str``, ``int``, ``bool``, ``Decimal``, ``list``, ``None``); a
reference to another record is its id, under a name ending in ``_id``.
"""

from collections.abc import Callable, Mapping
from dataclasses import dataclass
from decimal import Decimal
from enum import StrEnum
from typing import Any

from apps.core.domain.i18n import _

from .errors import InvalidValueError
from .grading import as_decimal
from .values import CourseType, GradingType

Values = dict[str, Any]


class Table(StrEnum):
    COURSE = "course"
    COURSE_CLINIC = "course_clinic"
    CASE_REQUIREMENT = "case_requirement"
    GRADING_SCHEME = "grading_scheme"
    STEP_TEMPLATE = "step_template"
    ENROLLMENT = "enrollment"
    SUPERVISOR_SCOPE = "supervisor_scope"


# The audit log names records "app_label.ModelName".
MODEL_NAMES: Mapping[Table, str] = {
    Table.COURSE: "academics.Course",
    Table.COURSE_CLINIC: "academics.CourseClinic",
    Table.CASE_REQUIREMENT: "academics.CaseRequirement",
    Table.GRADING_SCHEME: "academics.GradingScheme",
    Table.STEP_TEMPLATE: "academics.StepTemplate",
    Table.ENROLLMENT: "academics.Enrollment",
    Table.SUPERVISOR_SCOPE: "academics.SupervisorScope",
}

MIN_STUDENTS_PER_CHAIR = 1
MAX_STUDENTS_PER_CHAIR = 3


# --- Checking one value ---------------------------------------------------------------


def _text(values: Mapping[str, Any], field: str, *, max_length: int) -> str:
    text = str(values.get(field) or "").strip()
    if len(text) > max_length:
        raise InvalidValueError(
            "too_long",
            _("This value is too long (%(max)s characters at most)."),
            field,
            max=max_length,
        )
    return text


def _required_text(values: Mapping[str, Any], field: str, *, max_length: int = 150) -> str:
    text = _text(values, field, max_length=max_length)
    if not text:
        raise InvalidValueError("value_required", _("This value is required."), field)
    return text


def _choice[E: StrEnum](values: Mapping[str, Any], field: str, choices: type[E]) -> E:
    try:
        return choices(values.get(field))
    except ValueError:
        raise InvalidValueError(
            "choice_invalid", _("Choose one of the listed values."), field
        ) from None


def _whole_number(
    values: Mapping[str, Any], field: str, *, minimum: int, maximum: int, default: int | None = None
) -> int:
    value = values.get(field, default)
    if isinstance(value, bool) or not isinstance(value, int) or not minimum <= value <= maximum:
        raise InvalidValueError(
            "number_invalid",
            _("Enter a whole number from %(minimum)s to %(maximum)s."),
            field,
            minimum=minimum,
            maximum=maximum,
        )
    return value


def _reference(values: Mapping[str, Any], field: str, *, required: bool) -> int | None:
    value = values.get(field)
    if value is None or value == "":
        if required:
            raise InvalidValueError("value_required", _("This value is required."), field)
        return None
    if isinstance(value, bool) or not isinstance(value, int):
        raise InvalidValueError("choice_invalid", _("Choose one of the listed values."), field)
    return value


def _flag(values: Mapping[str, Any], field: str) -> bool:
    return bool(values.get(field, False))


def _names(values: Mapping[str, Any]) -> Values:
    """Arabic and English names; both are required (SYS-07)."""
    return {
        "name_ar": _required_text(values, "name_ar"),
        "name_en": _required_text(values, "name_en"),
    }


def _number(values: Mapping[str, Any], field: str) -> Decimal:
    raw = values.get(field)
    if raw is None or raw == "":
        raise InvalidValueError("value_required", _("This value is required."), field)
    number = as_decimal(raw)
    if number is None or abs(number) >= 10**6:
        raise InvalidValueError("number_invalid", _("Enter a number."), field)
    return number


# --- Checking a whole record ----------------------------------------------------------


def _clean_course(values: Mapping[str, Any]) -> Values:
    return {
        "code": _required_text(values, "code", max_length=30).upper(),
        **_names(values),
        "type": _choice(values, "type", CourseType),
        "department_id": _reference(values, "department_id", required=True),
        "term_id": _reference(values, "term_id", required=True),
        "students_per_chair": _whole_number(
            values,
            "students_per_chair",
            minimum=MIN_STUDENTS_PER_CHAIR,
            maximum=MAX_STUDENTS_PER_CHAIR,
            default=MIN_STUDENTS_PER_CHAIR,
        ),
        "any_step_order": _flag(values, "any_step_order"),
    }


def _clean_course_clinic(values: Mapping[str, Any]) -> Values:
    return {
        "course_id": _reference(values, "course_id", required=True),
        "clinic_id": _reference(values, "clinic_id", required=True),
    }


def _clean_case_requirement(values: Mapping[str, Any]) -> Values:
    return {
        "course_id": _reference(values, "course_id", required=True),
        "case_type_id": _reference(values, "case_type_id", required=True),
        "required_count": _whole_number(values, "required_count", minimum=1, maximum=999),
    }


def _clean_codes(values: Mapping[str, Any]) -> list[str]:
    raw = values.get("codes") or []
    if isinstance(raw, str):
        raw = raw.split(",")
    codes: list[str] = []
    for item in raw:
        code = str(item).strip()
        if not code:
            continue
        if len(code) > 20:
            raise InvalidValueError(
                "too_long",
                _("This value is too long (%(max)s characters at most)."),
                "codes",
                max=20,
            )
        if code.casefold() in {c.casefold() for c in codes}:
            raise InvalidValueError(
                "grading_code_repeated", _("Each code may appear only once."), "codes"
            )
        codes.append(code)
    return codes


def _clean_grading_scheme(values: Mapping[str, Any]) -> Values:
    type = _choice(values, "type", GradingType)
    cleaned: Values = {
        **_names(values),
        "type": type,
        "min_value": None,
        "max_value": None,
        "codes": [],
    }
    if type == GradingType.NUMERIC:
        cleaned["min_value"] = _number(values, "min_value")
        cleaned["max_value"] = _number(values, "max_value")
        if cleaned["max_value"] <= cleaned["min_value"]:
            raise InvalidValueError(
                "grading_range_invalid",
                _("The highest score must be greater than the lowest."),
                "max_value",
            )
    elif type == GradingType.CODE:
        cleaned["codes"] = _clean_codes(values)
        if not cleaned["codes"]:
            raise InvalidValueError(
                "grading_codes_required",
                _("Enter the codes, separated by commas (for example A, B, C)."),
                "codes",
            )
    return cleaned


def _clean_step_template(values: Mapping[str, Any]) -> Values:
    return {
        "course_id": _reference(values, "course_id", required=True),
        "case_type_id": _reference(values, "case_type_id", required=False),
        "order": _whole_number(values, "order", minimum=1, maximum=99),
        **_names(values),
        "grading_scheme_id": _reference(values, "grading_scheme_id", required=True),
        "photo_required": _flag(values, "photo_required"),
        "xray_required": _flag(values, "xray_required"),
    }


def _clean_enrollment(values: Mapping[str, Any]) -> Values:
    # The term is the course's term; the service fills it in.
    return {
        "student_id": _reference(values, "student_id", required=True),
        "course_id": _reference(values, "course_id", required=True),
        "term_id": _reference(values, "term_id", required=False),
    }


def _clean_supervisor_scope(values: Mapping[str, Any]) -> Values:
    cleaned = {
        "supervisor_id": _reference(values, "supervisor_id", required=True),
        "course_id": _reference(values, "course_id", required=False),
        "clinic_id": _reference(values, "clinic_id", required=False),
    }
    if cleaned["course_id"] is None and cleaned["clinic_id"] is None:
        raise InvalidValueError(
            "scope_target_required",
            _("Choose a course, a clinic, or both."),
            "course_id",
        )
    return cleaned


_CLEANERS: Mapping[Table, Callable[[Mapping[str, Any]], Values]] = {
    Table.COURSE: _clean_course,
    Table.COURSE_CLINIC: _clean_course_clinic,
    Table.CASE_REQUIREMENT: _clean_case_requirement,
    Table.GRADING_SCHEME: _clean_grading_scheme,
    Table.STEP_TEMPLATE: _clean_step_template,
    Table.ENROLLMENT: _clean_enrollment,
    Table.SUPERVISOR_SCOPE: _clean_supervisor_scope,
}


def clean(table: Table, values: Mapping[str, Any]) -> Values:
    """The record's values, checked and normalised (text stripped, course code upper case, …).

    Raises ``InvalidValueError`` naming the first value that breaks a rule. Values the table
    does not hold are ignored.
    """
    return _CLEANERS[table](values)


# --- Rules across records -------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class UniqueRule:
    """These values together may be used by one record only, active or deactivated (so a
    deactivated record can be activated again without a clash)."""

    fields: tuple[str, ...]
    code: str
    message: str

    @property
    def field(self) -> str:
        return self.fields[-1]


UNIQUE_RULES: Mapping[Table, tuple[UniqueRule, ...]] = {
    Table.COURSE: (
        UniqueRule(
            ("term_id", "code"),
            "course_code_taken",
            _("Another course of this term already has this code (it may be deactivated)."),
        ),
    ),
    Table.COURSE_CLINIC: (
        UniqueRule(
            ("course_id", "clinic_id"),
            "course_clinic_taken",
            _("The course already runs in this clinic (the row may be deactivated)."),
        ),
    ),
    Table.CASE_REQUIREMENT: (
        UniqueRule(
            ("course_id", "case_type_id"),
            "case_requirement_taken",
            _("The course already has a requirement for this case type (it may be deactivated)."),
        ),
    ),
    Table.ENROLLMENT: (
        UniqueRule(
            ("student_id", "course_id", "term_id"),
            "enrollment_taken",
            _("The student is already enrolled in this course this term (it may be deactivated)."),
        ),
    ),
    Table.SUPERVISOR_SCOPE: (
        UniqueRule(
            ("supervisor_id", "course_id", "clinic_id"),
            "supervisor_scope_taken",
            _("The supervisor already has this course and clinic (the row may be deactivated)."),
        ),
    ),
}

STEP_ORDER_TAKEN = "step_order_taken"
STEP_ORDER_TAKEN_MESSAGE = _(
    "The course already has a step with this number for this case type or for every case type "
    "(it may be deactivated)."
)


@dataclass(frozen=True, slots=True)
class Reference:
    """A value that holds the id of an active record: one of this module's tables, or a record
    of another module (``table`` is ``None``; the service asks that module)."""

    field: str
    table: Table | None
    code: str
    message: str


def _course_ref() -> Reference:
    return Reference(
        "course_id",
        Table.COURSE,
        "course_not_found",
        _("The course was not found or is deactivated."),
    )


REFERENCES: Mapping[Table, tuple[Reference, ...]] = {
    Table.COURSE: (
        Reference(
            "department_id",
            None,
            "department_not_found",
            _("The department was not found or is deactivated."),
        ),
        Reference(
            "term_id", None, "term_not_found", _("The term was not found or is deactivated.")
        ),
    ),
    Table.COURSE_CLINIC: (
        _course_ref(),
        Reference(
            "clinic_id", None, "clinic_not_found", _("The clinic was not found or is deactivated.")
        ),
    ),
    Table.CASE_REQUIREMENT: (
        _course_ref(),
        Reference(
            "case_type_id",
            None,
            "case_type_not_found",
            _("The case type was not found or is deactivated."),
        ),
    ),
    Table.STEP_TEMPLATE: (
        _course_ref(),
        Reference(
            "case_type_id",
            None,
            "case_type_not_found",
            _("The case type was not found or is deactivated."),
        ),
        Reference(
            "grading_scheme_id",
            Table.GRADING_SCHEME,
            "grading_scheme_not_found",
            _("The grading scheme was not found or is deactivated."),
        ),
    ),
    Table.ENROLLMENT: (
        Reference(
            "student_id",
            None,
            "student_not_found",
            _("The student was not found, is deactivated or is not a student."),
        ),
        _course_ref(),
    ),
    Table.SUPERVISOR_SCOPE: (
        Reference(
            "supervisor_id",
            None,
            "supervisor_not_found",
            _("The supervisor was not found, is deactivated or is not a supervisor."),
        ),
        _course_ref(),
        Reference(
            "clinic_id", None, "clinic_not_found", _("The clinic was not found or is deactivated.")
        ),
    ),
}

# Values set when a record is created that never change afterwards: a course stays in its term
# (its enrollments and work cards belong to it), a row of a course stays in its course, and an
# enrollment is ended (deactivated), never moved to another student or course.
FIXED_AFTER_CREATE: Mapping[Table, tuple[str, ...]] = {
    Table.COURSE: ("term_id",),
    Table.COURSE_CLINIC: ("course_id",),
    Table.CASE_REQUIREMENT: ("course_id",),
    Table.STEP_TEMPLATE: ("course_id",),
    Table.ENROLLMENT: ("student_id", "course_id", "term_id"),
    Table.SUPERVISOR_SCOPE: ("supervisor_id",),
}
