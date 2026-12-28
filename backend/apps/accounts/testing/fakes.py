"""In-memory fakes of the ports in ``apps.accounts.application.ports``.

They keep the same rules as the real adapters (only active users are found, usernames are
never reused, a revoked token stays revoked), so a service behaves the same with either.
"""

import itertools
from collections.abc import Iterable, Mapping, Sequence
from dataclasses import dataclass, field, replace
from datetime import datetime

from apps.accounts.application.dtos import (
    AuthContext,
    DeviceDTO,
    ImportOutcome,
    NewAccount,
    StudentImportResult,
    StudentRow,
    TokenPair,
    UserDetails,
    UserDTO,
    UserSummaryDTO,
)
from apps.accounts.domain.accounts import Account
from apps.accounts.domain.errors import InvalidTokenError
from apps.accounts.domain.roles import ADMIN_ROLES, ALL_ROLES, RoleCode
from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, NotFoundError


@dataclass
class _StoredUser:
    account: Account
    phone: str = ""
    is_active: bool = True
    roles: set[str] = field(default_factory=set)
    department_id: int | None = None
    study_year: int | None = None


class InMemoryAccountRepository:
    def __init__(self) -> None:
        self.users: dict[int, _StoredUser] = {}
        self._ids = itertools.count(1)

    # Test helpers -------------------------------------------------------------------

    def add(
        self,
        username: str = "user",
        *,
        password_hash: str = "hashed:Old-Pass-2026",
        roles: Iterable[str] = ("student",),
        is_active: bool = True,
        **values,
    ) -> Account:
        user_id = next(self._ids)
        phone = values.pop("phone", "")
        department_id = values.pop("department_id", None)
        study_year = values.pop("study_year", None)
        account = Account(id=user_id, username=username, password_hash=password_hash, **values)
        self.users[user_id] = _StoredUser(
            account, phone, is_active, set(roles), department_id, study_year
        )
        return account

    def stored(self, user_id: int) -> Account:
        return self.users[user_id].account

    # Port -----------------------------------------------------------------------------

    def get(self, user_id: int, *, for_update: bool = False) -> Account | None:
        stored = self.users.get(user_id)
        return stored.account if stored and stored.is_active else None

    def get_by_username(self, username: str, *, for_update: bool = False) -> Account | None:
        return next(
            (
                s.account
                for s in self.users.values()
                if s.is_active and s.account.username == username
            ),
            None,
        )

    def save(self, account: Account) -> None:
        self.users[account.id].account = account

    def create(self, account: NewAccount) -> int:
        user_id = next(self._ids)
        self.users[user_id] = _StoredUser(
            Account(
                id=user_id,
                username=account.username,
                password_hash=account.password_hash,
                must_change_password=account.must_change_password,
                full_name_ar=account.full_name_ar,
                full_name_en=account.full_name_en,
                university_id=account.university_id,
            ),
            phone=account.phone,
            roles=set(account.roles),
            department_id=account.department_id,
            study_year=account.study_year,
        )
        return user_id

    def username_exists(self, username: str) -> bool:
        return any(s.account.username == username for s in self.users.values())

    def university_id_exists(
        self, university_id: str, *, exclude_user_id: int | None = None
    ) -> bool:
        return any(
            s.account.university_id == university_id and s.account.id != exclude_user_id
            for s in self.users.values()
        )

    def id_by_university_id(self, university_id: str) -> int | None:
        return next(
            (s.account.id for s in self.users.values() if s.account.university_id == university_id),
            None,
        )

    def details_of(self, user_id: int) -> UserDetails | None:
        stored = self.users.get(user_id)
        if stored is None or not stored.is_active:
            return None
        account = stored.account
        return UserDetails(
            full_name_ar=account.full_name_ar,
            full_name_en=account.full_name_en,
            phone=stored.phone,
            university_id=account.university_id,
            department_id=stored.department_id,
            study_year=stored.study_year,
        )

    def update_details(self, user_id: int, details: UserDetails) -> None:
        stored = self.users[user_id]
        stored.account = replace(
            stored.account,
            full_name_ar=details.full_name_ar,
            full_name_en=details.full_name_en,
            university_id=details.university_id,
        )
        stored.phone = details.phone
        stored.department_id = details.department_id
        stored.study_year = details.study_year

    def deactivate(self, user_id: int) -> None:
        self.users[user_id].is_active = False

    def is_active(self, user_id: int) -> bool:
        """Test helper."""
        return self.users[user_id].is_active

    def roles_of(self, user_id: int) -> frozenset[str]:
        stored = self.users.get(user_id)
        return frozenset(stored.roles) if stored and stored.is_active else frozenset()

    def set_roles(self, user_id: int, roles: Iterable[str]) -> None:
        self.users[user_id].roles = set(roles)

    def to_dto(self, user_id: int) -> UserDTO | None:
        stored = self.users.get(user_id)
        if stored is None or not stored.is_active:
            return None
        account = stored.account
        return UserDTO(
            id=account.id,
            username=account.username,
            full_name_ar=account.full_name_ar,
            full_name_en=account.full_name_en,
            phone=stored.phone,
            university_id=account.university_id,
            roles=tuple(sorted(stored.roles)),
            must_change_password=account.must_change_password,
            locked_until=account.locked_until,
            last_login=account.last_login,
            department_id=stored.department_id,
        )


