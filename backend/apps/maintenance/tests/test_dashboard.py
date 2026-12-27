"""Maintenance dashboard screens (P1.9): the chair status board, tickets and rounds; who sees
which, and the actions."""

import pytest
from django.urls import reverse

from apps.maintenance.models import Round, Ticket
from apps.setup.models import Chair

pytestmark = pytest.mark.django_db

BOARD = "/dashboard/maintenance/ticket/board/"
TICKETS = "/dashboard/maintenance/ticket/"
ROUNDS = "/dashboard/maintenance/round/"


def _report(client, world, chair=None, category=None):
    return client.post(
        f"{TICKETS}add/",
        {
            "chair": (chair or world.chair_a).pk,
            "category": (category or world.broken).pk,
            "description": "المقعد لا يتحرك",
        },
    )


def test_supervisor_reports_a_fault(world, dashboard_as):
    client = dashboard_as(world.supervisor)

    assert client.get(f"{TICKETS}add/").status_code == 200
    response = _report(client, world)

    assert response.status_code == 302
    ticket = Ticket.objects.get()
    assert (ticket.opened_by_id, ticket.chair_id) == (world.supervisor.pk, world.chair_a.pk)
    assert Chair.objects.get(pk=world.chair_a.pk).status == "out_of_service"
    assert client.get(TICKETS).status_code == 200


def test_supervisor_cannot_report_outside_their_clinics(world, dashboard_as):
    response = _report(dashboard_as(world.supervisor), world, chair=world.other_chair)
    assert response.status_code == 200  # the chair is not a choice: the form shows an error
    assert not Ticket.objects.exists()


def test_supervisor_can_only_report(world, dashboard_as):
    client = dashboard_as(world.supervisor)
    _report(client, world)
    pk = Ticket.objects.get().pk

    assert client.get(BOARD).status_code == 404
    assert client.get(ROUNDS).status_code in (403, 404)
    assert client.get(f"{TICKETS}{pk}/start/").status_code in (403, 404)


def test_board_shows_clinics_chairs_and_open_tickets(world, dashboard_as):
    _report(dashboard_as(world.supervisor), world)

    for user in (world.admin, world.management):
        response = dashboard_as(user).get(BOARD)
        assert response.status_code == 200
        content = response.content.decode()
        for text in ("Endo", "Out of service", "Broken"):
            assert text in content


def test_the_board_shows_the_ticket_status_in_the_language_of_the_page(world, dashboard_as):
    _report(dashboard_as(world.supervisor), world)

    arabic = dashboard_as(world.admin, language="ar").get(BOARD).content.decode()
    assert "— مفتوح" in arabic
    assert "— open" not in arabic
    assert "— Open" in dashboard_as(world.admin).get(BOARD).content.decode()


def test_admin_works_a_ticket(world, dashboard_as):
    _report(dashboard_as(world.supervisor), world)
    pk = Ticket.objects.get().pk
    admin = dashboard_as(world.admin)

    assert admin.get(f"{TICKETS}{pk}/change/").status_code == 200
    assert admin.post(f"{TICKETS}{pk}/start/").status_code == 302
    refused = admin.post(f"{TICKETS}{pk}/resolve/", {"resolution": ""})
    assert refused.status_code == 200
    assert admin.post(f"{TICKETS}{pk}/resolve/", {"resolution": "تم"}).status_code == 302
    ticket = Ticket.objects.get(pk=pk)
    assert (ticket.status, ticket.resolved_by_id) == ("resolved", world.admin.pk)
    assert Chair.objects.get(pk=world.chair_a.pk).status == "in_service"


def test_management_reads_only(world, dashboard_as):
    _report(dashboard_as(world.supervisor), world)
    pk = Ticket.objects.get().pk
    client = dashboard_as(world.management)

    assert client.get(TICKETS).status_code == 200
    assert client.get(f"{TICKETS}{pk}/change/").status_code == 200
    assert client.get(f"{TICKETS}add/").status_code in (403, 404)
    assert client.post(f"{TICKETS}{pk}/start/").status_code in (403, 404)
    assert Ticket.objects.get(pk=pk).status == "open"


def test_rounds_list_and_super_admin_changes_a_check(world, api_as, dashboard_as):
    api_as(world.tech).post(
        "/api/v1/rounds/", {"clinic_id": world.clinic.pk, "kind": "morning"}, format="json"
    )
    from apps.maintenance.models import ChairCheck, Round

    round_ = Round.objects.get()
    check = ChairCheck.objects.filter(chair=world.chair_b).first()
    admin = dashboard_as(world.admin)

    assert admin.get(ROUNDS).status_code == 200
    assert admin.get(f"{ROUNDS}{round_.pk}/change/").status_code == 200
    response = admin.post(
        f"{ROUNDS}{round_.pk}/amend/",
        {"check": check.pk, "note": "مكسور", "category": world.broken.pk},
    )
    assert response.status_code == 302
    assert ChairCheck.objects.get(pk=check.pk).ok is False
    assert Ticket.objects.get().chair_check_id == check.pk
    assert dashboard_as(world.management).post(
        f"{ROUNDS}{round_.pk}/amend/", {"check": check.pk, "ok": "on"}
    ).status_code in (403, 404)


def test_sidebar_links(world, dashboard_as):
    assert reverse("admin:maintenance_board") == BOARD


def test_the_rounds_say_which_were_late(world, dashboard_as):
    from django.utils import timezone

    now = timezone.now()
    values = {"clinic": world.clinic, "day": now.date(), "by": world.tech, "submitted_at": now}
    late = Round.objects.create(kind="morning", late=True, **values)
    on_time = Round.objects.create(kind="afternoon", **values)
    client = dashboard_as(world.admin)

    assert "Late" in client.get(ROUNDS).content.decode()
    found = client.get(f"{ROUNDS}?late__exact=1").context["cl"].result_list
    assert [r.pk for r in found] == [late.pk]
    assert client.get(f"{ROUNDS}{on_time.pk}/change/").status_code == 200
