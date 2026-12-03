"""The role codes the scheduling rules name (accounts owns the roles; these are its codes)."""

from apps.accounts.application.dtos import ADMIN_ROLES

DEAN = "dean"
SUPER_ADMIN = "super_admin"
MANAGEMENT = "management"
SUPERVISOR = "supervisor"
STUDENT = "student"

# Who the dean may give access to the live chair board (DB-24).
BOARD_GRANTABLE = frozenset({SUPER_ADMIN, MANAGEMENT})

__all__ = [
    "ADMIN_ROLES",
    "BOARD_GRANTABLE",
    "DEAN",
    "MANAGEMENT",
    "STUDENT",
    "SUPERVISOR",
    "SUPER_ADMIN",
]