class InMemoryRoleRepository:
    def __init__(self, codes: Iterable[str] = ALL_ROLES) -> None:
        self.codes = frozenset(codes)

    def active_codes(self) -> frozenset[str]:
        return self.codes


class InMemoryAuthContextReader:
    def __init__(self, accounts: InMemoryAccountRepository) -> None:
        self._accounts = accounts

    def auth_context(self, user_id: int) -> AuthContext | None:
        account = self._accounts.get(user_id)
        if account is None:
            return None
        return AuthContext(
            user_id=user_id,
            roles=self._accounts.roles_of(user_id),
            must_change_password=account.must_change_password,
        )


@dataclass
class _Device:
    id: int
    user_id: int
    platform: str
    token: str
    last_seen: datetime
    language: str = "ar"
    is_active: bool = True


class InMemoryDeviceTokenRepository:
    def __init__(self) -> None:
        self.devices: dict[str, _Device] = {}
        self._ids = itertools.count(1)

    def register(
        self, user_id: int, platform: str, token: str, seen_at: datetime, language: str = "ar"
    ) -> DeviceDTO:
        device = self.devices.get(token)
        if device is None:
            device = _Device(next(self._ids), user_id, platform, token, seen_at, language)
            self.devices[token] = device
        else:
            device.user_id, device.platform, device.last_seen = user_id, platform, seen_at
            device.language, device.is_active = language, True
        return DeviceDTO(id=device.id, platform=device.platform, last_seen=device.last_seen)

    def _active(self) -> list[_Device]:
        return sorted(
            (d for d in self.devices.values() if d.is_active),
            key=lambda d: (d.last_seen, d.id),
            reverse=True,
        )

    def active_tokens(self, user_id: int) -> Sequence[str]:
        return [d.token for d in self._active() if d.user_id == user_id]

    def languages(self, user_ids: Sequence[int]) -> Mapping[int, str]:
        found: dict[int, str] = {}
        for device in self._active():
            if device.user_id in user_ids:
                found.setdefault(device.user_id, device.language)
        return found

    def deactivate_tokens(self, tokens: Sequence[str]) -> int:
        count = 0
        for token in tokens:
            device = self.devices.get(token)
            if device is not None and device.is_active:
                device.is_active = False
                count += 1
        return count


class FakePasswordHasher:
    """``hash("x")`` is ``"hashed:x"``. Counts the hashes spent on unknown users."""

    def __init__(self) -> None:
        self.time_spent = 0

    def hash(self, raw_password: str) -> str:
        return f"hashed:{raw_password}"

    def hash_many(self, raw_passwords: Sequence[str]) -> list[str]:
        return [self.hash(raw) for raw in raw_passwords]

    def verify(self, raw_password: str, password_hash: str) -> bool:
        return password_hash == self.hash(raw_password)

    def spend_time(self, raw_password: str) -> None:
        self.time_spent += 1


class FakePasswordPolicy:
    """Refuses passwords shorter than 8 characters, and any password in ``refused``."""

    def __init__(self, refused: Iterable[str] = ()) -> None:
        self.refused = set(refused)

    def problems(self, raw_password: str, account: Account) -> Sequence[str]:
        problems = []
        if len(raw_password) < 8:
            problems.append("too short")
        if raw_password in self.refused:
            problems.append("too common")
        return problems


class FixedPasswordGenerator:
    def __init__(self, password: str = "Temp-Pass-4821") -> None:
        self.password = password

    def generate(self) -> str:
        return self.password

    def derive(self, key: str, subject: str) -> str:
        return f"Temp-{key}-{subject}"


@dataclass(frozen=True)
class _IssuedToken:
    user_id: int
    refresh: str


class FakeTokenIssuer:
    """Tokens are ``"access-N"`` / ``"refresh-N"``; revoked refresh tokens stay revoked."""

    def __init__(self) -> None:
        self._counter = itertools.count(1)
        self.issued: dict[str, int] = {}  # refresh token → user id
        self.revoked: set[str] = set()

    def issue(self, user_id: int) -> TokenPair:
        n = next(self._counter)
        refresh = f"refresh-{n}"
        self.issued[refresh] = user_id
        return TokenPair(access=f"access-{n}", refresh=refresh)

    def user_of(self, refresh: str) -> int:
        if refresh not in self.issued or refresh in self.revoked:
            raise InvalidTokenError()
        return self.issued[refresh]

    def rotate(self, refresh: str) -> TokenPair:
        user_id = self.user_of(refresh)
        self.revoked.add(refresh)
        return self.issue(user_id)

    def revoke(self, refresh: str) -> int:
        user_id = self.user_of(refresh)
        self.revoked.add(refresh)
        return user_id

    def revoke_all(self, user_id: int) -> None:
        self.revoked.update(t for t, owner in self.issued.items() if owner == user_id)

    def open_tokens(self, user_id: int) -> set[str]:
        return {t for t, owner in self.issued.items() if owner == user_id} - self.revoked


