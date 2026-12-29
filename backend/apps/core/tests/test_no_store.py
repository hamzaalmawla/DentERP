"""ADR-7ZADWZVWJH4CF, point 5: a browser keeps no answer of the API."""

import pytest
from django.http import HttpResponse
from django.test import Client, RequestFactory

from apps.core.infrastructure.no_store import ApiNoStoreMiddleware


def answer(path: str, **headers) -> HttpResponse:
    middleware = ApiNoStoreMiddleware(lambda request: HttpResponse("x", headers=headers))
    return middleware(RequestFactory().get(path))


def test_an_api_answer_is_not_stored():
    assert answer("/api/v1/patients/")["Cache-Control"] == "no-store"


def test_an_endpoint_may_decide_otherwise():
    kept = answer("/api/v1/lookups/", **{"Cache-Control": "private, max-age=60"})

    assert kept["Cache-Control"] == "private, max-age=60"


def test_pages_outside_the_api_are_left_alone():
    assert "Cache-Control" not in answer("/dashboard/")


@pytest.mark.django_db
@pytest.mark.parametrize(
    ("path", "status"),
    [("/api/v1/me/", 401), ("/api/v1/nothing-here/", 404), ("/api/v1/me", 301)],
)
def test_refusals_and_redirects_too(path, status):
    response = Client().get(path)

    assert response.status_code == status
    assert response["Cache-Control"] == "no-store"


@pytest.mark.django_db
def test_a_refused_login_too():
    response = Client().post("/api/v1/auth/login/", {"username": "x", "password": "y"})

    assert response.status_code == 400
    assert response["Cache-Control"] == "no-store"
