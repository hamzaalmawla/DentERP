"""The role codes the patients rules name (accounts owns the roles; these are its codes)."""

SUPER_ADMIN = "super_admin"
MANAGEMENT = "management"
RECEPTION = "reception"
SUPERVISOR = "supervisor"
STUDENT = "student"

# Who registers patients, edits their details and sends them to a diagnosis queue (DB-20).
FRONT_DESK = frozenset({RECEPTION, SUPER_ADMIN})
# Who sees every patient's details (design section 8). Reception sees no clinical data.
SEE_ALL = frozenset({SUPER_ADMIN, MANAGEMENT, RECEPTION})
# Who sees a patient's medical alerts (clinical data): never reception.
SEE_CLINICAL = frozenset({SUPER_ADMIN, MANAGEMENT, SUPERVISOR, STUDENT})
