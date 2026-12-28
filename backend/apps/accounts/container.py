"""Builds the accounts services with their real adapters (design section 5)."""

from typing import TYPE_CHECKING

from apps.core import container as core
from apps.setup import container as setup

from .application.facade import AccountsFacade, AccountsFacadeService
from .application.queries import DeviceTokens, GetAuthContext, GetProfile, ListDepartments
from .application.services import (
    AssignRoles,
    ChangePassword,
    CreateDemoUsers,
    CreateUser,
    DashboardLogout,
    DeactivateUser,
    ForgetDeviceTokens,
    GrantDean,
    ImportPasswords,
    ImportStudents,
    Login,
    Logout,
    RefreshToken,
    RegisterDevice,
    ResetPassword,
    UnlockAccount,
    UpdateUser,
    VerifyCredentials,
)
from .infrastructure.passwords import (
    DjangoPasswordHasher,
    DjangoPasswordPolicy,
    SecretsPasswordGenerator,
)
from .infrastructure.repositories import (
    OrmAccountRepository,
    OrmAuthContextReader,
    OrmDeviceTokenRepository,
    OrmRoleRepository,
    OrmUserDirectory,
)
from .infrastructure.tokens import SimpleJwtTokenIssuer

if TYPE_CHECKING:
    from apps.reports.application.facade import ReportsFacade


def facade() -> AccountsFacade:
    """What other modules' containers pass to their services as the accounts port."""
    return AccountsFacadeService(
        directory=OrmUserDirectory(),
        import_students=import_students(),
        import_passwords=import_passwords(),
    )


def reports() -> "ReportsFacade":
    """The home page's key figures (P1.11, DB-16). Imported here, not at the top: reports'
    container builds accounts' facade, so a top-level import would loop."""
    from apps.reports import container as reports_container

    return reports_container.facade()


def import_students() -> ImportStudents:
    return ImportStudents(
        OrmAccountRepository(),
        DjangoPasswordHasher(),
        SecretsPasswordGenerator(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def import_passwords() -> ImportPasswords:
    return ImportPasswords(OrmAccountRepository(), SecretsPasswordGenerator())


def login() -> Login:
    return Login(
        OrmAccountRepository(),
        DjangoPasswordHasher(),
        SimpleJwtTokenIssuer(),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def verify_credentials() -> VerifyCredentials:
    return VerifyCredentials(
        OrmAccountRepository(),
        DjangoPasswordHasher(),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def refresh_token() -> RefreshToken:
    return RefreshToken(OrmAccountRepository(), SimpleJwtTokenIssuer(), core.unit_of_work())


def logout() -> Logout:
    return Logout(SimpleJwtTokenIssuer(), core.audit_logger(), core.unit_of_work())


def dashboard_logout() -> DashboardLogout:
    return DashboardLogout(core.audit_logger(), core.unit_of_work())


def change_password() -> ChangePassword:
    return ChangePassword(
        OrmAccountRepository(),
        DjangoPasswordHasher(),
        DjangoPasswordPolicy(),
        SimpleJwtTokenIssuer(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def register_device() -> RegisterDevice:
    return RegisterDevice(
        OrmAccountRepository(), OrmDeviceTokenRepository(), core.clock(), core.unit_of_work()
    )


def device_tokens() -> DeviceTokens:
    """The notifications container passes it as its ``DeviceTokenReader`` (P1.10)."""
    return DeviceTokens(OrmDeviceTokenRepository())


def forget_device_tokens() -> ForgetDeviceTokens:
    """The notifications container calls it with the tokens Firebase reports dead (P1.10)."""
    return ForgetDeviceTokens(OrmDeviceTokenRepository(), core.unit_of_work())


def create_user() -> CreateUser:
    return CreateUser(
        OrmAccountRepository(),
        OrmRoleRepository(),
        setup.facade(),
        DjangoPasswordHasher(),
        SecretsPasswordGenerator(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def assign_roles() -> AssignRoles:
    return AssignRoles(
        OrmAccountRepository(), OrmRoleRepository(), core.audit_logger(), core.unit_of_work()
    )


def reset_password() -> ResetPassword:
    return ResetPassword(
        OrmAccountRepository(),
        DjangoPasswordHasher(),
        SecretsPasswordGenerator(),
        SimpleJwtTokenIssuer(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def unlock_account() -> UnlockAccount:
    return UnlockAccount(
        OrmAccountRepository(), core.clock(), core.audit_logger(), core.unit_of_work()
    )


def update_user() -> UpdateUser:
    return UpdateUser(
        OrmAccountRepository(), setup.facade(), core.audit_logger(), core.unit_of_work()
    )


def deactivate_user() -> DeactivateUser:
    return DeactivateUser(
        OrmAccountRepository(), SimpleJwtTokenIssuer(), core.audit_logger(), core.unit_of_work()
    )


def grant_dean() -> GrantDean:
    return GrantDean(OrmAccountRepository(), core.audit_logger(), core.unit_of_work())


def create_demo_users() -> CreateDemoUsers:
    return CreateDemoUsers(
        OrmAccountRepository(),
        OrmRoleRepository(),
        DjangoPasswordHasher(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def list_departments() -> ListDepartments:
    return ListDepartments(setup.facade())


def get_profile() -> GetProfile:
    return GetProfile(OrmAccountRepository())


def get_auth_context() -> GetAuthContext:
    return GetAuthContext(OrmAuthContextReader())
