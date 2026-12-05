"""The OpenAPI outline of the Release 1 endpoints (P0.5, design section 7).

Every planned endpoint is in the schema, refuses the roles that will not be allowed (403) and
anonymous callers (401), and answers the allowed roles with 501 ``not_implemented``. When a
module builds an endpoint, its placeholder disappears from this test on its own.
"""

import re

import pytest
from django.urls import URLPattern, URLResolver, get_resolver
from rest_framework.test import APIClient

from apps.accounts.domain.roles import APP_ROLES, RoleCode
from apps.accounts.models import Role, User, UserRole
from apps.accounts.testing.api import bearer, login

pytestmark = pytest.mark.django_db

PASSWORD = "Strong-Pass-2026"


def _walk(patterns, prefix=""):
    for pattern in patterns:
        if isinstance(pattern, URLResolver):
            yield from _walk(pattern.url_patterns, prefix + str(pattern.pattern))
        elif isinstance(pattern, URLPattern):
            yield prefix + str(pattern.pattern), pattern.callback


def planned_operations():
    """(path, method, Planned) for every placeholder endpoint."""
    for route, callback in _walk(get_resolver().url_patterns):
        view = getattr(callback, "view_class", None)
        for method, planned in getattr(view, "planned_operations", {}).items():
            path = "/" + re.sub(r"<int:\w+>", "1", route)
            yield path, method, planned


PLANNED = sorted(planned_operations(), key=lambda op: (op[0], op[1]))


def _schema_path(path: str) -> str:
    return re.sub(r"/1/", "/{id}/", path)


def _call(client, method, path):
    return getattr(client, method)(path, {}, format="json")


@pytest.fixture
def token_for():
    def make(role: str) -> str:
        user = User.objects.create_user(f"user_{role}", PASSWORD, full_name_ar="مستخدم")
        UserRole.objects.create(user=user, role=Role.objects.get(code=role))
        response = login(user.username, PASSWORD)
        assert response.status_code == 200, response.json()
        return response.json()["access"]

    return make


def test_every_release1_endpoint_is_built():
    planned = {(_schema_path(path), method) for path, method, _ in PLANNED}

    assert len(planned) == len(PLANNED)
    # Built endpoints leave this list; their module's tests take over (P1.1: /lookups/,
    # /clinics/; P1.3: /patients/ and /diagnosis-queue/; P1.4: /diagnoses/; P1.5: /media/;
    # P1.6: /workcards/, /cases/, /steps/, /approvals/; P1.7: /referrals/; P1.8: /schedule/,
    # /clinics/{id}/today/, /attendance/; P1.9: /rounds/, /tickets/, /chairs/{id}/status/,
    # /chairs/{id}/history/; P1.10: /notifications/). Every Release 1 endpoint is now built.
    assert planned == set()


def test_built_endpoints_are_no_longer_planned():
    planned = {(_schema_path(path), method) for path, method, _ in PLANNED}

    assert not {path for path, _ in planned} & {
        "/api/v1/patients/",
        "/api/v1/patients/{id}/",
        "/api/v1/patients/{id}/transfer/",
        "/api/v1/diagnosis-queue/",
        "/api/v1/diagnosis-queue/{id}/assign/",
        "/api/v1/diagnoses/",
        "/api/v1/diagnoses/{id}/",
        "/api/v1/diagnoses/{id}/submit/",
        "/api/v1/diagnoses/{id}/approve/",
        "/api/v1/diagnoses/{id}/return/",
        "/api/v1/rounds/",
        "/api/v1/tickets/",
        "/api/v1/tickets/{id}/start/",
        "/api/v1/tickets/{id}/external/",
        "/api/v1/tickets/{id}/resolve/",
        "/api/v1/chairs/{id}/status/",
        "/api/v1/chairs/{id}/history/",
        "/api/v1/notifications/",
        "/api/v1/notifications/read/",
    }


def test_deferred_endpoints_are_not_planned():
    planned = {(_schema_path(path), method) for path, method, _ in PLANNED}

    assert ("/api/v1/cases/", "post") not in planned  # lab cases (ST-10)
    assert not {path for path, _ in planned} & {"/api/v1/logbook/", "/api/v1/case-finder/"}


def test_the_schema_has_every_planned_operation():
    schema = APIClient().get("/api/v1/schema/?format=json").json()

    for path, method, _ in PLANNED:
        operation = schema["paths"][_schema_path(path)][method]
        assert "501" in operation["responses"], (path, method)


@pytest.mark.parametrize(
    ("path", "method", "role"),
    [
        (path, method, role)
        for path, method, p in PLANNED
        # The dean uses the dashboard only: the app login refuses a dean (P1.5b).
        for role in sorted(p.permission.allowed_roles & APP_ROLES)
    ],
)
def test_allowed_roles_get_not_implemented(token_for, path, method, role):
    response = _call(bearer(token_for(role)), method, path)

    assert response.status_code == 501
    assert response.json()["code"] == "not_implemented"
    assert response.json()["details"]["planned_in"].startswith("P1.")


@pytest.mark.parametrize(
    ("path", "method", "role"),
    [
        (path, method, next(r for r in RoleCode if r in APP_ROLES - p.permission.allowed_roles))
        for path, method, p in PLANNED
        if APP_ROLES - p.permission.allowed_roles
    ],
)
def test_another_role_is_refused(token_for, path, method, role):
    response = _call(bearer(token_for(role)), method, path)

    assert response.status_code == 403
    assert response.json()["code"] == "permission_denied"


@pytest.mark.parametrize(("path", "method"), [(path, method) for path, method, _ in PLANNED])
def test_anonymous_callers_are_refused(path, method):
    response = _call(APIClient(), method, path)

    assert response.status_code == 401


@pytest.mark.urls("tests.testapp.urls")
def test_the_message_is_in_arabic(token_for):
    client = bearer(token_for("technician"), language="ar")

    response = client.get("/api/v1/test/planned/")

    assert response.status_code == 501

    assert response.json()["message"] == "هذه الواجهة مخطط لها ولم تُبنَ بعد."
