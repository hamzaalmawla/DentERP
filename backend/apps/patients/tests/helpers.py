"""Values shared by the patients tests."""

from datetime import date

from apps.core.application.dtos import Actor
from apps.patients.domain.patient import PatientDetails

PASSWORD = "Strong-Pass-2026"

TERM = 1
DIAGNOSIS_CLINIC, ENDO_CLINIC, OTHER_DIAGNOSIS_CLINIC = 20, 21, 22
DIAG_COURSE, ENDO_COURSE = 1, 2
STUDENT, ENDO_STUDENT, LONE_STUDENT = 40, 41, 42  # enrolled in DIAG, in ENDO, in nothing
DIAG_SUPERVISOR, ENDO_SUPERVISOR = 50, 51
RECEPTIONIST = 60

ADMIN = Actor(1, "super_admin")
RECEPTION = Actor(RECEPTIONIST, "reception")
MANAGEMENT = Actor(2, "management")
SUPERVISOR = Actor(DIAG_SUPERVISOR, "supervisor")
OTHER_SUPERVISOR = Actor(ENDO_SUPERVISOR, "supervisor")
STUDENT_ACTOR = Actor(STUDENT, "student")
TECHNICIAN = Actor(3, "technician")


def details(**values) -> PatientDetails:
    return PatientDetails(
        **{
            "full_name": "أحمد محمد العلي",
            "sex": "male",
            "date_of_birth": date(1990, 5, 1),
            "national_id": "01020304050",
            "phone": "0933 123 456",
            "job": "مهندس",
            "address": "دمشق",
            **values,
        }
    )
