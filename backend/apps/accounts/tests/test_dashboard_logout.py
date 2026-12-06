"""Logging out of the dashboard: every dashboard role, every gate, a stale tab, a typed URL
(decisions.md, 2026-12-06)."""

import pytest
from django.contrib.messages import get_messages
from django.test import Client

from apps.core.models import AuditLog

from .conftest import PASSWORD

pytestmark = pytest.mark.django_db

DASHBOARD_ROLES = ["dean", "super_admin", "management", "reception", "supervisor"]
LOGIN = "/dashboard/login/"
LOGOUT = "/dashboard/logout/"


def is_logged_out(client) -> bool:
    response = client.get("/dashboard/")
    return response.status_code == 302 and response["Location"].startswith(LOGIN)


def browser(user) -> Client:
    """A client that checks CSRF tokens like a browser, logged in through the login form."""
    client = Client(enforce_csrf_checks=True, HTTP_ACCEPT_LANGUAGE="en")
    client.cookies["django_language"] = "en"
    client.get(LOGIN)
    response = client.post(
        LOGIN,
        {
            "username": user.username,
            "password": PASSWORD,
            "csrfmiddlewaretoken": client.cookies["csrftoken"].value,
        },
    )
    assert response.status_code == 302
    return client


@pytest.mark.parametrize("role", DASHBOARD_ROLES)
def test_each_role_logs_out_to_the_login_page(dashboard, role):
    client = dashboard(role)
    assert client.get("/dashboard/", follow=True).status_code == 200

    response = client.post(LOGOUT)

    assert response.status_code == 302
    assert response["Location"] == LOGIN
    assert is_logged_out(client)
    assert [str(m) for m in get_messages(response.wsgi_request)] == ["You have logged out."]


def test_the_login_page_says_the_user_logged_out(dashboard):
    client = dashboard("reception")

    response = client.post(LOGOUT, follow=True)

    assert response.status_code == 200
    assert "You have logged out." in response.content.decode()


def test_the_logout_is_audited(dashboard):
    client = dashboard("supervisor")

    client.post(LOGOUT)

    entry = AuditLog.objects.get(action="logout", user=client.user)
    assert entry.object_id == str(client.user.pk)
    assert entry.changes == {"channel": "dashboard"}


def test_the_account_menu_button_logs_out_with_csrf_checks(make_user):
    client = browser(make_user("rec", "reception"))
    page = client.get("/dashboard/", follow=True).content.decode()
    assert f'id="logout-form" method="post" action="{LOGOUT}"' in page

    response = client.post(LOGOUT, {"csrfmiddlewaretoken": client.cookies["csrftoken"].value})

    assert response.status_code == 302
    assert is_logged_out(client)


def test_a_tab_opened_before_the_last_login_still_logs_out(make_user):
    """The CSRF token changes at every login, so the old tab's token is stale."""
    client = browser(make_user("rec", "reception"))
    stale_token = client.cookies["csrftoken"].value
    client.post(LOGOUT, {"csrfmiddlewaretoken": stale_token})
    client.post(  # logged in again (in another tab): a new CSRF token
        LOGIN,
        {
            "username": "rec",
            "password": PASSWORD,
            "csrfmiddlewaretoken": client.cookies["csrftoken"].value,
        },
    )
    assert not is_logged_out(client)

    response = client.post(LOGOUT, {"csrfmiddlewaretoken": stale_token})

    assert response.status_code == 302
    assert is_logged_out(client)


def test_opening_the_logout_url_asks_to_confirm(dashboard):
    client = dashboard("management")

    response = client.get(LOGOUT)

    assert response.status_code == 200
    assert "Do you want to log out of the dashboard?" in response.content.decode()
    assert not is_logged_out(client)  # GET never logs out


def test_the_logout_url_sends_a_visitor_to_the_login_page(client):
    for response in (client.get(LOGOUT), client.post(LOGOUT)):
        assert response.status_code == 302
        assert response["Location"] == LOGIN


@pytest.mark.parametrize(
    ("roles", "fields"),
    [
        (("super_admin",), {"must_change_password": True}),  # the password gate
        (("reception", "supervisor"), {}),  # the role gate: no role chosen yet
    ],
)
def test_a_user_held_at_a_gate_can_log_out(dashboard, roles, fields):
    client = dashboard(*roles, **fields)
    assert client.get(LOGOUT).status_code == 200

    client.post(LOGOUT)

    assert is_logged_out(client)


def test_a_user_without_a_dashboard_role_can_end_their_session(dashboard):
    client = dashboard("student")

    client.post(LOGOUT)

    assert "_auth_user_id" not in client.session


def test_the_language_is_kept_after_logging_out(dashboard):
    client = dashboard("reception")  # English, from the language cookie

    response = client.post(LOGOUT, follow=True)

    assert response.wsgi_request.LANGUAGE_CODE == "en"


def test_other_methods_are_refused(dashboard):
    assert dashboard("reception").put(LOGOUT).status_code == 405
