"""Reports dashboard pages (P1.11, DB-15, design section 11): the sidebar group Reports.

- Daily clinic report (F8): one clinic and day: each student, their session and chair, their
  attendance and the steps approved for them.
- Chair status report (F6/F18): one clinic and day: each chair, what the morning and
  afternoon rounds found, the faults reported, and its status now.
- Referral statistics: referrals received (by status) and sent per diagnosis and treatment
  clinic over a period, with the average days to accept.

Each page is an on-screen table with filters and an Excel export (``?export=xlsx``) built from
the same rows. PDF export is deferred (build-prompts section 1). The pages only read, through
reports' query services, which apply the actor's scope: a supervisor sees their own clinics,
the system administrator (super admin, dean) and management see every clinic. Reception has
no Reports group, so the pages answer 404 for it.

Reports has no models, so the pages are served under ``/dashboard/reports/`` by
``report_urls()`` (``config/urls.py``), behind the dashboard's login and gates.
"""

from collections.abc import Callable
from dataclasses import dataclass
from datetime import date

from django.contrib import admin
from django.core.exceptions import PermissionDenied
from django.http import Http404, HttpResponse
from django.template.response import TemplateResponse
from django.urls import path
from django.utils import timezone
from django.utils.formats import date_format
from django.utils.translation import get_language, gettext
from django.utils.translation import gettext_lazy as _

from apps.accounts.dashboard.navigation import Group, register_screen, screen_visible
from apps.core.domain.errors import DomainError, NotFoundError

from . import container
from .application.dtos import (
    ChairStatusReportDTO,
    CheckResult,
    ClinicRefDTO,
    DailyClinicReportDTO,
    ReferralStatsDTO,
)
from .domain import roles

DAILY_URL = "reports_daily_clinic"
CHAIRS_URL = "reports_chair_status"
REFERRALS_URL = "reports_referrals"
TEMPLATE = "reports/dashboard/report.html"
XLSX = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"

REFERRAL_STATUS_LABELS = {
    "sent": _("Waiting for acceptance"),
    "accepted": _("Accepted"),
    "assigned": _("Assigned"),
    "in_treatment": _("In treatment"),
    "completed": _("Completed"),
    "rejected": _("Rejected"),
}
TICKET_STATUS_LABELS = {
    "open": _("Open"),
    "in_progress": _("In progress"),
    "external": _("External repair"),
    "resolved": _("Resolved"),
}
CHECK_LABELS = {
    CheckResult.NOT_CHECKED: _("Not checked"),
    CheckResult.OK: _("OK"),
    CheckResult.FAULT: _("Fault"),
}
ROUND_LABELS = {"morning": _("Morning round"), "afternoon": _("Afternoon round")}


def _arabic() -> bool:
    return (get_language() or "ar").startswith("ar")


def _day(value, default: date) -> date:
    try:
        return date.fromisoformat(value) if value else default
    except ValueError:
        return default


def _int(value) -> int | None:
    try:
        return int(value)
    except (TypeError, ValueError):
        return None


def _clinic_label(clinic: ClinicRefDTO, arabic: bool) -> str:
    return f"{clinic.number} — {clinic.name.pick(arabic)}"


@dataclass(frozen=True)
class Table:
    """What a report page shows and exports: the same headers and rows for both."""

    title: str
    subtitle: str
    headers: list[str]
    rows: list[list]
    summary: list[tuple[str, object]]
    empty: str


# --- Turning a report into a table -------------------------------------------------------------


def daily_clinic_table(report: DailyClinicReportDTO, arabic: bool) -> Table:
    def attendance(present):
        if present is True:
            return gettext("Present")
        if present is False:
            return gettext("Absent")
        return gettext("Not marked")

    rows = [
        [
            row.session.pick(arabic) if row.session else "",
            row.chair,
            row.student.pick(arabic),
            row.university_id,
            row.course.pick(arabic),
            attendance(row.present) if row.session else "",
            row.steps_done,
        ]
        for row in report.rows
    ]
    return Table(
        title=gettext("Daily clinic report (F8)"),
        subtitle=f"{_clinic_label(report.clinic, arabic)} · {date_format(report.day)}",
        headers=[
            gettext("Session"),
            gettext("Chair"),
            gettext("Student"),
            gettext("University ID"),
            gettext("Course"),
            gettext("Attendance"),
            gettext("Steps done"),
        ],
        rows=rows,
        summary=[
            (gettext("Students"), report.students),
            (gettext("Chairs"), report.chairs),
            (gettext("Sessions"), report.sessions),
            (gettext("Present"), report.present),
            (gettext("Absent"), report.absent),
            (gettext("Steps done"), report.steps_done),
        ],
        empty=gettext("Nobody was planned or treated in this clinic on this day."),
    )


