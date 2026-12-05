"""The role codes the reports rules name (accounts owns the roles; these are its codes)."""

from apps.accounts.application.dtos import ADMIN_ROLES

MANAGEMENT = "management"
RECEPTION = "reception"
SUPERVISOR = "supervisor"

# Who reads every clinic's figures and reports: the system administrator (the super admin and
# the dean) and management (read-only). Supervisors read their own clinics only.
SEE_ALL = frozenset({*ADMIN_ROLES, MANAGEMENT})

# Who opens the report pages (design section 11): reception has no Reports group.
REPORT_READERS = frozenset({*SEE_ALL, SUPERVISOR})

__all__ = ["ADMIN_ROLES", "MANAGEMENT", "RECEPTION", "REPORT_READERS", "SEE_ALL", "SUPERVISOR"]
