"""Referral board on the dashboard (P1.7, DB-13)."""

import pytest
from django.urls import reverse
from django.utils import timezone

from apps.core.application.dtos import Actor
from apps.referrals import container
from apps.referrals.application.services import CreateReferralCommand
from apps.referrals.models import Referral

pytestmark = pytest.mark.django_db


def _referral(world):
    return container.create_referral().execute(
        Actor(world.diag_supervisor.pk, "supervisor"),
        CreateReferralCommand(
            world.diagnosis.pk, (world.items[0].pk,), world.endo_clinic.pk, "لبية"
        ),
    )


@pytest.mark.parametrize("language", ["en", "ar"])
def test_board_opens_with_filters(world, dashboard_as, language):
    referral = _referral(world)
    Referral.objects.filter(pk=referral.id).update(
        sent_at=timezone.now() - timezone.timedelta(days=4)
    )
    changelist = reverse("admin:referrals_referral_changelist")
    for user in (world.endo_supervisor, world.management):
        client = dashboard_as(user, language)
        page = client.get(changelist)
        assert page.status_code == 200
        assert "2026-000001" in page.content.decode()
        detail = client.get(reverse("admin:referrals_referral_change", args=[referral.id]))
        assert detail.status_code == 200
    client = dashboard_as(world.management, language)
    for query in (
        f"?status=sent&clinic={world.endo_clinic.pk}",
        f"?department={world.endo_clinic.department_id}",
    ):
        assert "2026-000001" in client.get(changelist + query).content.decode()
    hidden = client.get(changelist + f"?department={world.perio_clinic.department_id}")
    assert "2026-000001" not in hidden.content.decode()


def test_other_clinic_supervisor_sees_nothing(world, dashboard_as):
    referral = _referral(world)
    client = dashboard_as(world.perio_supervisor)

    page = client.get(reverse("admin:referrals_referral_changelist"))

    assert "2026-000001" not in page.content.decode()
    url = reverse("admin:referrals_referral_accept_action", args=[referral.id])
    assert client.post(url, {}).status_code in (403, 404)
    assert Referral.objects.get(pk=referral.id).status == "sent"


def test_supervisor_accepts_rejects_and_assigns(world, dashboard_as):
    referral = _referral(world)
    client = dashboard_as(world.endo_supervisor)

    assign = reverse("admin:referrals_referral_assign_action", args=[referral.id])
    accept = reverse("admin:referrals_referral_accept_action", args=[referral.id])
    assert client.get(accept).status_code == 200
    assert client.post(accept, {}).status_code == 302
    assert client.get(assign).status_code == 200
    assert client.post(assign, {"student": world.student.pk}).status_code == 302
    row = Referral.objects.get(pk=referral.id)
    assert (row.status, row.assigned_student_id) == ("assigned", world.student.pk)

    second = container.create_referral().execute(
        Actor(world.diag_supervisor.pk, "supervisor"),
        CreateReferralCommand(world.diagnosis.pk, (world.items[1].pk,), world.endo_clinic.pk),
    )
    reject = reverse("admin:referrals_referral_reject_action", args=[second.id])
    assert client.post(reject, {"reason": ""}).status_code == 200  # the form, with the error
    assert client.post(reject, {"reason": "لا مكان"}).status_code == 302
    assert Referral.objects.get(pk=second.id).status == "rejected"


class TestCreate:
    """SV-05, US-14 and DB-21: "Refer to a clinic" on an approved diagnosis."""

    @staticmethod
    def _url(world) -> str:
        return reverse("admin:referrals_referral_create", args=[world.diagnosis.pk])

    @staticmethod
    def _diagnosis(world) -> str:
        return reverse("admin:diagnosis_diagnosis_change", args=[world.diagnosis.pk])

    def test_the_diagnosis_leads_to_the_page_which_creates(self, world, dashboard_as):
        client = dashboard_as(world.diag_supervisor)
        button = reverse("admin:diagnosis_diagnosis_refer_action", args=[world.diagnosis.pk])
        assert button in client.get(self._diagnosis(world)).content.decode()
        response = client.get(button)
        assert (response.status_code, response.url) == (302, self._url(world))
        page = client.get(self._url(world))
        assert "Root canal" in page.content.decode()
        first, second, third = world.items

        response = client.post(
            self._url(world),
            {
                "plan_item_ids": [first.pk, second.pk],
                "to_clinic_id": world.endo_clinic.pk,
                "procedure": "لبية",
                "note": "مستعجل",
            },
        )

        referral = Referral.objects.get()
        assert response.status_code == 302
        assert response.url == reverse("admin:referrals_referral_change", args=[referral.pk])
        assert (referral.to_clinic_id, referral.procedure, referral.note) == (
            world.endo_clinic.pk,
            "لبية",
            "مستعجل",
        )
        form = client.get(self._url(world)).context["form"]
        assert [pk for pk, _name in form.fields["plan_item_ids"].choices] == [third.pk]

    def test_the_services_refusal_shows_on_its_field(self, world, dashboard_as):
        response = dashboard_as(world.diag_supervisor).post(
            self._url(world),
            {"plan_item_ids": [world.items[0].pk], "to_clinic_id": world.perio_clinic.pk},
        )

        assert response.status_code == 200
        assert "to_clinic_id" in response.context["form"].errors
        assert not Referral.objects.exists()

    def test_no_item_chosen(self, world, dashboard_as):
        response = dashboard_as(world.diag_supervisor).post(
            self._url(world), {"to_clinic_id": world.endo_clinic.pk}
        )

        assert response.status_code == 200
        assert "plan_item_ids" in response.context["form"].errors

    def test_a_diagnosis_that_is_not_approved(self, world, dashboard_as):
        type(world.diagnosis).objects.update(status="submitted")
        client = dashboard_as(world.diag_supervisor)
        button = reverse("admin:diagnosis_diagnosis_refer_action", args=[world.diagnosis.pk])

        assert button not in client.get(self._diagnosis(world)).content.decode()
        response = client.get(self._url(world), follow=True)
        assert response.redirect_chain[-1][0] == self._diagnosis(world)
        assert "not approved" in response.content.decode()

    def test_only_supervisors_of_the_diagnosis_clinic(self, world, dashboard_as):
        assert dashboard_as(world.endo_supervisor).get(self._url(world)).status_code == 404
        client = dashboard_as(world.management)
        assert client.get(self._url(world)).status_code == 403
        button = reverse("admin:diagnosis_diagnosis_refer_action", args=[world.diagnosis.pk])
        assert button not in client.get(self._diagnosis(world)).content.decode()

    def test_in_arabic(self, world, dashboard_as):
        page = dashboard_as(world.diag_supervisor, "ar").get(self._url(world)).content.decode()

        assert "إحالة إلى عيادة" in page
        assert "معالجة لبية" in page