def chair_status_table(report: ChairStatusReportDTO, arabic: bool) -> Table:
    def faults(row):
        return "; ".join(
            f"#{f.ticket_id} {f.category.pick(arabic)} ({TICKET_STATUS_LABELS.get(f.status, '')})"
            for f in row.faults
        )

    def status(row):
        if row.in_service:
            return gettext("In service")
        word = gettext("Out of service")
        return f"{word}: {row.status_reason}" if row.status_reason else word

    summary: list[tuple[str, object]] = [
        (
            str(ROUND_LABELS.get(r.kind, r.kind)),
            (
                gettext("%(name)s at %(time)s (late), %(failed)d failed checks")
                if r.late
                else gettext("%(name)s at %(time)s, %(failed)d failed checks")
            )
            % {
                "name": r.technician.pick(arabic),
                "time": timezone.localtime(r.submitted_at).strftime("%H:%M"),
                "failed": r.failed_checks,
            },
        )
        for r in report.rounds
    ]
    summary += [
        (gettext("Faults reported"), report.faults_reported),
        (gettext("Chairs out of service"), report.out_of_service),
    ]
    return Table(
        title=gettext("Chair status report (F6/F18)"),
        subtitle=f"{_clinic_label(report.clinic, arabic)} · {date_format(report.day)}",
        headers=[
            gettext("Chair"),
            str(ROUND_LABELS["morning"]),
            str(ROUND_LABELS["afternoon"]),
            gettext("Notes"),
            gettext("Faults reported"),
            gettext("Status now"),
        ],
        rows=[
            [
                row.chair,
                str(CHECK_LABELS[row.morning]),
                str(CHECK_LABELS[row.afternoon]),
                row.notes,
                faults(row),
                status(row),
            ]
            for row in report.rows
        ],
        summary=summary,
        empty=gettext("The clinic has no chairs."),
    )


def referral_table(report: ReferralStatsDTO, arabic: bool) -> Table:
    rows = [
        [
            _clinic_label(row.clinic, arabic),
            row.received,
            *[count for _status, count in row.by_status],
            row.sent,
            "" if row.average_days_to_accept is None else row.average_days_to_accept,
        ]
        for row in report.rows
    ]
    return Table(
        title=gettext("Referral statistics"),
        subtitle=f"{date_format(report.from_day)} - {date_format(report.to_day)}",
        headers=[
            gettext("Clinic"),
            gettext("Received"),
            *[str(REFERRAL_STATUS_LABELS.get(s, s)) for s in report.statuses],
            gettext("Referred to other clinics"),
            gettext("Average days to accept"),
        ],
        rows=rows,
        summary=[
            (gettext("Received"), sum(r.received for r in report.rows)),
            (gettext("Referred to other clinics"), sum(r.sent for r in report.rows)),
        ],
        empty=gettext("No clinics to show."),
    )


# --- Pages ------------------------------------------------------------------------------------


def _actor(request, url_name: str):
    """The user acting on the page; 404 for a role whose sidebar has no such page."""
    actor = admin.site.actor(request)
    if not screen_visible(url_name, actor.role, actor.user_id):
        raise Http404
    return actor


def _respond(request, table: Table, filters: dict) -> HttpResponse:
    if request.GET.get("export") == "xlsx":
        content = container.excel().write(
            title=table.title,
            subtitle="  ·  ".join(
                [table.subtitle, *[f"{label}: {value}" for label, value in table.summary]]
            ),
            headers=table.headers,
            rows=table.rows,
            right_to_left=_arabic(),
        )
        response = HttpResponse(content, content_type=XLSX)
        name = request.resolver_match.url_name if request.resolver_match else "report"
        response["Content-Disposition"] = f'attachment; filename="{name}.xlsx"'
        return response
    query = request.GET.copy()
    query["export"] = "xlsx"
    context = {
        **admin.site.each_context(request),
        "title": table.title,
        "table": table,
        "export_url": f"?{query.urlencode()}",
        **filters,
    }
    request.current_app = admin.site.name
    return TemplateResponse(request, TEMPLATE, context)


