"""The home page and the report pages on real rows (DB-15, DB-16, DB-21, US-22): figures and
rows per role and scope, the Excel export, and the refusals."""

from io import BytesIO

import pytest
from django.urls import reverse
from django.utils import timezone
from openpyxl import load_workbook

pytestmark = pytest.mark.django_db

HOME = reverse("admin:index")
DAILY = reverse("reports_daily_clinic")
CHAIRS = reverse("reports_chair_status")
REFERRALS = reverse("reports_referrals")
REPORTS = (DAILY, CHAIRS, REFERRALS)


def _cards(response) -> dict[str, int]:
    return {str(card.title): card.value for card in response.context["cards"]}


# --- Home (DB-16) ------------------------------------------------------------------------------


def test_reception_sees_only_patients_and_the_queue(dashboard_as, world):
    response = dashboard_as(world.reception).get(HOME, follow=True)

    # Reception has no Home group: it lands on its first screen, with no figures at all.
    assert response.status_code == 200
    assert "cards" not in response.context or not response.context["cards"]


def test_reception_figures_come_from_reports(world):
    from apps.core.application.dtos import Actor
    from apps.reports import container

    figures = container.facade().home_figures(Actor(world.reception.pk, "reception"))

    assert (figures.patients_today, figures.diagnosis_queue) == (2, 1)
    assert figures.open_referrals is None
    assert figures.approvals_waiting is None
    assert figures.chairs_out_of_service is None


@pytest.mark.parametrize("who", ["dean", "admin", "management"])
def test_the_administrator_and_management_see_every_figure(dashboard_as, world, who):
    response = dashboard_as(getattr(world, who)).get(HOME)

    assert response.status_code == 200
    assert _cards(response) == {
        "Patients registered today": 2,
        "Patients registered this term": 2,
        "Waiting in the diagnosis queue": 1,
        "Open referrals": 1,
        "Approvals waiting": 0,
        "Chairs out of service": 1,
    }


def test_a_supervisor_sees_the_figures_of_their_clinics(dashboard_as, world):
    response = dashboard_as(world.supervisor).get(HOME)

    assert _cards(response) == {
        "Waiting in the diagnosis queue": 0,
        "Open referrals": 1,
        "Approvals waiting": 0,
        "Chairs out of service": 1,
    }
    links = {str(c.title): c.link for c in response.context["cards"]}
    assert links["Open referrals"] == reverse("admin:referrals_referral_changelist")
    assert links["Chairs out of service"] == reverse("admin:maintenance_ticket_changelist")


def test_a_supervisor_of_another_clinic_sees_none_of_this_clinic(dashboard_as, world):
    response = dashboard_as(world.outside_supervisor).get(HOME)

    assert _cards(response)["Open referrals"] == 0
    assert _cards(response)["Chairs out of service"] == 0


def test_home_cards_link_only_to_screens_the_role_opens(dashboard_as, world):
    response = dashboard_as(world.management).get(HOME)

    links = {str(c.title): c.link for c in response.context["cards"]}
    assert links["Chairs out of service"] == reverse("admin:maintenance_board")
    for link in links.values():
        if link:
            assert dashboard_as(world.management).get(link).status_code == 200


def test_home_is_in_arabic_by_default(dashboard_as, world):
    page = dashboard_as(world.admin, language="ar").get(HOME).content.decode()

    assert "المرضى المسجلون اليوم" in page
    assert "الكراسي خارج الخدمة" in page


# --- Report pages ------------------------------------------------------------------------------


def test_f8_rows_for_the_seeded_day(dashboard_as, world):
    response = dashboard_as(world.supervisor).get(DAILY, {"clinic": world.clinic.pk})

    assert response.status_code == 200
    table = response.context["table"]
    assert table.headers[:3] == ["Session", "Chair", "Student"]
    assert table.rows == [
        ["Morning", "A1", "Samer", "2021001", "Endo 4", "Present", 1],
        ["Morning", "A1", "Rana", "2021002", "Endo 4", "Absent", 0],
    ]
    assert dict(table.summary) == {
        "Students": 2,
        "Chairs": 1,
        "Sessions": 1,
        "Present": 1,
        "Absent": 1,
        "Steps done": 1,
    }


def test_chair_status_rows_for_the_seeded_day(dashboard_as, world):
    response = dashboard_as(world.management).get(CHAIRS, {"clinic": world.clinic.pk})

    table = response.context["table"]
    assert table.rows == [
        ["A1", "OK", "Not checked", "", "", "In service"],
        [
            "2",
            "Fault",
            "Not checked",
            "متسخ",
            f"#{world.ticket.pk} Broken (Open)",
            "Out of service",
        ],
    ]
    summary = dict(table.summary)
    assert summary["Faults reported"] == 1
    assert summary["Chairs out of service"] == 1
    assert summary["Morning round"].startswith("Tech at ")
    assert "(late)" not in summary["Morning round"]


