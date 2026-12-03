"""The dean holds every right of the super admin (P1.5b, ADMIN_ROLES).

Walks every API view and every dashboard screen on main and checks that a dean gets what a
super admin gets wherever the super admin is let in. The dean cannot log in to the app
(``app_not_allowed``), so the API part gives the dean a token directly: it checks the
permission checks behind the login, the rights a dean holding an app role would act with.
"""

import re

import pytest
from django.conf import settings
from django.test import Client
from django.urls import URLPattern, URLResolver, get_resolver

from apps.accounts.dashboard import navigation
from apps.accounts.infrastructure.tokens import SimpleJwtTokenIssuer
from apps.accounts.models import Role, User, UserRole
from apps.accounts.testing.api import bearer

pytestmark = pytest.mark.django_db

METHODS = ("get", "post", "put", "patch", "delete")


def _walk(patterns, prefix=""):
    for pattern in patterns:
        if isinstance(pattern, URLResolver):
            yield from _walk(pattern.url_patterns, prefix + str(pattern.pattern))
        elif isinstance(pattern, URLPattern):
            yield prefix + str(pattern.pattern), pattern.callback


def api_operations():
    for route, callback in _walk(get_resolver().url_patterns):
        if not route.startswith("api/v1/"):
            continue
        view = getattr(callback, "view_class", None)
        if view is None:
            continue
        path = "/" + re.sub(r"<\w+:\w+>", "1", route).replace("^", "").replace("$", "")
        for method in METHODS:
            if hasattr(view, method):
                yield path, method


API_OPERATIONS = sorted(set(api_operations()))


def _user(username: str, role: str) -> User:
    user = User.objects.create_user(username, "Strong-Pass-2026", full_name_ar=username)
    UserRole.objects.create(user=user, role=Role.objects.get(code=role))
    return user


@pytest.fixture
def api_clients():
    def client(role):
        token = SimpleJwtTokenIssuer().issue(_user(f"w_{role}", role).pk).access
        return bearer(token)

    return client("super_admin"), client("dean")


def test_the_walk_finds_the_api():
    assert ("/api/v1/clinics/", "get") in API_OPERATIONS
    assert ("/api/v1/approvals/", "get") in API_OPERATIONS
    assert ("/api/v1/chairs/1/seat/", "post") in API_OPERATIONS


@pytest.mark.parametrize(("path", "method"), API_OPERATIONS)
def test_the_dean_passes_every_super_admin_api_check(api_clients, path, method):
    admin, dean = api_clients
    expected = getattr(admin, method)(path, {}, format="json").status_code
    if expected in (401, 403):
        pytest.skip("not a super admin endpoint")

    assert getattr(dean, method)(path, {}, format="json").status_code == expected


def _dashboard(role: str) -> Client:
    client = Client()
    client.cookies[settings.LANGUAGE_COOKIE_NAME] = "en"
    client.force_login(_user(f"d_{role}", role))
    return client


def dashboard_urls() -> list[str]:
    urls = set()
    for screen in navigation.screens():
        if "super_admin" not in screen.roles or (link := screen.link()) is None:
            continue
        urls.add(link)
        if screen.model is not None:
            urls.add(link + "add/")
    return sorted(urls)


def test_the_dean_opens_every_super_admin_screen():
    admin, dean = _dashboard("super_admin"), _dashboard("dean")
    checked = 0
    for url in dashboard_urls():
        expected = admin.get(url).status_code
        if expected in (403, 404):
            continue  # not a super admin screen (Board access, the board without a grant)
        assert dean.get(url).status_code == expected, url
        checked += 1

    assert checked > 20


def test_the_dean_sees_every_sidebar_item_of_the_super_admin():
    def items(client):
        response = client.get("/dashboard/", follow=True)
        return {
            str(item["title"])
            for group in response.context["sidebar_navigation"]
            for item in group["items"]
        }

    admin_items = items(_dashboard("super_admin"))
    dean_items = items(_dashboard("dean"))

    assert admin_items < dean_items
    assert {"Live chair board", "Board access"} <= dean_items - admin_items
