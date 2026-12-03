"""The dean role (P1.5b, DB-24): every right of the super admin, dashboard only; only a dean
gives or removes the dean role; the first dean comes from ``grant_dean``."""

import pytest
from django.core.management import CommandError, call_command
from django.utils import translation

from apps.accounts.application.dtos import ADMIN_ROLES
from apps.accounts.application.services import (
    AssignRoles,
    AssignRolesCommand,
    CreateUser,
    CreateUserCommand,
    GrantDean,
)
from apps.accounts.domain.roles import APP_ROLES, DASHBOARD_ROLES, RoleCode
from apps.accounts.models import User
from apps.accounts.testing.api import login
from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError

from .conftest import PASSWORD


def assign(f, actor, user_id, roles):
    return AssignRoles(f.accounts, f.roles, f.audit, f.uow).execute(
        actor, AssignRolesCommand(user_id, roles)
    )


def create(f, actor, roles):
    return CreateUser(f.accounts, f.roles, f.setup, f.hasher, f.passwords, f.audit, f.uow).execute(
        actor, CreateUserCommand(username="new.user", full_name_ar="مستخدم جديد", roles=roles)
    )


@pytest.fixture
def dean(fakes) -> Actor:
    return Actor(fakes.accounts.add("dean", roles=("dean",)).id, "dean")


@pytest.fixture
def admin(fakes) -> Actor:
    return Actor(fakes.accounts.add("admin", roles=("super_admin",)).id, "super_admin")


def test_admin_roles_are_the_super_admin_and_the_dean():
    assert {"super_admin", "dean"} == ADMIN_ROLES
    assert "dean" in DASHBOARD_ROLES
    assert "dean" not in APP_ROLES


class TestDeanRoleIsReserved:
    def test_the_dean_gives_and_removes_the_dean_role(self, fakes, dean):
        user = fakes.accounts.add("sara", roles=("management",))

        assert assign(fakes, dean, user.id, ["management", "dean"]).roles == ("dean", "management")
        assert assign(fakes, dean, user.id, ["management"]).roles == ("management",)
        assert fakes.audit.actions() == ["update", "update"]

    @pytest.mark.parametrize("roles", [["management", "dean"], ["dean"]])
    def test_the_super_admin_cannot_give_it(self, fakes, admin, roles):
        user = fakes.accounts.add("sara", roles=("management",))

        with pytest.raises(AccessDeniedError) as error:
            assign(fakes, admin, user.id, roles)

        assert error.value.code == "dean_role_reserved"
        assert fakes.accounts.roles_of(user.id) == {"management"}

    def test_the_super_admin_cannot_remove_it(self, fakes, admin):
        other_dean = fakes.accounts.add("other", roles=("dean", "management"))

        with pytest.raises(AccessDeniedError, match="dean_role_reserved"):
            assign(fakes, admin, other_dean.id, ["management"])

    def test_the_super_admin_can_change_a_deans_other_roles(self, fakes, admin):
        other_dean = fakes.accounts.add("other", roles=("dean",))

        assert assign(fakes, admin, other_dean.id, ["dean", "management"]).roles == (
            "dean",
            "management",
        )

    def test_the_super_admin_cannot_create_a_dean(self, fakes, admin, dean):
        with pytest.raises(AccessDeniedError, match="dean_role_reserved"):
            create(fakes, admin, ["dean"])
        assert create(fakes, dean, ["dean"]).user.roles == ("dean",)

    def test_a_dean_cannot_remove_their_own_dean_role(self, fakes, dean):
        with pytest.raises(DomainError) as error:
            assign(fakes, dean, dean.user_id, ["super_admin"])

        assert error.value.code == "own_admin_role"

    def test_the_dean_manages_users_like_the_super_admin(self, fakes, dean):
        user = fakes.accounts.add("sara", roles=("student",))

        assert assign(fakes, dean, user.id, ["supervisor"]).roles == ("supervisor",)

    def test_the_message_is_in_arabic(self, fakes, admin):
        user = fakes.accounts.add("sara", roles=("management",))
        with pytest.raises(AccessDeniedError) as error:
            assign(fakes, admin, user.id, ["dean"])

        with translation.override("ar"):
            assert translation.gettext(error.value.message) != error.value.message


class TestGrantDean:
    def test_gives_the_role_once(self, fakes):
        user = fakes.accounts.add("head", roles=("super_admin",))
        service = GrantDean(fakes.accounts, fakes.audit, fakes.uow)

        assert service.execute("HEAD") is True
        assert fakes.accounts.roles_of(user.id) == {"super_admin", "dean"}
        assert service.execute("head") is False
        assert fakes.audit.actions() == ["update"]

    def test_unknown_user(self, fakes):
        with pytest.raises(NotFoundError):
            GrantDean(fakes.accounts, fakes.audit, fakes.uow).execute("nobody")

    def test_the_command_is_idempotent(self, make_user, capsys):
        user = make_user("head", "management")

        call_command("grant_dean", "head")
        call_command("grant_dean", "head")

        assert set(user.user_roles.values_list("role__code", flat=True)) == {"management", "dean"}
        assert "already a dean" in capsys.readouterr().out

    def test_the_command_refuses_an_unknown_user(self, db):
        with pytest.raises(CommandError, match="nobody"):
            call_command("grant_dean", "nobody")


class TestLogin:
    def test_a_dean_cannot_log_in_to_the_app(self, make_user):
        make_user("dean", RoleCode.DEAN)

        response = login("dean", PASSWORD)

        assert response.status_code == 403
        assert response.json()["code"] == "app_not_allowed"

    def test_a_dean_who_holds_an_app_role_logs_in_with_it(self, make_user):
        make_user("dean", RoleCode.DEAN, RoleCode.SUPERVISOR)

        assert login("dean", PASSWORD).status_code == 200

    def test_a_dean_logs_in_to_the_dashboard(self, make_user, client):
        make_user("dean", RoleCode.DEAN)

        response = client.post(
            "/dashboard/login/", {"username": "dean", "password": PASSWORD}, follow=True
        )

        assert response.wsgi_request.user.is_authenticated
        assert User.objects.get(username="dean").last_login is not None
