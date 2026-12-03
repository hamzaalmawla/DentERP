"""The role codes the workcards rules name (accounts owns the roles; these are its codes)."""

from apps.accounts.application.dtos import ADMIN_ROLES

MANAGEMENT = "management"
SUPERVISOR = "supervisor"
STUDENT = "student"

# Who reads every work card (read-only, dashboard). Reception never sees clinical data.
SEE_ALL = frozenset({*ADMIN_ROLES, MANAGEMENT})
