"""US-25 and US-26 (P1.5b), one test per acceptance criterion, through the real API and
dashboard."""

from pathlib import Path

import pytest

from apps.core.application.dtos import Actor
from apps.scheduling import container
from apps.setup import container as setup
from apps.setup.application.dtos import ChairStatus

from .conftest import IN_MORNING, MORNING_END

DATA = "/dashboard/live-chairs/data/"
STATIC = Path(__file__).resolve().parents[1] / "static" / "scheduling"


def _clinic(client, world):
    return next(c for c in client.get(DATA).json()["clinics"] if c["id"] == world.clinic.pk)


def _chair(clinic, chair):
    return next(c for c in clinic["chairs"] if c["id"] == chair.pk)


@pytest.fixture
def board(world, dashboard_as, at_damascus):
    at_damascus(IN_MORNING)
    return dashboard_as(world.dean)


@pytest.fixture
def sup(world, api_as):
    return api_as(world.supervisor)


@pytest.mark.django_db
class TestUS25:
    def test_us25_floor_plan_named_chairs_states_and_counts(self, world, board):
        clinic = _clinic(board, world)

        assert (clinic["layout_rows"], clinic["layout_cols"]) == (2, 6)
        named = _chair(clinic, world.chairs[0])
        assert (named["display_name"], named["layout_row"], named["layout_col"]) == ("A1", 1, 1)
        assert {c["state"] for c in clinic["chairs"]} == {"available", "out_of_service"}
        assert clinic["counts"] == {
            "out_of_service": 1,
            "busy": 0,
            "reserved": 0,
            "available": 2,
        }

    def test_us25_seated_chair_shows_busy_within_15_seconds(self, world, board, sup):
        etag = board.get(DATA)["ETag"]
        seated = sup.post(
            f"/api/v1/chairs/{world.chairs[0].pk}/seat/",
            {"student_ids": [world.students[0].pk]},
            format="json",
        )
        assert seated.status_code == 201

        # The page asks every 10 seconds; the next answer is new and shows the chair busy.
        assert "REFRESH_MS = 10000" in (STATIC / "live_board.js").read_text()
        response = board.get(DATA, HTTP_IF_NONE_MATCH=etag)
        assert response.status_code == 200
        assert _chair(response.json()["clinics"][0], world.chairs[0])["state"] == "busy"

    def test_us25_out_of_service_chair_shows_its_reason(self, world, board):
        setup.facade().set_chair_status(
            world.chairs[1].pk, ChairStatus.OUT_OF_SERVICE, reason="Compressor", by_user_id=None
        )

        chair = _chair(_clinic(board, world), world.chairs[1])

        assert chair["state"] == "out_of_service"
        assert chair["status_reason"] == "Compressor"
        assert chair["status_since"] is not None

    def test_us25_board_needs_the_deans_grant(self, world, dashboard_as):
        client = dashboard_as(world.manager)
        assert client.get(DATA).status_code == 404

        container.grant_board_access().execute(Actor(world.dean.pk, "dean"), world.manager.pk)

        assert client.get(DATA).status_code == 200


@pytest.mark.django_db
class TestUS26:
    def test_us26_chair_table_shows_each_state(self, world, sup, at_damascus):
        at_damascus(IN_MORNING)

        body = sup.get(f"/api/v1/clinics/{world.clinic.pk}/chairs/now/").json()

        assert {c["id"]: c["state"] for c in body["chairs"]} == {
            world.chairs[0].pk: "available",
            world.chairs[1].pk: "available",
            world.broken.pk: "out_of_service",
        }

    def test_us26_only_a_free_in_service_chair_in_a_session_in_my_clinics(
        self, world, sup, at_damascus
    ):
        clock = at_damascus(IN_MORNING)
        url = "/api/v1/chairs/{}/seat/"
        one = {"student_ids": [world.students[0].pk]}
        two = {"student_ids": [world.students[1].pk]}

        assert sup.post(url.format(world.broken.pk), one, format="json").status_code == 409
        assert sup.post(url.format(world.other_chair.pk), one, format="json").status_code == 404
        clock.set(MORNING_END)  # 10:00, between the sessions
        assert sup.post(url.format(world.chairs[0].pk), one, format="json").status_code == 400
        clock.set(IN_MORNING)
        assert sup.post(url.format(world.chairs[0].pk), one, format="json").status_code == 201
        busy = sup.post(url.format(world.chairs[0].pk), two, format="json")
        assert (busy.status_code, busy.json()["code"]) == (409, "chair_busy")

    def test_us26_freeing_makes_the_chair_available(self, world, sup, at_damascus):
        at_damascus(IN_MORNING)
        chair = world.chairs[0]
        sup.post(
            f"/api/v1/chairs/{chair.pk}/seat/",
            {"student_ids": [world.students[0].pk]},
            format="json",
        )

        assert sup.post(f"/api/v1/chairs/{chair.pk}/free/").status_code == 200

        body = sup.get(f"/api/v1/clinics/{world.clinic.pk}/chairs/now/").json()
        assert _chair(body, chair)["state"] == "available"

    def test_us26_session_end_makes_the_chair_available(self, world, sup, at_damascus):
        from apps.scheduling.tasks import end_finished_occupancies

        clock = at_damascus(IN_MORNING)
        chair = world.chairs[0]
        sup.post(
            f"/api/v1/chairs/{chair.pk}/seat/",
            {"student_ids": [world.students[0].pk]},
            format="json",
        )

        clock.set(MORNING_END)
        assert end_finished_occupancies() == 1

        body = sup.get(f"/api/v1/clinics/{world.clinic.pk}/chairs/now/").json()
        assert _chair(body, chair)["state"] == "available"
