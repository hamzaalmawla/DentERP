"""Values shared by the diagnosis tests."""

from apps.core.application.dtos import Actor

PASSWORD = "Strong-Pass-2026"

TERM = 1
CLINIC, OTHER_CLINIC = 20, 22  # diagnosis clinics
DIAG_COURSE = 1
STUDENT, OTHER_STUDENT = 40, 41
SUPERVISOR_ID, OTHER_SUPERVISOR_ID, COURSE_SUPERVISOR_ID = 50, 51, 52
PATIENT, OTHER_PATIENT = 3, 4

# The F1 lists.
SMOKING, ANTICOAGULANT, MEDICATIONS = 100, 101, 102  # yes/no, yes/no + details (alert), text
CARIES, MISSING = 200, 201  # tooth codes
LIPS, TONGUE = 300, 301  # soft tissue sites
CALCULUS_16 = 400  # index surface, scores 0 to 3
ROOT_CANAL = 500  # treatment type → department 7
ENDO_DEPARTMENT = 7

STUDENT_ACTOR = Actor(STUDENT, "student")
OTHER_STUDENT_ACTOR = Actor(OTHER_STUDENT, "student")
SUPERVISOR = Actor(SUPERVISOR_ID, "supervisor")
OTHER_SUPERVISOR = Actor(OTHER_SUPERVISOR_ID, "supervisor")
COURSE_SUPERVISOR = Actor(COURSE_SUPERVISOR_ID, "supervisor")
MANAGEMENT = Actor(2, "management")
RECEPTION = Actor(60, "reception")
