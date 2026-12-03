"""Work cards, cases, steps and approvals endpoints (P1.6)."""

import pytest

from apps.media.models import MediaFile
from apps.workcards.models import Case, StepRecord

pytestmark = pytest.mark.django_db


def _submit(client, step_id, media_ids, note="تم"):
    return client.post(
        f"/api/v1/steps/{step_id}/submit/", {"note": note, "media_ids": media_ids}, format="json"
    )


def test_student_reads_own_cards_and_case(world, api_as):
    client = api_as(world.student)
    response = client.get("/api/v1/workcards/")
    assert response.status_code == 200
    [item] = response.json()
    assert item["card"]["card_no"] == "1"
    assert item["progress"]["required"] == 3
    detail = client.get(f"/api/v1/workcards/{world.card.id}/").json()
    assert [s["order"] for s in detail["cases"][0]["steps"]] == [1, 2]
    case = client.get(f"/api/v1/cases/{world.case.id}/").json()
    assert case["case"]["tooth"] == 11
    assert case["ready_to_complete"] is False
    assert api_as(world.other_student).get(f"/api/v1/cases/{world.case.id}/").status_code == 404


def test_full_flow_submit_approve_complete(world, api_as):
    student = api_as(world.student)
    supervisor = api_as(world.supervisor)
    first, second = world.steps
    photo, xray = world.photo(), world.photo("xray")

    refused = _submit(student, second.id, [xray.pk])
    assert (refused.status_code, refused.json()["code"]) == (400, "step_out_of_order")
    refused = _submit(student, first.id, [])
    assert refused.json()["code"] == "step_media_required"

    response = _submit(student, first.id, [photo.pk])
    assert response.status_code == 200, response.json()
    assert response.json()["status"] == "submitted"
    assert MediaFile.objects.get(pk=photo.pk).owner_kind == "step"

    queue = supervisor.get("/api/v1/approvals/").json()
    assert [(i["type"], i["id"]) for i in queue] == [("step", first.id)]
    assert api_as(world.other_supervisor).get("/api/v1/approvals/").json() == []

    bad = supervisor.post(
        f"/api/v1/steps/{first.id}/approve/", {"grade_value": "11"}, format="json"
    )
    assert bad.json()["code"] == "invalid_grade"
    ok = supervisor.post(
        f"/api/v1/steps/{first.id}/approve/", {"grade_value": "8.5"}, format="json"
    )
    assert ok.status_code == 200, ok.json()
    assert ok.json()["grade_value"] == "8.50"

    assert _submit(student, second.id, [xray.pk]).status_code == 200
    returned = supervisor.post(f"/api/v1/steps/{second.id}/return/", {"comment": ""}, format="json")
    assert returned.json()["code"] == "comment_required"
    supervisor.post(f"/api/v1/steps/{second.id}/return/", {"comment": "أعد"}, format="json")
    assert _submit(student, second.id, []).status_code == 200
    supervisor.post(f"/api/v1/steps/{second.id}/approve/", {"grade_value": "9"}, format="json")

    assert (
        api_as(world.other_supervisor).post(f"/api/v1/cases/{world.case.id}/complete/").status_code
        == 404
    )
    done = supervisor.post(f"/api/v1/cases/{world.case.id}/complete/")
    assert done.status_code == 200, done.json()
    assert done.json()["case"]["status"] == "completed"
    assert Case.objects.get(pk=world.case.id).completed_by_id == world.supervisor.pk
    progress = student.get("/api/v1/workcards/").json()[0]["progress"]
    assert progress["completed"] == 1


def test_roles_are_checked(world, api_as):
    first = world.steps[0]
    assert (
        api_as(world.supervisor)
        .post(f"/api/v1/steps/{first.id}/submit/", {}, format="json")
        .status_code
        == 403
    )
    assert (
        api_as(world.student)
        .post(f"/api/v1/steps/{first.id}/approve/", {}, format="json")
        .status_code
        == 403
    )
    assert api_as(world.student).get("/api/v1/approvals/").status_code == 403
    assert StepRecord.objects.get(pk=first.id).status == "pending"
