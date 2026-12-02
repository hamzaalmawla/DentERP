"""Values shared by the academics tests."""

from apps.academics.domain.records import Table
from apps.core.application.dtos import Actor

PASSWORD = "Strong-Pass-2026"
ADMIN = Actor(user_id=1, role="super_admin")
NOT_ADMINS = [Actor(2, role) for role in ("management", "reception", "supervisor", "student")]

TERM, OLD_TERM = 1, 2
ENDO_DEPARTMENT = 10
DIAGNOSIS_CLINIC, ENDO_CLINIC = 20, 21
ANTERIOR, MOLAR = 30, 31
STUDENT, STUDENT_2, SUPERVISOR = 40, 41, 50


def course(**values) -> dict:
    return {
        "code": "endo4",
        "name_ar": "مداواة الأسنان اللبية",
        "name_en": "Endodontics",
        "type": "clinical",
        "department_id": ENDO_DEPARTMENT,
        "term_id": TERM,
        "students_per_chair": 1,
        **values,
    }


def numeric_scheme(**values) -> dict:
    return {
        "name_ar": "علامة من 0 إلى 100",
        "name_en": "Score 0-100",
        "type": "numeric",
        "min_value": "0",
        "max_value": "100",
        **values,
    }


def us02_course(fakes) -> dict:
    """US-02: a course with 2 case types, a required count for each, 4 steps and a 0-100
    grading scheme, run in the Endodontics clinic. Returns the ids."""
    course_id = fakes.save(Table.COURSE, **course())
    scheme_id = fakes.save(Table.GRADING_SCHEME, **numeric_scheme())
    fakes.save(Table.COURSE_CLINIC, course_id=course_id, clinic_id=21)
    fakes.save(Table.CASE_REQUIREMENT, course_id=course_id, case_type_id=30, required_count=3)
    fakes.save(Table.CASE_REQUIREMENT, course_id=course_id, case_type_id=31, required_count=2)
    steps = [
        (1, None, "X-ray", True, False),
        (2, None, "Access cavity", False, True),
        (3, 30, "Anterior shaping", False, False),
        (4, None, "Obturation", True, False),
    ]
    for order, case_type, name, xray, photo in steps:
        fakes.save(
            Table.STEP_TEMPLATE,
            course_id=course_id,
            case_type_id=case_type,
            order=order,
            name_ar=name,
            name_en=name,
            grading_scheme_id=scheme_id,
            xray_required=xray,
            photo_required=photo,
        )
    return {"course": course_id, "scheme": scheme_id}
