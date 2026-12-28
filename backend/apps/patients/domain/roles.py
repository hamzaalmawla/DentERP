"""The role codes the patients rules name (accounts owns the roles; these are its codes)."""

from apps.accounts.application.dtos import ADMIN_ROLES

MANAGEMENT = "management"
RECEPTION = "reception"
SUPERVISOR = "supervisor"
STUDENT = "student"

# Who registers patients, edits their details and sends them to a diagnosis queue (DB-20).
FRONT_DESK = frozenset({RECEPTION, *ADMIN_ROLES})
# Who takes a patient who left out of a diagnosis queue (DB-20): the front desk in every clinic,
# a supervisor in their own diagnosis clinics.
CANCEL_WAITING = frozenset({*FRONT_DESK, SUPERVISOR})
# Who sees every patient's details (design section 8). Reception sees no clinical data.
SEE_ALL = frozenset({*ADMIN_ROLES, MANAGEMENT, RECEPTION})
# Who sees a patient's medical alerts (clinical data): never reception.
SEE_CLINICAL = frozenset({*ADMIN_ROLES, MANAGEMENT, SUPERVISOR, STUDENT})
