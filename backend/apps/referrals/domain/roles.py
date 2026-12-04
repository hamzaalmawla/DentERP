"""The role codes the referrals rules name (accounts owns the roles; these are its codes)."""

from apps.accounts.application.dtos import ADMIN_ROLES

MANAGEMENT = "management"
SUPERVISOR = "supervisor"
STUDENT = "student"

# Who reads every referral (the referral board on the dashboard, read-only).
SEE_ALL = frozenset({*ADMIN_ROLES, MANAGEMENT})
