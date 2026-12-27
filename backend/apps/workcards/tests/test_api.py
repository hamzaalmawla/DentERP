"""Work cards, cases, steps and approvals endpoints (P1.6)."""

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext
from django.utils import timezone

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


def _another_submitted_step(world, n):
    """Another case of the student's card, for a new patient, with its first step submitted."""
    from apps.academics import container as academics
    from apps.patients.models import Patient
    from apps.workcards.infrastructure.repositories import OrmCaseRepository, OrmStepRepository

    patient = Patient.objects.create(file_no=f"2026-00010{n}", full_name=f"مريض {n}", sex="female")
    case = OrmCaseRepository().create(
        {
            "work_card_id": world.card.id,
            "case_type_id": world.case_type.pk,
            "patient_id": patient.pk,
            "clinic_id": world.clinic.pk,
            "tooth": 20 + n,
            "exercise_no": 1 + n,
            "status": "open",
        }
    )
    templates = academics.facade().step_templates(world.course.pk, world.case_type.pk)
    first = OrmStepRepository().create_from(case.id, templates)[0]
    StepRecord.objects.filter(pk=first.id).update(status="submitted", submitted_at=timezone.now())


def test_p1_16_approval_items_carry_names_read_in_one_batch(world, api_as):
    supervisor = api_as(world.supervisor)
    assert _submit(api_as(world.student), world.steps[0].id, [world.photo().pk]).status_code == 200

    with CaptureQueriesContext(connection) as one:
        [item] = supervisor.get("/api/v1/approvals/").json()

    assert {
        key: item[key]
        for key in ("patient_id", "patient_name", "patient_file_no", "student_name_ar")
    } == {
        "patient_id": world.patient.pk,
        "patient_name": "مريض أول",
        "patient_file_no": "2026-000001",
        "student_name_ar": "مستخدم 2021001",
    }
    assert item["student_name_en"] == "First student"

    for n in (1, 2, 3):
        _another_submitted_step(world, n)
    with CaptureQueriesContext(connection) as four:
        queue = supervisor.get("/api/v1/approvals/").json()

    assert [i["patient_name"] for i in queue] == ["مريض أول", "مريض 1", "مريض 2", "مريض 3"]
    assert len(four.captured_queries) == len(one.captured_queries)
    assert api_as(world.other_supervisor).get("/api/v1/approvals/").json() == []


def test_st07_work_cards_name_their_course_and_term(world, api_as):
    client = api_as(world.student)

    [item] = client.get("/api/v1/workcards/").json()
    detail = client.get(f"/api/v1/workcards/{world.card.id}/").json()

    for card in (item["card"], detail["card"]):
        assert (card["course_name_ar"], card["course_name_en"], card["term_name"]) == (
            "لبية",
            "Endo",
            "2026-2027 Fall",
        )


def test_p1_14_the_names_are_read_once_for_all_the_cards(world, api_as, make_user):
    from apps.academics.models import Enrollment
    from apps.workcards import container

    queries = container.queries()
    cards = [world.card]
    for n in range(3):
        student = make_user(f"20220{n}", "student")
        enrollment = Enrollment.objects.create(
            student=student, course=world.course, term=world.term
        )
        cards.append(container.facade().create_work_card(enrollment.pk))

    with CaptureQueriesContext(connection) as one:
        queries.with_names(cards[:1])
    with CaptureQueriesContext(connection) as four:
        named = queries.with_names(cards)

    assert {c.course_name_en for c in named} == {"Endo"}
    assert len(four.captured_queries) == len(one.captured_queries)
    listed = api_as(world.supervisor).get("/api/v1/workcards/").json()
    assert {i["card"]["term_name"] for i in listed} == {"2026-2027 Fall"}


def _supervisor_names(step):
    return step["supervisor_name_ar"], step["supervisor_name_en"]


def test_us08_step_answers_name_the_supervisor(world, api_as):
    student, supervisor = api_as(world.student), api_as(world.supervisor)
    first, second = world.steps
    named, nobody = ("مستخدم dr.sami", "Dr Sami"), ("", "")

    def act(client, step, action, body):
        response = client.post(f"/api/v1/steps/{step.id}/{action}/", body, format="json")
        assert response.status_code == 200, response.json()
        return response.json()

    sent = act(student, first, "submit", {"media_ids": [world.photo().pk]})
    assert _supervisor_names(sent) == nobody
    assert _supervisor_names(act(supervisor, first, "approve", {"grade_value": "8"})) == named

    case = student.get(f"/api/v1/cases/{world.case.id}/").json()
    card = student.get(f"/api/v1/workcards/{world.card.id}/").json()
    for steps in (case["steps"], card["cases"][0]["steps"]):
        assert [_supervisor_names(s) for s in steps] == [named, nobody]

    act(student, second, "submit", {"media_ids": [world.photo("xray").pk]})
    assert _supervisor_names(act(supervisor, second, "return", {"comment": "أعد"})) == named
    act(student, second, "submit", {})
    act(supervisor, second, "approve", {"grade_value": "9"})
    done = supervisor.post(f"/api/v1/cases/{world.case.id}/complete/").json()
    assert [_supervisor_names(s) for s in done["steps"]] == [named, named]


def test_p1_18_the_names_take_one_query_however_many_supervisors(world, api_as):
    client = api_as(world.student)
    url = f"/api/v1/workcards/{world.card.id}/"
    first, second = world.steps
    StepRecord.objects.filter(pk=first.id).update(supervisor=world.supervisor)
    with CaptureQueriesContext(connection) as one:
        client.get(url)
    StepRecord.objects.filter(pk=second.id).update(supervisor=world.other_supervisor)
    with CaptureQueriesContext(connection) as two:
        [case] = client.get(url).json()["cases"]

    assert [s["supervisor_name_ar"] for s in case["steps"]] == [
        "مستخدم dr.sami",
        "مستخدم dr.rana",
    ]
    assert len(two.captured_queries) == len(one.captured_queries)


def test_sv16_a_supervisor_adds_an_x_ray_to_a_submitted_step(world, api_as):
    step = world.steps[0]
    xray = world.photo("xray", by=world.supervisor)
    url, body = f"/api/v1/steps/{step.id}/xrays/", {"media_ids": [xray.pk]}
    student, supervisor = api_as(world.student), api_as(world.supervisor)
    early = supervisor.post(url, body, format="json")
    assert (early.status_code, early.json()["code"]) == (409, "step_status")
    photo = world.photo()
    assert _submit(student, step.id, [photo.pk]).status_code == 200

    response = supervisor.post(url, body, format="json")

    assert response.status_code == 200, response.json()
    steps = supervisor.get(f"/api/v1/cases/{world.case.id}/").json()["steps"]
    assert sorted(steps[0]["media_ids"]) == sorted([photo.pk, xray.pk])
    assert api_as(world.other_supervisor).post(url, body, format="json").status_code == 404
    assert student.post(url, body, format="json").status_code == 403
