"""Referrals endpoints (P1.7): every endpoint with the allowed role and a forbidden one."""

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext

from apps.diagnosis.models import PlanItem
from apps.patients.models import PatientAssignment
from apps.referrals.models import Referral
from apps.workcards.models import Case

pytestmark = pytest.mark.django_db


def _refer(client, world, items=None, clinic=None):
    return client.post(
        "/api/v1/referrals/",
        {
            "diagnosis_id": world.diagnosis.pk,
            "plan_item_ids": [i.pk for i in (items or world.items[:1])],
            "to_clinic_id": (clinic or world.endo_clinic).pk,
            "procedure": "معالجة لبية",
        },
        format="json",
    )


def test_full_flow_refer_accept_assign_treat_complete(world, api_as):
    diag = api_as(world.diag_supervisor)
    endo = api_as(world.endo_supervisor)

    created = _refer(diag, world)
    assert created.status_code == 201, created.json()
    referral = created.json()
    assert (referral["status"], referral["age_days"]) == ("sent", 0)
    assert PlanItem.objects.get(pk=world.items[0].pk).status == "referred"

    inbox = endo.get("/api/v1/referrals/?direction=in").json()
    assert [r["id"] for r in inbox] == [referral["id"]]
    assert endo.get("/api/v1/referrals/?direction=out").json() == []
    assert [r["id"] for r in diag.get("/api/v1/referrals/?direction=out&status=sent").json()] == [
        referral["id"]
    ]

    pk = referral["id"]
    assert endo.post(f"/api/v1/referrals/{pk}/accept/").json()["status"] == "accepted"
    offered = endo.get(f"/api/v1/referrals/{pk}/eligible-students/").json()
    assert {s["student_id"] for s in offered} == {world.student.pk, world.other_student.pk}
    assert offered[0]["required_count"] == 3

    refused = endo.post(
        f"/api/v1/referrals/{pk}/assign/", {"student_id": world.outsider.pk}, format="json"
    )
    assert (refused.status_code, refused.json()["code"]) == (400, "student_not_eligible")
    assigned = endo.post(
        f"/api/v1/referrals/{pk}/assign/", {"student_id": world.student.pk}, format="json"
    )
    assert assigned.status_code == 200, assigned.json()
    case = Case.objects.get(pk=assigned.json()["case_id"])
    assert (case.patient_id, case.tooth, case.case_type_id, case.work_card.student_id) == (
        world.patient.pk,
        11,
        world.case_type.pk,
        world.student.pk,
    )
    assert PatientAssignment.objects.filter(
        patient=world.patient, student=world.student, purpose="treatment", active=True
    ).exists()

    student = api_as(world.student)
    steps = student.get(f"/api/v1/cases/{case.pk}/").json()["steps"]
    for step in steps:
        response = student.post(f"/api/v1/steps/{step['id']}/submit/", {}, format="json")
        assert response.status_code == 200, response.json()
        if step["order"] == 1:
            assert Referral.objects.get(pk=pk).status == "in_treatment"
        approved = endo.post(
            f"/api/v1/steps/{step['id']}/approve/", {"grade_value": "9"}, format="json"
        )
        assert approved.status_code == 200, approved.json()
    done = endo.post(f"/api/v1/cases/{case.pk}/complete/")
    assert done.status_code == 200, done.json()

    assert Referral.objects.get(pk=pk).status == "completed"
    assert PlanItem.objects.get(pk=world.items[0].pk).status == "done"


def test_refused_referrals(world, api_as):
    diag = api_as(world.diag_supervisor)
    wrong = _refer(diag, world, clinic=world.perio_clinic)
    assert (wrong.status_code, wrong.json()["code"]) == (400, "clinic_department_mismatch")
    assert _refer(diag, world).status_code == 201
    again = _refer(diag, world)
    assert (again.status_code, again.json()["code"]) == (409, "plan_item_in_open_referral")
    world.diagnosis.status = "submitted"
    world.diagnosis.save()
    draft = _refer(diag, world, items=world.items[1:2])
    assert draft.json()["code"] == "diagnosis_not_approved"
    assert _refer(api_as(world.endo_supervisor), world).status_code == 404


def test_reject_needs_a_reason_and_frees_the_items(world, api_as):
    pk = _refer(api_as(world.diag_supervisor), world).json()["id"]
    endo = api_as(world.endo_supervisor)

    refused = endo.post(f"/api/v1/referrals/{pk}/reject/", {"reason": " "}, format="json")
    assert (refused.status_code, refused.json()["code"]) == (400, "reason_required")
    ok = endo.post(f"/api/v1/referrals/{pk}/reject/", {"reason": "لا مكان"}, format="json")
    assert ok.json()["status"] == "rejected"
    assert PlanItem.objects.get(pk=world.items[0].pk).status == "planned"


@pytest.mark.parametrize(
    ("method", "suffix", "body"),
    [
        ("post", "accept/", None),
        ("post", "reject/", {"reason": "لا"}),
        ("post", "assign/", {"student_id": 1}),
        ("get", "eligible-students/", None),
    ],
)
def test_supervisor_of_another_clinic_gets_404(world, api_as, method, suffix, body):
    pk = _refer(api_as(world.diag_supervisor), world).json()["id"]
    client = api_as(world.perio_supervisor)

    response = getattr(client, method)(f"/api/v1/referrals/{pk}/{suffix}", body, format="json")

    assert response.status_code == 404
    assert Referral.objects.get(pk=pk).status == "sent"


def test_students_are_forbidden(world, api_as):
    pk = _refer(api_as(world.diag_supervisor), world).json()["id"]
    student = api_as(world.student)

    assert student.get("/api/v1/referrals/").status_code == 403
    assert student.post(f"/api/v1/referrals/{pk}/accept/").status_code == 403
    assert student.get(f"/api/v1/referrals/{pk}/eligible-students/").status_code == 403


def test_arabic_error_message(world, api_as):
    pk = _refer(api_as(world.diag_supervisor), world).json()["id"]
    endo = api_as(world.endo_supervisor, language="ar")

    response = endo.post(f"/api/v1/referrals/{pk}/reject/", {"reason": ""}, format="json")

    assert response.json()["message"] != "Write why the referral is rejected."


def test_p1_17_referrals_carry_the_patient_name_read_in_one_batch(world, api_as):
    diag = api_as(world.diag_supervisor)
    endo = api_as(world.endo_supervisor)
    created = _refer(diag, world).json()
    assert (created["patient_name"], created["patient_file_no"]) == ("مريض أول", "2026-000001")

    with CaptureQueriesContext(connection) as one:
        [item] = endo.get("/api/v1/referrals/?direction=in").json()

    assert (item["patient_id"], item["patient_name"], item["patient_file_no"]) == (
        world.patient.pk,
        "مريض أول",
        "2026-000001",
    )

    assert _refer(diag, world, items=world.items[1:2]).status_code == 201
    with CaptureQueriesContext(connection) as two:
        inbox = endo.get("/api/v1/referrals/?direction=in").json()

    assert [r["patient_name"] for r in inbox] == ["مريض أول", "مريض أول"]
    assert len(two.captured_queries) == len(one.captured_queries)

    accepted = endo.post(f"/api/v1/referrals/{item['id']}/accept/")
    assert accepted.status_code == 200
    assert accepted.json()["patient_name"] == "مريض أول"
    assert api_as(world.perio_supervisor).get("/api/v1/referrals/").json() == []
