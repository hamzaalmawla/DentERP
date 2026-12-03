"""The role codes the workcards rules name (accounts owns the roles; these are its codes)."""

SUPER_ADMIN = "super_admin"
MANAGEMENT = "management"
SUPERVISOR = "supervisor"
STUDENT = "student"

# Who reads every work card (read-only, dashboard). Reception never sees clinical data.
SEE_ALL = frozenset({SUPER_ADMIN, MANAGEMENT})
