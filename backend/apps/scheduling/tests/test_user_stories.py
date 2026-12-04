"""US-25 and US-26 (P1.5b), US-20 and US-21 (P1.8), one test per acceptance criterion,
through the real services, API and dashboard."""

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


# --- US-20 and US-21 (P1.8) ------------------------------------------------------------------


def _suggest(world, start, end):
    from datetime import date

    from apps.scheduling.application.services import SuggestDistributionCommand

    return container.suggest_distribution().execute(
        Actor(world.admin.pk, "super_admin"),
        SuggestDistributionCommand(
            world.clinic.pk, world.course.pk, date.fromisoformat(start), date.fromisoformat(end)
        ),
    )


@pytest.mark.django_db
class TestUS20:
    def test_us20_suggestion_fills_chairs_up_to_students_per_chair(self, world, at_damascus):
        from collections import Counter

        at_damascus(IN_MORNING)
        setup.facade().set_chair_status(
            world.chairs[1].pk, ChairStatus.OUT_OF_SERVICE, reason="Pump", by_user_id=None
        )

        suggestion = _suggest(world, "2026-12-01", "2026-12-03")

        per_chair = Counter((e.day, e.session_id, e.chair_id) for e in suggestion)
        assert per_chair
        assert max(per_chair.values()) == world.course.students_per_chair

    def test_us20_suggestion_never_uses_out_of_service_chairs(self, world, at_damascus):
        at_damascus(IN_MORNING)

        suggestion = _suggest(world, "2026-12-01", "2026-12-03")

        assert world.broken.pk not in {e.chair_id for e in suggestion}

    def test_us20_changes_are_saved_per_date_and_session(self, world, dashboard_as, at_damascus):
        from apps.scheduling.models import ChairAssignment

        at_damascus(IN_MORNING)
        client = dashboard_as(world.admin)
        url = (
            f"/dashboard/scheduling/chairassignment/planner/?clinic={world.clinic.pk}"
            f"&course={world.course.pk}&start=2026-12-02&end=2026-12-02"
        )
        suggestion = _suggest(world, "2026-12-02", "2026-12-02")
        entries = [
            {
                "day": e.day.isoformat(),
                "session_id": e.session_id,
                "chair_id": e.chair_id,
                "student_id": e.student_id,
            }
            for e in suggestion
        ]
        import json

        client.post(url, {"action": "save", "entries": json.dumps(entries), "slots": "[]"})
        first = entries[0]
        client.post(
            url,
            {
                "action": "save",
                "entries": "[]",
                "slots": json.dumps([{"day": first["day"], "session_id": first["session_id"]}]),
            },
        )

        rows = ChairAssignment.objects.filter(date="2026-12-02")
        assert first["session_id"] not in set(rows.values_list("session_id", flat=True))
        assert rows.count() == sum(e["session_id"] != first["session_id"] for e in entries)


@pytest.mark.django_db
class TestUS21:
    def _planned(self, world, at_damascus):
        from datetime import date

        from apps.scheduling.application.dtos import DistributionEntry
        from apps.scheduling.application.services import SaveDistributionCommand
        from apps.setup.models import Session

        at_damascus(IN_MORNING)
        sessions = list(Session.objects.filter(clinic=world.clinic).order_by("order"))
        day = date(2026, 12, 1)
        entries = tuple(
            DistributionEntry(day, session.pk, world.chairs[0].pk, student.pk)
            for session in sessions
            for student in world.students[:2]
        )
        container.save_distribution().execute(
            Actor(world.admin.pk, "super_admin"),
            SaveDistributionCommand(world.clinic.pk, world.course.pk, (), entries),
        )
        return day

    def test_us21_each_student_in_each_session_marked_present_or_absent(
        self, world, sup, at_damascus
    ):
        day = self._planned(world, at_damascus)
        grid = sup.get(f"/api/v1/clinics/{world.clinic.pk}/today/").json()
        ids = [s["assignment_id"] for cell in grid["cells"] for s in cell["students"]]
        assert len(ids) == 4  # two students in each of the two sessions

        marks = [{"assignment_id": pk, "present": n % 2 == 0} for n, pk in enumerate(ids)]
        assert sup.post("/api/v1/attendance/", {"marks": marks}, format="json").status_code == 200

        rows = container.facade().assignments_on(world.clinic.pk, day)
        assert sorted(a.present for a in rows) == [False, False, True, True]

    def test_us21_the_daily_report_reads_the_attendance(self, world, sup, at_damascus):
        day = self._planned(world, at_damascus)
        first = container.facade().assignments_on(world.clinic.pk, day)[0]
        sup.post(
            "/api/v1/attendance/",
            {"marks": [{"assignment_id": first.id, "present": True}]},
            format="json",
        )

        # F8 (P1.11) reads the facade: the distribution with each student's attendance.
        rows = container.facade().assignments_on(world.clinic.pk, day)
        assert {a.id: a.present for a in rows}[first.id] is True
        assert {a.present for a in rows if a.id != first.id} == {None}
