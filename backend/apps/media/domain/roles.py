"""The role codes the media rules name (accounts owns the roles; these are its codes)."""

STUDENT = "student"
SUPERVISOR = "supervisor"
TECHNICIAN = "technician"

# Who uploads photos and X-rays and reads them in the app (design section 7).
UPLOADERS = frozenset({STUDENT, SUPERVISOR, TECHNICIAN})
