"""Work cards dashboard screens (P1.6)."""

import pytest
from django.urls import reverse

from apps.workcards.models import Case, StepRecord

pytestmark = pytest.mark.django_db


def _submitted(world):
    from django.utils import timezone

    step = StepRecord.objects.get(pk=world.steps[0].id)
    step.status = "submitted"
    step.student = world.student
    step.submitted_at = timezone.now()
    step.save()
    return step


@pytest.mark.parametrize("language", ["en", "ar"])
def test_screens_open(world, dashboard_as, language):
    _submitted(world)
    client = dashboard_as(world.supervisor, language)
    for name in (
        "admin:workcards_workcard_changelist",
        "admin:workcards_case_changelist",
        "admin:workcards_submittedstep_changelist",
        "admin:workcards_casetocomplete_changelist",
    ):
        assert client.get(reverse(name)).status_code == 200, name
    assert (
        client.get(reverse("admin:workcards_workcard_change", args=[world.card.id])).status_code
        == 200
    )
    assert (
        client.get(reverse("admin:workcards_case_change", args=[world.case.id])).status_code == 200
    )


def test_supervisor_approves_from_the_dashboard(world, dashboard_as):
    step = _submitted(world)
    client = dashboard_as(world.supervisor)
    url = reverse("admin:workcards_submittedstep_approve_action", args=[step.pk])
    refused = client.post(url, {"grade": "12"})
    assert refused.status_code == 200  # the form again, with the error
    assert client.post(url, {"grade": "7"}).status_code == 302
    step.refresh_from_db()
    assert (step.status, str(step.grade_value)) == ("approved", "7.00")


def test_other_clinic_supervisor_sees_nothing(world, dashboard_as):
    step = _submitted(world)
    client = dashboard_as(world.other_supervisor)
    page = client.get(reverse("admin:workcards_submittedstep_changelist"))
    assert step.name_ar not in page.content.decode()
    url = reverse("admin:workcards_submittedstep_approve_action", args=[step.pk])
    assert client.post(url, {"grade": "7"}).status_code == 404
    assert Case.objects.get(pk=world.case.id).status == "open"
