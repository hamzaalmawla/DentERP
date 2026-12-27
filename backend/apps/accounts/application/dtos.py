"""What the accounts services return. Frozen dataclasses, never model instances.

``UserSummaryDTO``, ``StudentRow``, ``StudentImportResult`` and ``ImportOutcome`` are what other
modules read through ``AccountsFacade`` (P1.2).
"""

from dataclasses import dataclass, field
from datetime import datetime
from enum import StrEnum
from typing import Any

from apps.accounts.domain.roles import ADMIN_ROLES, RoleCode

__all__ = [
    "ADMIN_ROLES",  # P1.5b: super admin and dean; other modules check admin rights with it
    "AuthContext",
    "DeviceDTO",
    "ImportOutcome",
    "LoginResult",
    "NewAccount",
    "RoleCode",
    "StudentImportResult",
    "StudentRow",
    "TemporaryPasswordResult",
    "TokenPair",
    "UserDTO",
    "UserDetails",
    "UserSummaryDTO",
    "VerifiedUser",
]


@dataclass(frozen=True, slots=True)
class TokenPair:
    access: str
    refresh: str


@dataclass(frozen=True, slots=True)
class LoginResult:
    """``POST /auth/login/``: the tokens, the roles to choose from and the first-login gate."""

    access: str
    refresh: str
    must_change_password: bool
    roles: tuple[str, ...]


@dataclass(frozen=True, slots=True)
class VerifiedUser:
    """A user whose username and password were accepted (``VerifyCredentials``)."""

    user_id: int
    roles: frozenset[str]
    must_change_password: bool


@dataclass(frozen=True, slots=True)
class AuthContext:
    """What every authenticated request needs to know about its user (read once per request)."""

    user_id: int
    roles: frozenset[str]
    must_change_password: bool


@dataclass(frozen=True, slots=True)
class UserDTO:
    id: int
    username: str
    full_name_ar: str
    full_name_en: str
    phone: str
    university_id: str | None
    roles: tuple[str, ...]
    must_change_password: bool
    locked_until: datetime | None
    last_login: datetime | None
    department_id: int | None = None


@dataclass(frozen=True, slots=True)
class TemporaryPasswordResult:
    """A new account or a reset password. The temporary password is shown once, to the
    administrator, and never stored in clear."""

    user: UserDTO
    temporary_password: str


@dataclass(frozen=True, slots=True)
class DeviceDTO:
    id: int
    platform: str
    last_seen: datetime


@dataclass(frozen=True, slots=True)
class NewAccount:
    """The values of an account about to be created."""

    username: str
    full_name_ar: str
    full_name_en: str
    phone: str
    university_id: str | None
    password_hash: str
    must_change_password: bool
    roles: frozenset[str]
    department_id: int | None = None
    study_year: int | None = None


@dataclass(frozen=True, slots=True)
class UserDetails:
    """The details of a user the administrator can edit (DB-02)."""

    full_name_ar: str
    full_name_en: str
    phone: str
    university_id: str | None
    department_id: int | None = None
    study_year: int | None = None


# --- What other modules read (AccountsFacade) -------------------------------------------


@dataclass(frozen=True, slots=True)
class UserSummaryDTO:
    """An active user as other modules see them: names, university ID and roles."""

    id: int
    username: str
    full_name_ar: str
    full_name_en: str
    university_id: str | None
    roles: frozenset[str] = frozenset()
    study_year: int | None = None


@dataclass(frozen=True, slots=True)
class StudentRow:
    """One row of the student import (SRS section 9): university ID, full name (AR), full name
    (EN), mobile, study year. The university ID is also the student's username."""

    university_id: str
    full_name_ar: str
    full_name_en: str = ""
    phone: str = ""
    study_year: int | None = None


class ImportOutcome(StrEnum):
    CREATED = "created"
    UPDATED = "updated"
    UNCHANGED = "unchanged"
    REJECTED = "rejected"


@dataclass(frozen=True, slots=True)
class StudentImportResult:
    """What happened to one row. A new account's temporary password is not here: it is worked
    out again from the import's key (``AccountsFacade.temporary_passwords``)."""

    university_id: str
    outcome: ImportOutcome
    user_id: int | None = None
    username: str = ""
    error_code: str = ""
    error_message: str = ""
    error_details: dict[str, Any] = field(default_factory=dict)
