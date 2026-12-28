"""Accounts use cases (design sections 5 and 8): one class per use case.

Each service gets its ports through the constructor (``container.py`` builds them) and returns
DTOs. Every login, failed login and password change is written to the audit log (SYS-04).
"""

from collections.abc import Iterable, Sequence
from dataclasses import asdict, dataclass, replace

from apps.accounts.domain.accounts import normalize_username
from apps.accounts.domain.devices import device_language, validate_device
from apps.accounts.domain.errors import (
    AccountLockedError,
    AccountNotLockedError,
    AppNotAllowedError,
    DashboardNotAllowedError,
    DeanRoleReservedError,
    InvalidCredentialsError,
    InvalidTokenError,
    NoRoleError,
    NotAStudentError,
    OwnAccountError,
    OwnAdminRoleError,
    PasswordInvalidError,
    PasswordUnchangedError,
    RoleRequiredError,
    UniversityIdRequiredError,
    UniversityIdTakenError,
    UnknownDepartmentError,
    UnknownRoleError,
    UserDeactivatedError,
    UserManagementDeniedError,
    UsernameTakenError,
    WrongPasswordError,
)
from apps.accounts.domain.roles import ADMIN_ROLES, APP_ROLES, DASHBOARD_ROLES, RoleCode
from apps.accounts.domain.users import (
    validate_full_name,
    validate_study_year,
    validate_username,
)
from apps.core.application.dtos import Actor
from apps.core.application.ports import AuditLogger, Clock, UnitOfWork
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import DomainError, NotFoundError

from .dtos import (
    DeviceDTO,
    ImportOutcome,
    LoginResult,
    NewAccount,
    StudentImportResult,
    StudentRow,
    TemporaryPasswordResult,
    TokenPair,
    UserDetails,
    UserDTO,
    VerifiedUser,
)
from .ports import (
    AccountRepository,
    DeviceTokenRepository,
    PasswordHasher,
    PasswordPolicy,
    RoleRepository,
    SetupFacade,
    TemporaryPasswordGenerator,
    TokenIssuer,
)

USER_MODEL = "accounts.User"

# Audit actions of this module that core's AuditAction does not name.
PASSWORD_RESET = "password_reset"
UNLOCK = "unlock"


def _found[T](item: T | None) -> T:
    if item is None:
        raise NotFoundError()
    return item


def _ensure_user_manager(actor: Actor, accounts: AccountRepository) -> None:
    """Only the system administrator (or the dean, ``ADMIN_ROLES``) manages users (DB-02).
    The role must be the one the actor is using now and one they still hold."""
    if actor.role not in ADMIN_ROLES or actor.role not in accounts.roles_of(actor.user_id):
        raise UserManagementDeniedError()


def _ensure_dean_role_change_allowed(
    actor: Actor, before: frozenset[str], after: frozenset[str]
) -> None:
    """Only a dean gives or removes the dean role (DB-24, ``dean_role_reserved``)."""
    if RoleCode.DEAN in before ^ after and actor.role != RoleCode.DEAN:
        raise DeanRoleReservedError()


def _valid_department(setup: SetupFacade, department_id: int | None) -> int | None:
    """A user's department must be an active department of the setup module (DB-02)."""
    if department_id is None:
        return None
    try:
        return setup.get_department(department_id).id
    except NotFoundError:
        raise UnknownDepartmentError() from None


def _valid_roles(roles: Iterable[str], known: frozenset[str]) -> frozenset[str]:
    wanted = frozenset(roles)
    if not wanted:
        raise RoleRequiredError()
    unknown = wanted - known
    if unknown:
        raise UnknownRoleError(sorted(unknown))
    return wanted


# --- Login and tokens (SYS-01, ST-01) ----------------------------------------------------


@dataclass(frozen=True, slots=True)
class VerifyCredentialsCommand:
    username: str
    password: str
    # The dashboard is open only to DASHBOARD_ROLES (design section 8).
    for_dashboard: bool = False


