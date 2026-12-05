"""The diagnosis dashboard screens (DB-21): read-only diagnoses under Clinical, approve and
return for supervisors under Approvals, through the same services as the app."""

import pytest
from django.urls import reverse

from apps.diagnosis.models import Diagnosis

pytestmark = pytest.mark.django_db

LIST = reverse("admin:diagnosis_diagnosis_changelist")
APPROVALS = reverse("admin:diagnosis_submitteddiagnosis_changelist")


@pytest.fixture
def submitted(api_as, world):
    student = api_as(world.student)
    diagnosis = student.post("/api/v1/diagnoses/", {"patient_id": world.patient.pk}, format="json")
    pk = diagnosis.json()["id"]
    assert (
        student.patch(f"/api/v1/diagnoses/{pk}/", world.complete_body(), format="json").status_code
        == 200
    )
    response = student.post(
        f"/api/v1/diagnoses/{pk}/submit/", {"supervisor_id": world.supervisor.pk}, format="json"
    )
    assert response.status_code == 200, response.json()
    return Diagnosis.objects.get(pk=pk)


def test_supervisors_and_management_read_diagnoses(dashboard_as, world, submitted):
    for user in (world.supervisor, world.management):
        response = dashboard_as(user).get(LIST)
        assert response.status_code == 200
        assert "2026-000001" in response.content.decode()

    detail = dashboard_as(world.supervisor).get(
        reverse("admin:diagnosis_diagnosis_change", args=[submitted.pk])
    )
    page = detail.content.decode()
    assert detail.status_code == 200
    assert "Anticoagulants" in page
    assert "Warfarin" in page
    assert "Root canal" in page


def test_a_supervisor_sees_only_their_clinics(dashboard_as, world, submitted):
    response = dashboard_as(world.other_supervisor).get(LIST)

    assert "2026-000001" not in response.content.decode()
    detail = dashboard_as(world.other_supervisor).get(
        reverse("admin:diagnosis_diagnosis_change", args=[submitted.pk])
    )
    assert detail.status_code in (302, 404)


def test_reception_has_no_diagnosis_screen(dashboard_as, world, submitted):
    assert dashboard_as(world.reception).get(LIST).status_code == 403


def test_nobody_edits_a_diagnosis_on_the_dashboard(dashboard_as, world, submitted):
    url = reverse("admin:diagnosis_diagnosis_change", args=[submitted.pk])

    response = dashboard_as(world.management).post(url, {"diagnosis_text": "x"})

    assert response.status_code == 403
    submitted.refresh_from_db()
    assert submitted.diagnosis_text == "نخر عميق"


def test_db21_a_supervisor_approves_from_the_approvals_screen(dashboard_as, world, submitted):
    client = dashboard_as(world.supervisor)
    assert "2026-000001" in client.get(APPROVALS).content.decode()
    url = reverse("admin:diagnosis_submitteddiagnosis_approve_action", args=[submitted.pk])

    assert client.get(url).status_code == 200
    response = client.post(url)

    assert response.status_code == 302
    submitted.refresh_from_db()
    assert submitted.status == "approved"
    assert submitted.supervisor_id == world.supervisor.pk
    assert "2026-000001" not in client.get(APPROVALS).content.decode()


def test_db21_return_needs_a_comment(dashboard_as, world, submitted):
    client = dashboard_as(world.supervisor)
    url = reverse("admin:diagnosis_submitteddiagnosis_return_action", args=[submitted.pk])

    refused = client.post(url, {"comment": ""})
    assert refused.status_code == 200
    assert "Write what the student should fix." in refused.content.decode()

    returned = client.post(url, {"comment": "أكمل الفحص"})
    assert returned.status_code == 302
    submitted.refresh_from_db()
    assert (submitted.status, submitted.return_comment) == ("returned", "أكمل الفحص")


def test_db21_the_dashboard_approves_through_the_same_service_as_the_api(
    api_as, dashboard_as, world, submitted, monkeypatch
):
    """P1.11: the approvals screen and ``POST /diagnoses/{id}/approve/`` build the same use
    case, so its guards hold on both: a supervisor of another clinic is refused by both."""
    from apps.diagnosis import container

    built = []
    real = container.approve_diagnosis

    def spy():
        service = real()
        built.append(type(service))
        return service

    monkeypatch.setattr(container, "approve_diagnosis", spy)
    url = reverse("admin:diagnosis_submitteddiagnosis_approve_action", args=[submitted.pk])
    api_url = f"/api/v1/diagnoses/{submitted.pk}/approve/"

    assert api_as(world.other_supervisor).post(api_url).status_code == 404
    assert dashboard_as(world.other_supervisor).post(url).status_code in (302, 404)
    submitted.refresh_from_db()
    assert submitted.status == "submitted"

    assert dashboard_as(world.supervisor).post(url).status_code == 302
    submitted.refresh_from_db()
    assert submitted.status == "approved"
    assert len(set(built)) == 1
    assert len(built) >= 2  # the API call and the dashboard's approval


def test_management_cannot_approve(dashboard_as, world, submitted):
    url = reverse("admin:diagnosis_submitteddiagnosis_approve_action", args=[submitted.pk])

    response = dashboard_as(world.management).post(url)

    assert response.status_code in (302, 403, 404)
    submitted.refresh_from_db()
    assert submitted.status == "submitted"


def test_screens_are_in_arabic(dashboard_as, world, submitted):
    response = dashboard_as(world.supervisor, language="ar").get(APPROVALS)

    assert response.status_code == 200
    assert "التشخيصات" in response.content.decode()
