"""The role codes the maintenance rules name (accounts owns the roles; these are its codes)."""

from apps.accounts.application.dtos import ADMIN_ROLES

TECHNICIAN = "technician"
SUPERVISOR = "supervisor"
MANAGEMENT = "management"

# Who works tickets and sets chair status: technicians, and the system administrator (the
# super admin and the dean hold every right, design section 8).
WORKERS = frozenset({TECHNICIAN, *ADMIN_ROLES})

# Who reports a fault (SV-13): the workers and supervisors (in their clinics).
REPORTERS = frozenset({*WORKERS, SUPERVISOR})

# Who reads every clinic's chairs, rounds and tickets; management read-only (dashboard).
SEE_ALL = frozenset({*WORKERS, MANAGEMENT})

__all__ = [
    "ADMIN_ROLES",
    "MANAGEMENT",
    "REPORTERS",
    "SEE_ALL",
    "SUPERVISOR",
    "TECHNICIAN",
    "WORKERS",
]