class VerifyCredentials:
    """Checks a username and password with the login rules (SYS-01), for the API login and
    the dashboard login alike.

    Five failed logins in a row lock the account for 15 minutes; a locked account is refused
    even with the right password; a user without a role is refused. Every login and failed
    login is audited. A refused login still records the failure, so the error is raised after
    the unit of work has committed.
    """

    def __init__(
        self,
        accounts: AccountRepository,
        hasher: PasswordHasher,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._hasher = hasher
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, command: VerifyCredentialsCommand) -> VerifiedUser:
        username = normalize_username(command.username)
        now = self._clock.now()
        error: DomainError | None = None
        result: VerifiedUser | None = None
        with self._uow:
            account = self._accounts.get_by_username(username, for_update=True)
            if account is None:
                self._hasher.spend_time(command.password)
                self._failed(None, username, "unknown_user")
                error = InvalidCredentialsError()
            elif account.is_locked(now):
                self._failed(account.id, username, "locked")
                error = AccountLockedError(account.locked_until)
            elif not self._hasher.verify(command.password, account.password_hash):
                account = account.after_failed_login(now)
                self._accounts.save(account)
                self._failed(account.id, username, "wrong_password")
                error = (
                    AccountLockedError(account.locked_until)
                    if account.is_locked(now)
                    else InvalidCredentialsError()
                )
            elif not (roles := self._accounts.roles_of(account.id)):
                self._failed(account.id, username, "no_role")
                error = NoRoleError()
            elif command.for_dashboard and not roles & DASHBOARD_ROLES:
                self._failed(account.id, username, "dashboard_not_allowed")
                error = DashboardNotAllowedError()
            elif not command.for_dashboard and not roles & APP_ROLES:
                self._failed(account.id, username, "app_not_allowed")
                error = AppNotAllowedError()
            else:
                account = account.after_successful_login(now)
                self._accounts.save(account)
                self._audit.log(
                    AuditAction.LOGIN, model=USER_MODEL, object_id=account.id, user_id=account.id
                )
                result = VerifiedUser(
                    user_id=account.id,
                    roles=roles,
                    must_change_password=account.must_change_password,
                )
        if error is not None:
            raise error
        assert result is not None
        return result

    def _failed(self, user_id: int | None, username: str, reason: str) -> None:
        self._audit.log(
            AuditAction.LOGIN_FAILED,
            model=USER_MODEL,
            object_id=user_id,
            changes={"username": username, "reason": reason},
            user_id=user_id,
        )


@dataclass(frozen=True, slots=True)
class LoginCommand:
    username: str
    password: str


