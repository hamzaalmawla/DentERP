"""Maintenance endpoints (P1.9): every endpoint with the allowed roles and a forbidden one."""

import pytest

from apps.maintenance.models import ChairCheck, Round, Ticket
from apps.setup.models import Chair

pytestmark = pytest.mark.django_db


def _round(client, world, failed=(), kind="morning"):
    return client.post(
        "/api/v1/rounds/",
        {"clinic_id": world.clinic.pk, "kind": kind, "failed": list(failed)},
        format="json",
    )


def _report(client, world, chair=None, category=None, text="المقعد لا يتحرك"):
    return client.post(
        "/api/v1/tickets/",
        {
            "chair_id": (chair or world.chair_a).pk,
            "category_id": (category or world.broken).pk,
            "description": text,
        },
        format="json",
    )


def test_us18_all_ok_round_in_one_request(world, api_as):
    response = _round(api_as(world.tech), world)

    assert response.status_code == 201, response.json()
    body = response.json()
    assert (body["failed_checks"], len(body["checks"]), body["ticket_ids"]) == (0, 4, [])
    again = _round(api_as(world.tech), world)
    assert (again.status_code, again.json()["code"]) == (409, "round_exists")
    assert _round(api_as(world.tech), world, kind="afternoon").status_code == 201


def test_failed_check_opens_a_ticket_and_takes_the_chair_out(world, api_as):
    tech = api_as(world.tech)
    refused = _round(
        tech,
        world,
        [
            {
                "chair_id": world.chair_a.pk,
                "item_id": world.clean.pk,
                "note": "",
                "category_id": world.broken.pk,
            }
        ],
    )
    assert (refused.status_code, refused.json()["code"]) == (400, "note_required")
    assert not Round.objects.exists()

    response = _round(
        tech,
        world,
        [
            {
                "chair_id": world.chair_a.pk,
                "item_id": world.clean.pk,
                "note": "مكسور",
                "category_id": world.broken.pk,
            }
        ],
    )
    assert response.status_code == 201, response.json()
    [ticket_id] = response.json()["ticket_ids"]
    ticket = Ticket.objects.get(pk=ticket_id)
    check = ChairCheck.objects.get(ok=False)
    assert (ticket.chair_id, ticket.chair_check_id, check.round_id) == (
        world.chair_a.pk,
        check.pk,
        response.json()["id"],
    )
    assert Chair.objects.get(pk=world.chair_a.pk).status == "out_of_service"


def test_ticket_flow_and_chair_back_in_service(world, api_as):
    supervisor = api_as(world.supervisor)
    tech = api_as(world.tech)
    created = _report(supervisor, world)
    assert created.status_code == 201, created.json()
    pk = created.json()["id"]
    assert Chair.objects.get(pk=world.chair_a.pk).status == "out_of_service"

    refused = tech.post(f"/api/v1/tickets/{pk}/resolve/", {"resolution": "x"}, format="json")
    assert (refused.status_code, refused.json()["code"]) == (409, "ticket_status")
    assert tech.post(f"/api/v1/tickets/{pk}/start/").json()["status"] == "in_progress"
    no_note = tech.post(f"/api/v1/tickets/{pk}/external/", {"note": " "}, format="json")
    assert (no_note.status_code, no_note.json()["code"]) == (400, "note_required")
    external = tech.post(f"/api/v1/tickets/{pk}/external/", {"note": "الوكيل"}, format="json")
    assert (external.json()["status"], external.json()["is_external"]) == ("external_repair", True)
    no_repair = tech.post(f"/api/v1/tickets/{pk}/resolve/", {"resolution": ""}, format="json")
    assert no_repair.json()["code"] == "note_required"
    resolved = tech.post(f"/api/v1/tickets/{pk}/resolve/", {"resolution": "تم"}, format="json")
    assert resolved.status_code == 200, resolved.json()
    assert resolved.json()["resolved_by_id"] == world.tech.pk
    assert Chair.objects.get(pk=world.chair_a.pk).status == "in_service"