def _clinic_choice(request, clinics: list[ClinicRefDTO]) -> ClinicRefDTO | None:
    wanted = _int(request.GET.get("clinic"))
    if wanted is None:
        return clinics[0] if clinics else None
    for clinic in clinics:
        if clinic.id == wanted:
            return clinic
    raise Http404  # a clinic outside the actor's scope is not found


def _clinic_day_page(
    request, url_name: str, build: Callable[[object, int, date], object], to_table
) -> HttpResponse:
    actor = _actor(request, url_name)
    scope = container.scope()
    try:
        clinics = scope.clinics(actor)
    except DomainError:
        raise PermissionDenied from None
    today = container.clock().today()
    day = _day(request.GET.get("date"), today)
    clinic = _clinic_choice(request, clinics)
    arabic = _arabic()
    filters = {
        "clinics": [(c.id, _clinic_label(c, arabic)) for c in clinics],
        "clinic_id": clinic.id if clinic else None,
        "day": day,
        "show_day": True,
    }
    if clinic is None:
        table = Table(
            title=str(SCREEN_TITLES[url_name]),
            subtitle="",
            headers=[],
            rows=[],
            summary=[],
            empty=gettext("No clinics to show."),
        )
        return _respond(request, table, filters)
    try:
        report = build(actor, clinic.id, day)
    except NotFoundError:
        raise Http404 from None
    return _respond(request, to_table(report, arabic), filters)


def daily_clinic_view(request):
    return _clinic_day_page(
        request,
        DAILY_URL,
        lambda actor, clinic_id, day: container.daily_clinic_report().report(actor, clinic_id, day),
        daily_clinic_table,
    )


def chair_status_view(request):
    return _clinic_day_page(
        request,
        CHAIRS_URL,
        lambda actor, clinic_id, day: container.chair_status_report().report(actor, clinic_id, day),
        chair_status_table,
    )


def referrals_view(request):
    actor = _actor(request, REFERRALS_URL)
    statistics = container.referral_statistics()
    default_from, default_to = statistics.default_period()
    from_day = _day(request.GET.get("from"), default_from)
    to_day = _day(request.GET.get("to"), default_to)
    if from_day > to_day:
        from_day, to_day = to_day, from_day
    arabic = _arabic()
    try:
        clinics = container.scope().clinics(actor, types=("diagnosis", "treatment"))
    except DomainError:
        raise PermissionDenied from None
    clinic_id = _int(request.GET.get("clinic"))
    if clinic_id is not None and clinic_id not in {c.id for c in clinics}:
        raise Http404
    report = statistics.statistics(actor, from_day, to_day, clinic_id=clinic_id)
    filters = {
        "clinics": [(c.id, _clinic_label(c, arabic)) for c in clinics],
        "clinic_id": clinic_id,
        "any_clinic": True,
        "from_day": from_day,
        "to_day": to_day,
        "show_period": True,
    }
    return _respond(request, referral_table(report, arabic), filters)


def report_urls():
    """The report pages' routes under ``/dashboard/reports/`` (``config/urls.py``)."""
    site = admin.site
    return [
        path("daily-clinic/", site.admin_view(daily_clinic_view), name=DAILY_URL),
        path("chair-status/", site.admin_view(chair_status_view), name=CHAIRS_URL),
        path("referrals/", site.admin_view(referrals_view), name=REFERRALS_URL),
    ]


SCREEN_TITLES = {
    DAILY_URL: _("Daily clinic report (F8)"),
    CHAIRS_URL: _("Chair status report (F6/F18)"),
    REFERRALS_URL: _("Referral statistics"),
}

register_screen(
    Group.REPORTS,
    url_name=DAILY_URL,
    title=SCREEN_TITLES[DAILY_URL],
    icon="summarize",
    roles=roles.REPORT_READERS,
)
register_screen(
    Group.REPORTS,
    url_name=CHAIRS_URL,
    title=SCREEN_TITLES[CHAIRS_URL],
    icon="event_seat",
    roles=roles.REPORT_READERS,
)
register_screen(
    Group.REPORTS,
    url_name=REFERRALS_URL,
    title=SCREEN_TITLES[REFERRALS_URL],
    icon="bar_chart",
    roles=roles.REPORT_READERS,
)
