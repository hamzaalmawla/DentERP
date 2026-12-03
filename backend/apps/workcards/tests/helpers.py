"""Values shared by the workcards tests."""

from apps.core.application.dtos import Actor

PASSWORD = "Strong-Pass-2026"

TERM = 1
DIAG_CLINIC, ENDO_CLINIC, OTHER_CLINIC = 20, 30, 99
ENDO_COURSE = 2
ANTERIOR, MOLAR = 9, 10  # case types
ROOT_CANAL = 500  # treatment type → case type ANTERIOR
NUMERIC, PASS_FAIL = 70, 71  # grading schemes, numeric 0 to 10
ACCESS, OBTURATION = 80, 81  # step templates: 1 needs a photo, 2 needs an X-ray
STUDENT, OTHER_STUDENT = 40, 41
ENROLLMENT, OTHER_ENROLLMENT = 5, 6
SUPERVISOR_ID, OTHER_SUPERVISOR_ID, COURSE_SUPERVISOR_ID, DIAG_SUPERVISOR_ID = 50, 51, 52, 53
PATIENT = 3
REFERRAL, PLAN_ITEM = 12, 9
PHOTO, XRAY, OTHER_PHOTO = 100, 101, 102  # media ids

STUDENT_ACTOR = Actor(STUDENT, "student")
OTHER_STUDENT_ACTOR = Actor(OTHER_STUDENT, "student")
SUPERVISOR = Actor(SUPERVISOR_ID, "supervisor")
OTHER_SUPERVISOR = Actor(OTHER_SUPERVISOR_ID, "supervisor")
COURSE_SUPERVISOR = Actor(COURSE_SUPERVISOR_ID, "supervisor")
MANAGEMENT = Actor(2, "management")
RECEPTION = Actor(60, "reception")