def test_ticket_list_scope(world, api_as):
    mine = _report(api_as(world.supervisor), world, category=world.scratch).json()["id"]
    other = _report(api_as(world.tech), world, chair=world.other_chair, category=world.scratch)
    other = other.json()["id"]

    assert [t["id"] for t in api_as(world.tech).get("/api/v1/tickets/").json()] == [mine, other]
    assert [t["id"] for t in api_as(world.supervisor).get("/api/v1/tickets/").json()] == [mine]
    by_clinic = api_as(world.tech).get(f"/api/v1/tickets/?clinic={world.other_clinic.pk}")
    assert [t["id"] for t in by_clinic.json()] == [other]
    unresolved = api_as(world.tech).get("/api/v1/tickets/?unresolved=1&status=open")
    assert len(unresolved.json()) == 2


def test_supervisor_reports_only_in_their_clinics(world, api_as):
    response = _report(api_as(world.supervisor), world, chair=world.other_chair)
    assert response.status_code == 404


def test_ticket_responses_contain_no_patient_data(world, api_as):
    pk = _report(api_as(world.tech), world).json()["id"]
    bodies = [
        api_as(world.tech).get("/api/v1/tickets/").json()[0],
        api_as(world.tech).post(f"/api/v1/tickets/{pk}/start/").json(),
        api_as(world.tech).get(f"/api/v1/chairs/{world.chair_a.pk}/history/").json(),
    ]
    for body in bodies:
        assert "patient" not in repr(body).lower()


def test_manual_chair_status_needs_a_reason(world, api_as):
    tech = api_as(world.tech)
    url = f"/api/v1/chairs/{world.chair_b.pk}/status/"

    refused = tech.post(url, {"status": "out_of_service", "reason": " "}, format="json")
    assert (refused.status_code, refused.json()["code"]) == (400, "reason_required")
    ok = tech.post(url, {"status": "out_of_service", "reason": "صيانة"}, format="json")
    assert ok.status_code == 200, ok.json()
    assert (ok.json()["status"], ok.json()["status_reason"]) == ("out_of_service", "صيانة")

    _report(tech, world)
    blocked = tech.post(
        f"/api/v1/chairs/{world.chair_a.pk}/status/",
        {"status": "in_service", "reason": "تم"},
        format="json",
    )
    assert (blocked.status_code, blocked.json()["code"]) == (409, "chair_has_blocking_ticket")


def test_chair_history(world, api_as):
    tech = api_as(world.tech)
    _round(tech, world)
    _report(tech, world)

    body = tech.get(f"/api/v1/chairs/{world.chair_a.pk}/history/").json()

    assert body["status"] == "out_of_service"
    [round_] = body["rounds"]
    assert len(round_["checks"]) == 2
    assert [e["to_status"] for e in body["tickets"][0]["events"]] == ["open"]


@pytest.mark.parametrize(
    ("method", "path"),
    [
        ("post", "/api/v1/rounds/"),
        ("post", "/api/v1/tickets/1/start/"),
        ("post", "/api/v1/tickets/1/external/"),
        ("post", "/api/v1/tickets/1/resolve/"),
        ("post", "/api/v1/chairs/1/status/"),
        ("get", "/api/v1/chairs/1/history/"),
    ],
)
def test_technician_endpoints_refuse_supervisors(world, api_as, method, path):
    assert getattr(api_as(world.supervisor), method)(path, {}, format="json").status_code == 403


def test_students_are_forbidden(world, make_user, api_as):
    student = api_as(make_user("2021001", "student"))
    assert student.get("/api/v1/tickets/").status_code == 403
    assert _report(student, world).status_code == 403


def test_arabic_error_message(world, api_as):
    response = _report(api_as(world.tech, language="ar"), world, text="")
    assert response.json()["message"] != "Write what is wrong with the chair."


def test_mt03_a_late_round_is_marked_in_the_api(world, api_as):
    from apps.setup.models import SystemSetting

    tech = api_as(world.tech)
    SystemSetting.objects.update_or_create(key="round_afternoon_end", defaults={"value": "23:59"})
    SystemSetting.objects.update_or_create(key="round_morning_end", defaults={"value": "00:00"})

    late, on_time = _round(tech, world), _round(tech, world, kind="afternoon")

    assert (late.status_code, late.json()["late"]) == (201, True)
    assert (on_time.status_code, on_time.json()["late"]) == (201, False)
    history = tech.get(f"/api/v1/chairs/{world.chair_a.pk}/history/").json()
    assert {r["kind"]: r["late"] for r in history["rounds"]} == {
        "morning": True,
        "afternoon": False,
    }
