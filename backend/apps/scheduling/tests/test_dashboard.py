"""Dashboard screens of the Live chairs group (P1.5b: DB-22, DB-24)."""

import pytest

from apps.accounts.dashboard.navigation import screens_for
from apps.core.application.dtos import Actor
from apps.scheduling import container
from apps.scheduling.application.services import SeatStudentCommand
from apps.scheduling.models import ChairBoardAccess
from apps.setup.models import Chair

from .conftest import IN_MORNING

BOARD = "/dashboard/live-chairs/"
DATA = "/dashboard/live-chairs/data/"
ACCESS = "/dashboard/scheduling/chairboardaccess/"


def _grant(world, user):
    container.grant_board_access().execute(Actor(world.dean.pk, "dean"), user.pk)


def _sidebar_urls(role, user_id):
    return [item.url_name for _group, items in screens_for(role, user_id) for item in items]


@pytest.mark.django_db
class TestBoard:
    def test_dean_sees_board_and_data(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        client = dashboard_as(world.dean)

        page = client.get(BOARD)
        assert page.status_code == 200
        assert DATA in page.content.decode()

        data = client.get(DATA)
        assert data.status_code == 200
        assert data["Cache-Control"] == "private, no-cache"
        clinics = {c["id"]: c for c in data.json()["clinics"]}
        assert clinics[world.clinic.pk]["counts"]["available"] == 2
        assert "patient" not in data.content.decode()

    def test_data_returns_304_until_something_changes(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        client = dashboard_as(world.dean)
        etag = client.get(DATA)["ETag"]

        assert client.get(DATA, HTTP_IF_NONE_MATCH=etag).status_code == 304

        container.seat_student().execute(
            Actor(world.supervisor.pk, "supervisor"),
            SeatStudentCommand(world.chairs[0].pk, [world.students[0].pk]),
        )
        after_seat = client.get(DATA, HTTP_IF_NONE_MATCH=etag)
        assert after_seat.status_code == 200
        etag = after_seat["ETag"]

        container.free_chair().execute(Actor(world.supervisor.pk, "supervisor"), world.chairs[0].pk)
        after_free = client.get(DATA, HTTP_IF_NONE_MATCH=etag)
        assert after_free.status_code == 200
        etag = after_free["ETag"]

        Chair.objects.filter(pk=world.chairs[1].pk).update(label="Z9")
        chair = Chair.objects.get(pk=world.chairs[1].pk)
        chair.save()
        assert client.get(DATA, HTTP_IF_NONE_MATCH=etag).status_code == 200

    @pytest.mark.parametrize("who", ["admin", "manager"])
    def test_refused_without_grant_allowed_with_it(self, world, dashboard_as, at_damascus, who):
        at_damascus(IN_MORNING)
        user = getattr(world, who)
        client = dashboard_as(user)
        role = "super_admin" if who == "admin" else "management"

        assert client.get(BOARD).status_code == 404
        assert client.get(DATA).status_code == 404
        assert "scheduling_live_board" not in _sidebar_urls(role, user.pk)

        _grant(world, user)
        assert client.get(BOARD).status_code == 200
        assert client.get(DATA).status_code == 200
        assert "scheduling_live_board" in _sidebar_urls(role, user.pk)

        container.revoke_board_access().execute(Actor(world.dean.pk, "dean"), user.pk)
        assert client.get(BOARD).status_code == 404

    def test_anonymous_goes_to_login(self, world, client):
        response = client.get(BOARD)
        assert response.status_code == 302
        assert "login" in response["Location"]

    def test_the_path_names_the_board_and_not_board_access(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        response = dashboard_as(world.dean).get(BOARD)

        assert "opts" not in response.context
        assert response.context["content_title"] == "Live chair board"

    def test_arabic_board(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        page = dashboard_as(world.dean, language="ar").get(BOARD).content.decode()

        assert 'dir="rtl"' in page


@pytest.mark.django_db
class TestBoardAccessScreen:
    def test_dean_grants_and_removes(self, world, dashboard_as):
        client = dashboard_as(world.dean)
        assert client.get(ACCESS).status_code == 200

        add = client.get(f"{ACCESS}add/")
        assert add.status_code == 302
        form = client.get(add["Location"])
        assert form.status_code == 200
        assert world.manager.username in form.content.decode() or "مستخدم" in form.content.decode()

        posted = client.post(add["Location"], {"user": world.manager.pk})
        assert posted.status_code == 302
        grant = ChairBoardAccess.objects.get(user=world.manager)

        removed = client.post(ACCESS, {"action": "remove_selected", "_selected_action": [grant.pk]})
        assert removed.status_code == 302
        assert not ChairBoardAccess.objects.filter(user=world.manager).exists()

    def test_grant_to_a_supervisor_is_refused(self, world, dashboard_as):
        client = dashboard_as(world.dean)
        url = client.get(f"{ACCESS}add/")["Location"]

        response = client.post(url, {"user": world.supervisor.pk})

        assert response.status_code == 200
        assert not ChairBoardAccess.objects.exists()

    @pytest.mark.parametrize("who", ["admin", "manager"])
    def test_only_the_dean_manages_access(self, world, dashboard_as, who):
        client = dashboard_as(getattr(world, who))

        assert client.get(ACCESS).status_code == 403