class InMemoryAccountsFacade:
    """In-memory ``AccountsFacade`` for other modules' service tests.

    accounts = InMemoryAccountsFacade()
    accounts.add_user(UserSummaryDTO(
        40, "s40", "طالب", "Student", "2021001", frozenset({"student"})
    ))

    ``import_students`` follows the real rules that matter to callers: the actor must be the
    system administrator, a university ID is found again (no duplicates), a user who is not a
    student is refused, and a new student's username is their university ID.
    """

    def __init__(self) -> None:
        self.users: dict[int, UserSummaryDTO] = {}
        self._ids = itertools.count(1000)

    def add_user(self, user: UserSummaryDTO) -> UserSummaryDTO:
        self.users[user.id] = user
        return user

    def get_user(self, user_id: int) -> UserSummaryDTO:
        try:
            return self.users[user_id]
        except KeyError:
            raise NotFoundError() from None

    def has_role(self, user_id: int, role: str) -> bool:
        user = self.users.get(user_id)
        return user is not None and role in user.roles

    def get_users(self, user_ids: Sequence[int]) -> Mapping[int, UserSummaryDTO]:
        return {pk: self.users[pk] for pk in user_ids if pk in self.users}

    def search_users(
        self, query: str, *, role: str | None = None, limit: int = 20
    ) -> Sequence[UserSummaryDTO]:
        query = query.strip().casefold()
        if not query or limit < 1:
            return ()
        found = [
            user
            for user in self.users.values()
            if (role is None or role in user.roles)
            and (
                query in user.full_name_ar.casefold()
                or query in user.full_name_en.casefold()
                or (user.university_id or "").casefold().startswith(query)
            )
        ]
        return tuple(sorted(found, key=lambda user: (user.full_name_ar, user.id))[:limit])

    def users_with_role(self, role: str) -> Sequence[UserSummaryDTO]:
        found = [user for user in self.users.values() if role in user.roles]
        return tuple(sorted(found, key=lambda user: (user.full_name_ar, user.id)))

    def find_by_university_id(self, university_id: str) -> UserSummaryDTO | None:
        university_id = university_id.strip()
        return next(
            (u for u in self.users.values() if university_id and u.university_id == university_id),
            None,
        )

    def import_students(
        self, actor: Actor, students: Sequence[StudentRow], *, password_key: str
    ) -> Sequence[StudentImportResult]:
        if actor.role not in ADMIN_ROLES:
            raise AccessDeniedError()
        return tuple(self._import(row) for row in students)

    def temporary_passwords(
        self, actor: Actor, *, password_key: str, university_ids: Sequence[str]
    ) -> Mapping[str, str]:
        if actor.role not in ADMIN_ROLES:
            raise AccessDeniedError()
        return {i: f"Temp-{password_key}-{i}" for i in university_ids}

    def _import(self, row: StudentRow) -> StudentImportResult:
        university_id = row.university_id.strip()
        if not university_id or not row.full_name_ar.strip():
            code = "university_id_required" if not university_id else "full_name_required"
            return StudentImportResult(
                university_id, ImportOutcome.REJECTED, error_code=code, error_message=code
            )
        user = self.find_by_university_id(university_id)
        if user is None:
            user = self.add_user(
                UserSummaryDTO(
                    next(self._ids),
                    university_id.lower(),
                    row.full_name_ar.strip(),
                    row.full_name_en.strip(),
                    university_id,
                    frozenset({RoleCode.STUDENT.value}),
                    row.study_year,
                )
            )
            return StudentImportResult(
                university_id,
                ImportOutcome.CREATED,
                user.id,
                user.username,
            )
        if RoleCode.STUDENT not in user.roles:
            return StudentImportResult(
                university_id,
                ImportOutcome.REJECTED,
                error_code="not_a_student",
                error_message="not_a_student",
            )
        updated = replace(
            user,
            full_name_ar=row.full_name_ar.strip(),
            full_name_en=row.full_name_en.strip() or user.full_name_en,
            study_year=row.study_year if row.study_year is not None else user.study_year,
        )
        outcome = ImportOutcome.UNCHANGED if updated == user else ImportOutcome.UPDATED
        self.users[user.id] = updated
        return StudentImportResult(university_id, outcome, user.id, user.username)