def test_the_chair_status_report_says_that_a_round_was_late(dashboard_as, world):
    from apps.maintenance.models import Round

    Round.objects.update(late=True)
    response = dashboard_as(world.admin).get(CHAIRS, {"clinic": world.clinic.pk})
    summary = dict(response.context["table"].summary)
    assert "(late)" in summary["Morning round"]


def test_referral_statistics_rows(dashboard_as, world):
    response = dashboard_as(world.admin).get(REFERRALS)

    rows = response.context["table"].rows
    assert [row[0] for row in rows] == ["1 — Diagnosis", "2 — Endo", "9 — Other"]
    endo = rows[1]
    assert endo[1] == 1  # received
    assert endo[2] == 1  # still sent
    diagnosis = rows[0]
    assert diagnosis[-2] == 1  # sent by the diagnosis clinic


@pytest.mark.parametrize("url", REPORTS)
def test_the_excel_export_has_the_same_rows_as_the_screen(dashboard_as, world, url):
    client = dashboard_as(world.admin)
    params = {} if url == REFERRALS else {"clinic": world.clinic.pk}
    table = client.get(url, params).context["table"]

    response = client.get(url, {**params, "export": "xlsx"})

    assert response.status_code == 200
    assert response["Content-Type"].startswith("application/vnd.openxmlformats")
    sheet = load_workbook(BytesIO(response.content)).active
    values = [list(row) for row in sheet.iter_rows(values_only=True)]
    assert values[3] == table.headers
    exported = [[cell if cell is not None else "" for cell in row] for row in values[4:]]
    assert exported == table.rows
    assert table.rows  # the seeded data gives rows on every report


def test_reports_in_arabic(dashboard_as, world):
    response = dashboard_as(world.admin, language="ar").get(DAILY, {"clinic": world.clinic.pk})

    page = response.content.decode()
    assert "التقرير اليومي للعيادة (F8)" in page
    assert response.context["table"].rows[0][:3] == ["صباحية", "A1", "مستخدم 2021001"]
    sheet = load_workbook(
        BytesIO(
            dashboard_as(world.admin, language="ar")
            .get(DAILY, {"clinic": world.clinic.pk, "export": "xlsx"})
            .content
        )
    ).active
    assert sheet.sheet_view.rightToLeft


def test_a_day_without_rows_says_so(dashboard_as, world):
    tomorrow = timezone.localdate() + timezone.timedelta(days=1)

    response = dashboard_as(world.admin).get(
        DAILY, {"clinic": world.clinic.pk, "date": tomorrow.isoformat()}
    )

    assert response.context["table"].rows == []
    assert "Nobody was planned or treated" in response.content.decode()


def test_a_supervisor_reads_only_their_clinics(dashboard_as, world):
    client = dashboard_as(world.supervisor)

    response = client.get(DAILY)
    assert [cid for cid, _label in response.context["clinics"]] == [world.clinic.pk]
    for url in (DAILY, CHAIRS, REFERRALS):
        assert client.get(url, {"clinic": world.other_clinic.pk}).status_code == 404


@pytest.mark.parametrize("url", REPORTS)
def test_reception_has_no_report_page(dashboard_as, world, url):
    response = dashboard_as(world.reception).get(url)

    assert response.status_code == 404
    assert dashboard_as(world.reception).get(url, {"export": "xlsx"}).status_code == 404


@pytest.mark.parametrize("url", REPORTS)
def test_a_technician_cannot_open_the_dashboard(dashboard_as, world, url):
    response = dashboard_as(world.tech).get(url)

    assert response.status_code == 302
    assert reverse("admin:login") in response["Location"]


@pytest.mark.parametrize("url", REPORTS)
@pytest.mark.parametrize("who", ["dean", "admin", "management", "supervisor"])
def test_every_report_reader_opens_every_report(dashboard_as, world, url, who):
    assert dashboard_as(getattr(world, who)).get(url).status_code == 200


def test_bad_filters_fall_back_to_defaults(dashboard_as, world):
    client = dashboard_as(world.admin)

    response = client.get(DAILY, {"clinic": "x", "date": "not-a-date"})
    assert response.status_code == 200
    assert response.context["day"] == timezone.localdate()

    swapped = client.get(REFERRALS, {"from": "2026-12-31", "to": "2026-01-01"})
    assert swapped.context["from_day"].isoformat() == "2026-01-01"


def test_reports_are_in_the_sidebar_of_their_readers(dashboard_as, world):
    from apps.accounts.dashboard.navigation import screens_for

    for role in ("dean", "super_admin", "management", "supervisor"):
        titles = [str(s.title) for g, items in screens_for(role) for s in items]
        assert "Daily clinic report (F8)" in titles
    assert not any(
        str(s.title) == "Daily clinic report (F8)"
        for _g, items in screens_for("reception")
        for s in items
    )