class Login:
    """Username and password → tokens and roles (the API login). The credentials are checked
    by ``VerifyCredentials``, the same rules the dashboard login uses."""

    def __init__(
        self,
        accounts: AccountRepository,
        hasher: PasswordHasher,
        tokens: TokenIssuer,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._verify = VerifyCredentials(accounts, hasher, clock, audit, uow)
        self._tokens = tokens
        self._uow = uow

    def execute(self, command: LoginCommand) -> LoginResult:
        user = self._verify.execute(VerifyCredentialsCommand(command.username, command.password))
        with self._uow:
            tokens = self._tokens.issue(user.user_id)
        return LoginResult(
            access=tokens.access,
            refresh=tokens.refresh,
            must_change_password=user.must_change_password,
            roles=tuple(sorted(user.roles)),
        )


class RefreshToken:
    """A refresh token → a new pair. The old refresh token is revoked (rotation)."""

    def __init__(self, accounts: AccountRepository, tokens: TokenIssuer, uow: UnitOfWork) -> None:
        self._accounts = accounts
        self._tokens = tokens
        self._uow = uow

    def execute(self, refresh: str) -> TokenPair:
        with self._uow:
            user_id = self._tokens.user_of(refresh)
            if self._accounts.get(user_id) is None:  # deactivated since the token was issued
                raise InvalidTokenError()
            return self._tokens.rotate(refresh)


class Logout:
    """Revokes the refresh token, so it cannot get new access tokens."""

    def __init__(self, tokens: TokenIssuer, audit: AuditLogger, uow: UnitOfWork) -> None:
        self._tokens = tokens
        self._audit = audit
        self._uow = uow

    def execute(self, refresh: str) -> None:
        with self._uow:
            user_id = self._tokens.revoke(refresh)
            self._audit.log(
                AuditAction.LOGOUT, model=USER_MODEL, object_id=user_id, user_id=user_id
            )


class DashboardLogout:
    """Records that a user logged out of the dashboard. The dashboard ends its session itself;
    this only writes the same ``logout`` audit entry as the API's logout."""

    def __init__(self, audit: AuditLogger, uow: UnitOfWork) -> None:
        self._audit = audit
        self._uow = uow

    def execute(self, user_id: int) -> None:
        with self._uow:
            self._audit.log(
                AuditAction.LOGOUT,
                model=USER_MODEL,
                object_id=user_id,
                changes={"channel": "dashboard"},
                user_id=user_id,
            )


# --- The user's own account (ST-01) -----------------------------------------------------


@dataclass(frozen=True, slots=True)
class ChangePasswordCommand:
    user_id: int
    current_password: str
    new_password: str


class ChangePassword:
    """The user changes their own password; this also lifts the first-login gate.

    Every token issued before is revoked and a new pair is returned, so other phones that used
    the old password are logged out.
    """

    def __init__(
        self,
        accounts: AccountRepository,
        hasher: PasswordHasher,
        policy: PasswordPolicy,
        tokens: TokenIssuer,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._hasher = hasher
        self._policy = policy
        self._tokens = tokens
        self._audit = audit
        self._uow = uow

    def execute(self, command: ChangePasswordCommand) -> TokenPair:
        with self._uow:
            account = _found(self._accounts.get(command.user_id, for_update=True))
            if not self._hasher.verify(command.current_password, account.password_hash):
                raise WrongPasswordError()
            if command.new_password == command.current_password:
                raise PasswordUnchangedError()
            problems = self._policy.problems(command.new_password, account)
            if problems:
                raise PasswordInvalidError(problems)
            self._accounts.save(
                account.with_password(self._hasher.hash(command.new_password), temporary=False)
            )
            self._tokens.revoke_all(account.id)
            tokens = self._tokens.issue(account.id)
            self._audit.log(
                AuditAction.PASSWORD_CHANGE,
                model=USER_MODEL,
                object_id=account.id,
                changes=diff(
                    {"must_change_password": account.must_change_password},
                    {"must_change_password": False},
                ),
                user_id=account.id,
            )
        return tokens


@dataclass(frozen=True, slots=True)
class RegisterDeviceCommand:
    user_id: int
    platform: str
    token: str
    language: str = ""  # the request's language (Accept-Language); notifications use it


class RegisterDevice:
    """Stores the phone's push token for the user (SYS-03)."""

    def __init__(
        self,
        accounts: AccountRepository,
        devices: DeviceTokenRepository,
        clock: Clock,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._devices = devices
        self._clock = clock
        self._uow = uow

    def execute(self, command: RegisterDeviceCommand) -> DeviceDTO:
        platform, token = validate_device(command.platform, command.token)
        with self._uow:
            _found(self._accounts.get(command.user_id))
            return self._devices.register(
                command.user_id,
                platform,
                token,
                self._clock.now(),
                device_language(command.language),
            )


class ForgetDeviceTokens:
    """SYS-03: stop pushing to phones Firebase reports as gone (the app was removed, or the
    token expired). Called by the notifications module after a push."""

    def __init__(self, devices: DeviceTokenRepository, uow: UnitOfWork) -> None:
        self._devices = devices
        self._uow = uow

    def execute(self, tokens: Sequence[str]) -> int:
        tokens = sorted({token for token in tokens if token})
        if not tokens:
            return 0
        with self._uow:
            return self._devices.deactivate_tokens(tokens)


# --- User administration (DB-02), used by the dashboard ------------------------------


@dataclass(frozen=True, slots=True)
class CreateUserCommand:
    username: str
    full_name_ar: str
    roles: Sequence[str]
    full_name_en: str = ""
    phone: str = ""
    university_id: str = ""
    department_id: int | None = None


class CreateUser:
    """Creates a user with their roles, department and a temporary password, which must be
    changed at the first login."""

    def __init__(
        self,
        accounts: AccountRepository,
        roles: RoleRepository,
        setup: SetupFacade,
        hasher: PasswordHasher,
        passwords: TemporaryPasswordGenerator,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._roles = roles
        self._setup = setup
        self._hasher = hasher
        self._passwords = passwords
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: CreateUserCommand) -> TemporaryPasswordResult:
        _ensure_user_manager(actor, self._accounts)
        username = validate_username(normalize_username(command.username))
        full_name_ar = validate_full_name(command.full_name_ar)
        roles = _valid_roles(command.roles, self._roles.active_codes())
        _ensure_dean_role_change_allowed(actor, frozenset(), roles)
        university_id = command.university_id.strip() or None
        department_id = _valid_department(self._setup, command.department_id)
        with self._uow:
            if self._accounts.username_exists(username):
                raise UsernameTakenError(username)
            if university_id and self._accounts.university_id_exists(university_id):
                raise UniversityIdTakenError(university_id)
            temporary_password = self._passwords.generate()
            values = {
                "username": username,
                "full_name_ar": full_name_ar,
                "full_name_en": command.full_name_en.strip(),
                "phone": command.phone.strip(),
                "university_id": university_id,
                "department_id": department_id,
            }
            user_id = self._accounts.create(
                NewAccount(
                    **values,
                    password_hash=self._hasher.hash(temporary_password),
                    must_change_password=True,
                    roles=roles,
                )
            )
            self._audit.log(
                AuditAction.CREATE,
                model=USER_MODEL,
                object_id=user_id,
                changes=diff({}, {**values, "roles": sorted(roles)}),
            )
            user = _found(self._accounts.to_dto(user_id))
        return TemporaryPasswordResult(user=user, temporary_password=temporary_password)


@dataclass(frozen=True, slots=True)
class AssignRolesCommand:
    user_id: int
    roles: Sequence[str]


class AssignRoles:
    """Replaces the user's roles. The administrator cannot remove the admin role they are
    using from their own account, so the system always keeps one administrator who can fix
    mistakes. Only a dean gives or removes the dean role (P1.5b)."""

    def __init__(
        self,
        accounts: AccountRepository,
        roles: RoleRepository,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._roles = roles
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: AssignRolesCommand) -> UserDTO:
        _ensure_user_manager(actor, self._accounts)
        roles = _valid_roles(command.roles, self._roles.active_codes())
        with self._uow:
            _found(self._accounts.get(command.user_id, for_update=True))
            before = self._accounts.roles_of(command.user_id)
            _ensure_dean_role_change_allowed(actor, before, roles)
            if command.user_id == actor.user_id and actor.role not in roles:
                raise OwnAdminRoleError()
            self._accounts.set_roles(command.user_id, roles)
            self._audit.log(
                AuditAction.UPDATE,
                model=USER_MODEL,
                object_id=command.user_id,
                changes=diff({"roles": sorted(before)}, {"roles": sorted(roles)}),
            )
            return _found(self._accounts.to_dto(command.user_id))


class ResetPassword:
    """Gives the user a new temporary password: the account is unlocked, every token is revoked
    and the user must change the password at the next login."""

    def __init__(
        self,
        accounts: AccountRepository,
        hasher: PasswordHasher,
        passwords: TemporaryPasswordGenerator,
        tokens: TokenIssuer,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._hasher = hasher
        self._passwords = passwords
        self._tokens = tokens
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, user_id: int) -> TemporaryPasswordResult:
        _ensure_user_manager(actor, self._accounts)
        with self._uow:
            account = _found(self._accounts.get(user_id, for_update=True))
            temporary_password = self._passwords.generate()
            self._accounts.save(
                account.with_password(
                    self._hasher.hash(temporary_password), temporary=True
                ).unlocked()
            )
            self._tokens.revoke_all(user_id)
            self._audit.log(PASSWORD_RESET, model=USER_MODEL, object_id=user_id)
            user = _found(self._accounts.to_dto(user_id))
        return TemporaryPasswordResult(user=user, temporary_password=temporary_password)


class UnlockAccount:
    """Lifts a lockout before its 15 minutes run out (design section 8)."""

    def __init__(
        self, accounts: AccountRepository, clock: Clock, audit: AuditLogger, uow: UnitOfWork
    ) -> None:
        self._accounts = accounts
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, user_id: int) -> UserDTO:
        _ensure_user_manager(actor, self._accounts)
        with self._uow:
            account = _found(self._accounts.get(user_id, for_update=True))
            if not account.is_locked(self._clock.now()):
                raise AccountNotLockedError()
            self._accounts.save(account.unlocked())
            self._audit.log(
                UNLOCK,
                model=USER_MODEL,
                object_id=user_id,
                changes=diff(
                    {"locked_until": account.locked_until.isoformat()}, {"locked_until": None}
                ),
            )
            return _found(self._accounts.to_dto(user_id))


@dataclass(frozen=True, slots=True)
class UpdateUserCommand:
    user_id: int
    full_name_ar: str
    full_name_en: str = ""
    phone: str = ""
    university_id: str = ""
    department_id: int | None = None


class UpdateUser:
    """Changes a user's names, phone, university ID and department (DB-02). The username never
    changes; roles change through ``AssignRoles``."""

    def __init__(
        self,
        accounts: AccountRepository,
        setup: SetupFacade,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._setup = setup
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: UpdateUserCommand) -> UserDTO:
        _ensure_user_manager(actor, self._accounts)
        details = UserDetails(
            full_name_ar=validate_full_name(command.full_name_ar),
            full_name_en=command.full_name_en.strip(),
            phone=command.phone.strip(),
            university_id=command.university_id.strip() or None,
            department_id=command.department_id,
        )
        with self._uow:
            _found(self._accounts.get(command.user_id, for_update=True))
            before = _found(self._accounts.details_of(command.user_id))
            details = replace(details, study_year=before.study_year)  # set by the import
            if details.department_id != before.department_id:  # a kept one may be deactivated
                _valid_department(self._setup, details.department_id)
            if details.university_id and self._accounts.university_id_exists(
                details.university_id, exclude_user_id=command.user_id
            ):
                raise UniversityIdTakenError(details.university_id)
            changes = diff(asdict(before), asdict(details))
            if changes:
                self._accounts.update_details(command.user_id, details)
                self._audit.log(
                    AuditAction.UPDATE,
                    model=USER_MODEL,
                    object_id=command.user_id,
                    changes=changes,
                )
            return _found(self._accounts.to_dto(command.user_id))


class DeactivateUser:
    """Deactivates a user (DB-02): they can no longer log in, every token they hold is revoked,
    and their records stay (users are never deleted, SYS-10). The username is never reused.
    The administrator cannot deactivate their own account."""

    def __init__(
        self,
        accounts: AccountRepository,
        tokens: TokenIssuer,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._tokens = tokens
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, user_id: int) -> None:
        _ensure_user_manager(actor, self._accounts)
        if user_id == actor.user_id:
            raise OwnAccountError()
        with self._uow:
            _found(self._accounts.get(user_id, for_update=True))
            self._accounts.deactivate(user_id)
            self._tokens.revoke_all(user_id)
            self._audit.log(
                AuditAction.DEACTIVATE,
                model=USER_MODEL,
                object_id=user_id,
                changes=diff({"is_active": True}, {"is_active": False}),
            )


# --- Student import (DB-03, US-03) -----------------------------------------------------


@dataclass(frozen=True, slots=True)
class _CheckedStudent:
    university_id: str
    username: str
    details: UserDetails


class ImportStudents:
    """Creates or updates student accounts from the rows of the student import (US-03).

    Each row is checked and saved on its own: a refused row is reported with its reason and the
    others are still saved. A row is found again by its university ID, so importing the same
    file twice creates nothing new. A new student's username is their university ID (they log
    in with it) and they get a temporary password to change at the first login; it is derived from
    the import's ``password_key``, so ``ImportPasswords`` can show it again. An existing
    student's names, phone and study year are updated from the file; a value left empty in the
    file keeps the stored one. A university ID that belongs to a user who is not a student, or
    to a deactivated user, is refused.
    """

    def __init__(
        self,
        accounts: AccountRepository,
        hasher: PasswordHasher,
        passwords: TemporaryPasswordGenerator,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._hasher = hasher
        self._passwords = passwords
        self._audit = audit
        self._uow = uow

    def execute(
        self, actor: Actor, rows: Sequence[StudentRow], password_key: str
    ) -> list[StudentImportResult]:
        _ensure_user_manager(actor, self._accounts)
        checked: list[_CheckedStudent | DomainError] = []
        for row in rows:
            try:
                checked.append(self._check(row))
            except DomainError as error:
                checked.append(error)
        # Hash the new students' passwords side by side before saving (hashing is slow).
        new = sorted(
            {
                c.university_id
                for c in checked
                if isinstance(c, _CheckedStudent)
                and self._accounts.id_by_university_id(c.university_id) is None
            }
        )
        passwords = [self._passwords.derive(password_key, university_id) for university_id in new]
        hashes = dict(zip(new, self._hasher.hash_many(passwords), strict=True))
        results = []
        for row, item in zip(rows, checked, strict=True):
            if isinstance(item, DomainError):
                results.append(_rejected(row.university_id.strip(), item))
                continue
            try:
                with self._uow:
                    results.append(self._save(item, password_key, hashes))
            except DomainError as error:
                results.append(_rejected(item.university_id, error))
        return results

    @staticmethod
    def _check(row: StudentRow) -> _CheckedStudent:
        university_id = row.university_id.strip()
        if not university_id:
            raise UniversityIdRequiredError()
        return _CheckedStudent(
            university_id=university_id,
            username=validate_username(normalize_username(university_id)),
            details=UserDetails(
                full_name_ar=validate_full_name(row.full_name_ar),
                full_name_en=row.full_name_en.strip(),
                phone=row.phone.strip(),
                university_id=university_id,
                study_year=validate_study_year(row.study_year),
            ),
        )

    def _save(
        self, student: _CheckedStudent, password_key: str, hashes: dict[str, str]
    ) -> StudentImportResult:
        user_id = self._accounts.id_by_university_id(student.university_id)
        if user_id is None:
            return self._create(student, password_key, hashes)
        if self._accounts.get(user_id, for_update=True) is None:
            raise UserDeactivatedError(student.university_id)
        if RoleCode.STUDENT not in self._accounts.roles_of(user_id):
            raise NotAStudentError(student.university_id)
        before = _found(self._accounts.details_of(user_id))
        given = student.details
        details = replace(
            given,
            full_name_en=given.full_name_en or before.full_name_en,
            phone=given.phone or before.phone,
            study_year=given.study_year if given.study_year is not None else before.study_year,
            department_id=before.department_id,
        )
        changes = diff(asdict(before), asdict(details))
        username = _found(self._accounts.to_dto(user_id)).username
        if not changes:
            return StudentImportResult(
                student.university_id, ImportOutcome.UNCHANGED, user_id, username
            )
        self._accounts.update_details(user_id, details)
        self._audit.log(AuditAction.UPDATE, model=USER_MODEL, object_id=user_id, changes=changes)
        return StudentImportResult(student.university_id, ImportOutcome.UPDATED, user_id, username)

    def _create(
        self, student: _CheckedStudent, password_key: str, hashes: dict[str, str]
    ) -> StudentImportResult:
        if self._accounts.username_exists(student.username):
            raise UsernameTakenError(student.username)
        # Always the derived password: a random one could never be shown again.
        password_hash = hashes.get(student.university_id) or self._hasher.hash(
            self._passwords.derive(password_key, student.university_id)
        )
        details = student.details
        user_id = self._accounts.create(
            NewAccount(
                username=student.username,
                full_name_ar=details.full_name_ar,
                full_name_en=details.full_name_en,
                phone=details.phone,
                university_id=details.university_id,
                password_hash=password_hash,
                must_change_password=True,
                roles=frozenset({RoleCode.STUDENT.value}),
                study_year=details.study_year,
            )
        )
        self._audit.log(
            AuditAction.CREATE,
            model=USER_MODEL,
            object_id=user_id,
            changes=diff(
                {},
                {
                    **asdict(details),
                    "username": student.username,
                    "roles": [RoleCode.STUDENT.value],
                },
            ),
        )
        return StudentImportResult(
            student.university_id, ImportOutcome.CREATED, user_id, student.username
        )


class ImportPasswords:
    """The temporary passwords of the students one import created (US-03), worked out again
    from the import's key. Nothing readable is stored: without the key and the server's secret
    they cannot be found, and a student's own password replaces theirs at the first login."""

    def __init__(self, accounts: AccountRepository, passwords: TemporaryPasswordGenerator) -> None:
        self._accounts = accounts
        self._passwords = passwords

    def execute(
        self, actor: Actor, password_key: str, university_ids: Sequence[str]
    ) -> dict[str, str]:
        _ensure_user_manager(actor, self._accounts)
        return {i: self._passwords.derive(password_key, i) for i in university_ids}


def _rejected(university_id: str, error: DomainError) -> StudentImportResult:
    return StudentImportResult(
        university_id,
        ImportOutcome.REJECTED,
        error_code=error.code,
        error_message=error.message,
        error_details=dict(error.details),
    )


# --- Development data -----------------------------------------------------------------


@dataclass(frozen=True, slots=True)
class DemoUser:
    username: str
    role: str


DEMO_USERNAME_PREFIX = "demo_"


class GrantDean:
    """Gives the dean role to a user from the server (``python manage.py grant_dean``), for
    the first dean: nobody else may give it (P1.5b). Safe to run again: a user who is already
    a dean is left as they are. Runs as the system, so the audit log shows no user."""

    def __init__(self, accounts: AccountRepository, audit: AuditLogger, uow: UnitOfWork) -> None:
        self._accounts = accounts
        self._audit = audit
        self._uow = uow

    def execute(self, username: str) -> bool:
        """True when the role was given, False when the user already held it."""
        with self._uow:
            account = _found(
                self._accounts.get_by_username(normalize_username(username), for_update=True)
            )
            before = self._accounts.roles_of(account.id)
            if RoleCode.DEAN in before:
                return False
            after = before | {RoleCode.DEAN.value}
            self._accounts.set_roles(account.id, after)
            self._audit.log(
                AuditAction.UPDATE,
                model=USER_MODEL,
                object_id=account.id,
                changes=diff({"roles": sorted(before)}, {"roles": sorted(after)}),
            )
        return True


class CreateDemoUsers:
    """One user per role, all with the same known password, for development and demos.
    Users that already exist are left as they are, so it is safe to run again."""

    def __init__(
        self,
        accounts: AccountRepository,
        roles: RoleRepository,
        hasher: PasswordHasher,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._accounts = accounts
        self._roles = roles
        self._hasher = hasher
        self._audit = audit
        self._uow = uow

    def execute(self, password: str) -> list[DemoUser]:
        created: list[DemoUser] = []
        known = self._roles.active_codes()
        with self._uow:
            password_hash = self._hasher.hash(password)
            for role in RoleCode:
                username = f"{DEMO_USERNAME_PREFIX}{role}"
                if role not in known or self._accounts.username_exists(username):
                    continue
                user_id = self._accounts.create(
                    NewAccount(
                        username=username,
                        full_name_ar=f"مستخدم تجريبي ({role})",
                        full_name_en=f"Demo {role.replace('_', ' ')}",
                        phone="",
                        university_id=None,
                        password_hash=password_hash,
                        must_change_password=False,
                        roles=frozenset({role}),
                    )
                )
                self._audit.log(
                    AuditAction.CREATE,
                    model=USER_MODEL,
                    object_id=user_id,
                    changes=diff({}, {"username": username, "roles": [str(role)]}),
                )
                created.append(DemoUser(username=username, role=str(role)))
        return created
