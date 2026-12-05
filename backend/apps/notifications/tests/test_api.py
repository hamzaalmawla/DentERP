"""GET /notifications/ and POST /notifications/read/ (ST-14, SV-14, US-24): every role reads
and marks only its own notifications."""

import pytest
from rest_framework.test import APIClient

from apps.core.application.dtos import NotificationTarget
from apps.notifications.domain.notification import NewNotification
from apps.notifications.infrastructure.repositories import OrmNotificationRepository
from apps.notifications.models import Notification

pytestmark = pytest.mark.django_db

LIST = "/api/v1/notifications/"
READ = "/api/v1/notifications/read/"


def _notify(user, count=1, type="step_returned"):
    return OrmNotificationRepository().create(
        [
            NewNotification(user.pk, type, f"Title {n}", "Body", NotificationTarget("case", 7))
            for n in range(count)
        ]
    )


@pytest.mark.parametrize(
    "role", ["student", "supervisor", "technician", "reception", "management", "super_admin"]
)
def test_every_role_reads_its_notifications(make_user, api_as, role):
    user = make_user("someone", role)
    [pk] = _notify(user)

    response = api_as(user).get(LIST)

    assert response.status_code == 200
    body = response.json()
    assert (body["count"], body["unread_count"], body["next"], body["previous"]) == (
        1,
        1,
        None,
        None,
    )
    [item] = body["results"]
    assert item["id"] == pk
    assert item["type"] == "step_returned"
    assert (item["title"], item["body"]) == ("Title 0", "Body")
    assert item["target"] == {"kind": "case", "object_id": 7}
    assert item["read_at"] is None
    assert item["created_at"].endswith("Z")


def test_newest_first_with_pages(make_user, api_as):
    sara = make_user("sara", "student")
    ids = _notify(sara, count=3)

    first = api_as(sara).get(LIST, {"page_size": 2}).json()
    second = api_as(sara).get(first["next"]).json()

    assert [n["id"] for n in first["results"]] == [ids[2], ids[1]]
    assert first["count"] == 3
    assert [n["id"] for n in second["results"]] == [ids[0]]
    assert second["next"] is None
    assert "page=" not in second["previous"]


def test_a_user_cannot_read_another_users_notifications(make_user, api_as):
    sara, omar = make_user("sara", "student"), make_user("omar", "student")
    _notify(omar, count=2)

    body = api_as(sara).get(LIST).json()

    assert (body["count"], body["unread_count"], body["results"]) == (0, 0, [])


def test_mark_read_by_ids(make_user, api_as):
    sara = make_user("sara", "student")
    first, second = _notify(sara, count=2)

    response = api_as(sara).post(READ, {"ids": [first]}, format="json")

    assert response.status_code == 200
    assert response.json() == {"marked": 1, "unread_count": 1}
    assert Notification.objects.get(pk=first).read_at is not None
    assert Notification.objects.get(pk=second).read_at is None
    assert api_as(sara).get(LIST).json()["unread_count"] == 1


def test_mark_all_read(make_user, api_as):
    sara = make_user("sara", "supervisor")
    _notify(sara, count=3)

    response = api_as(sara).post(READ, {"all": True}, format="json")

    assert response.json() == {"marked": 3, "unread_count": 0}


def test_a_user_cannot_mark_another_users_notifications(make_user, api_as):
    sara, omar = make_user("sara", "student"), make_user("omar", "student")
    [theirs] = _notify(omar)

    by_id = api_as(sara).post(READ, {"ids": [theirs]}, format="json")
    every = api_as(sara).post(READ, {"all": True}, format="json")

    assert by_id.json() == {"marked": 0, "unread_count": 0}
    assert every.json()["marked"] == 0
    assert Notification.objects.get(pk=theirs).read_at is None


@pytest.mark.parametrize("body", [{}, {"ids": [1], "all": True}, {"all": False}, {"ids": "x"}])
def test_either_ids_or_all(make_user, api_as, body):
    sara = make_user("sara", "student")

    response = api_as(sara).post(READ, body, format="json")

    assert response.status_code == 400


def test_the_arabic_error(make_user, api_as):
    sara = make_user("sara", "student")

    response = api_as(sara, language="ar").post(READ, {}, format="json")

    assert response.status_code == 400
    assert "المعرّفات" in str(response.json())


@pytest.mark.parametrize(("method", "url"), [("get", LIST), ("post", READ)])
def test_login_is_required(method, url):
    assert getattr(APIClient(), method)(url).status_code == 401
