"""Scheduling dashboard screens (design section 11).

P1.5b: the sidebar group Live chairs with two screens:

- Live chair board: a custom page at ``/dashboard/live-chairs/``, refreshed every 10 seconds
  from ``/dashboard/live-chairs/data/`` (JSON, session login, ETag / 304; the routes are in
  ``config/urls.py``, ``live_chair_urls``). Shown to the dean and to users the dean
  granted; everyone else gets 404 on the page and its data.
- Board access (dean only): the active grants, "Grant access" and "Remove".

P1.8: the sidebar group Scheduling with two custom pages, the super admin and the dean for
every clinic, supervisors for their own clinics, management read-only:

- Chair distribution (``/dashboard/scheduling/chairassignment/planner/``): the
  chair-by-session grid of a clinic and a course over a date range, "Auto-suggest"
  (``SuggestDistribution``, shown, not saved), change by selecting students, "Save"
  (``SaveDistribution`` per date and session). The grid is drawn by
  ``static/scheduling/distribution.js`` from the page's JSON; no build step, no CDN.
- Attendance (``/dashboard/scheduling/chairassignment/attendance/``): a clinic's day, each
  planned student present or absent (``MarkAttendance``).

T-055M8HKZ06P6E: Chairs now (``/dashboard/scheduling/chairassignment/now/``), for supervisors: the
chairs of one of their clinics, "Seat students" on a chair that can be given and "Free the chair" on
one where students sit (DB-21, SV-15), calling the services the app calls.
"""

import json
from datetime import date, timedelta

from django import forms
from django.contrib import admin, messages
from django.core.exceptions import PermissionDenied
from django.http import (
    Http404,
    HttpResponseNotAllowed,
    HttpResponseNotModified,
    HttpResponseRedirect,
    JsonResponse,
)
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils.translation import gettext_lazy as _
from unfold.widgets import UnfoldAdminSelectWidget

from apps.accounts.dashboard.navigation import Group, register_screen, screen_visible
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin
from apps.core.domain.errors import DomainError, NotFoundError
from apps.core.names import in_language

from . import container
from .api.serializers import ClinicNowSerializer
from .application.dtos import AttendanceMark, ChairState, DistributionEntry
from .application.services import (
    SaveDistributionCommand,
    SeatStudentCommand,
    SuggestDistributionCommand,
)
from .domain import roles
from .models import ChairAssignment, ChairBoardAccess

BOARD_URL = "scheduling_live_board"
PLANNER_URL = "admin:scheduling_distribution"
ATTENDANCE_URL = "admin:scheduling_attendance"
CHAIRS_NOW_URL = "admin:scheduling_chairs_now"
PLANNER_DAYS = 5  # the range the planner opens with: today and the four days after it


def _can_view_board(user_id: int) -> bool:
    return container.facade().can_view_board(user_id)


class GrantAccessForm(forms.Form):
    user = forms.TypedChoiceField(label=_("User"), coerce=int, widget=UnfoldAdminSelectWidget)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        users = {
            user.id: f"{in_language(user.full_name_ar, user.full_name_en)} ({user.username})"
            for user in container.grantable_users()
        }
        self.fields["user"].choices = [("", "—"), *sorted(users.items(), key=lambda i: i[1])]


@admin.register(ChairBoardAccess)
class ChairBoardAccessAdmin(DashboardModelAdmin):
    """Board access (DB-24): the dean grants and removes access to the live chair board."""

    list_display = ("user", "granted_by", "granted_at")
    list_select_related = ("user", "granted_by")
    actions = ["remove_selected"]

    def get_queryset(self, request):
        return ChairBoardAccess.objects.all()

    def has_change_permission(self, request, obj=None):
        return False

    # The live chair board and its data ------------------------------------------------

    def get_urls(self):
        return [
            path(
                "grant/",
                self.admin_site.admin_view(self.grant_view),
                name="scheduling_chairboardaccess_grant",
            ),
            *super().get_urls(),
        ]

    def _board_actor(self, request):
        actor = self.actor(request)
        if not screen_visible(BOARD_URL, actor.role, actor.user_id):
            raise Http404
        return actor

    def board_view(self, request):
        self._board_actor(request)
        context = {
            **self.admin_site.each_context(request),
            "title": _("Live chair board"),
            # Not "opts": the page would be named after Board access, whose admin serves it.
            "content_title": _("Live chair board"),
            "data_url": reverse("scheduling_live_board_data"),
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, "scheduling/dashboard/live_board.html", context)

    def board_data_view(self, request):
        """The board as JSON. With ``If-None-Match`` equal to the board's ETag: 304."""
        actor = self._board_actor(request)
        query = container.chair_board_query()
        try:
            etag = f'"{query.etag(actor)}"'
            if request.headers.get("If-None-Match") == etag:
                response = HttpResponseNotModified()
            else:
                board = query.board(actor)
                response = JsonResponse(
                    {
                        "generated_at": board.generated_at.isoformat(),
                        "clinics": ClinicNowSerializer(board.clinics, many=True).data,
                    }
                )
        except DomainError:
            raise Http404 from None
        response["ETag"] = etag
        response["Cache-Control"] = "private, no-cache"
        return response

    # Grant and remove ------------------------------------------------------------------

    def add_view(self, request, form_url="", extra_context=None):
        return HttpResponseRedirect(reverse("admin:scheduling_chairboardaccess_grant"))

    def grant_view(self, request):
        if not self.has_add_permission(request):
            raise PermissionDenied
        form = GrantAccessForm(request.POST or None)
        if request.method == "POST" and form.is_valid():
            try:
                container.grant_board_access().execute(
                    self.actor(request), form.cleaned_data["user"]
                )
            except DomainError as error:
                form.add_error("user", localized_message(error))
            else:
                messages.success(request, _("Access to the live chair board was given."))
                return HttpResponseRedirect(reverse("admin:scheduling_chairboardaccess_changelist"))
        context = {
            **self.admin_site.each_context(request),
            "title": _("Grant access to the live chair board"),
            "opts": self.opts,
            "form": form,
            "submit_label": _("Grant access"),
            "cancel_url": reverse("admin:scheduling_chairboardaccess_changelist"),
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, "scheduling/dashboard/form_page.html", context)

    @admin.action(description=_("Remove access"))
    def remove_selected(self, request, queryset):
        actor = self.actor(request)
        removed = 0
        for user_id in queryset.values_list("user_id", flat=True):
            try:
                container.revoke_board_access().execute(actor, user_id)
                removed += 1
            except DomainError as error:
                self.message_user(request, localized_message(error), messages.ERROR)
        self.message_user(
            request, _("Access removed: %(count)d.") % {"count": removed}, messages.SUCCESS
        )


def live_chair_urls():
    """The live chair board's routes under ``/dashboard/live-chairs/`` (``config/urls.py``),
    behind the dashboard's login and gates like every admin page."""
    site = admin.site
    screen = site._registry[ChairBoardAccess]
    return [
        path("", site.admin_view(screen.board_view), name="scheduling_live_board"),
        path(
            "data/",
            site.admin_view(screen.board_data_view, cacheable=True),
            name="scheduling_live_board_data",
        ),
    ]


# --- Distribution planner and attendance (P1.8) ---------------------------------------------


def _int(value) -> int | None:
    try:
        return int(value)
    except (TypeError, ValueError):
        return None


def _day(value, default: date) -> date:
    try:
        return date.fromisoformat(value) if value else default
    except ValueError:
        return default


def _entries(raw: str) -> tuple[DistributionEntry, ...]:
    """The planner's JSON list of {day, session_id, chair_id, student_id}."""
    try:
        return tuple(
            DistributionEntry(
                date.fromisoformat(item["day"]),
                int(item["session_id"]),
                int(item["chair_id"]),
                int(item["student_id"]),
            )
            for item in json.loads(raw or "[]")
        )
    except (ValueError, TypeError, KeyError):
        raise DomainError(
            "invalid_distribution", _("The distribution could not be read.")
        ) from None


def _slots(raw: str) -> tuple[tuple[date, int], ...]:
    try:
        return tuple(
            (date.fromisoformat(item["day"]), int(item["session_id"]))
            for item in json.loads(raw or "[]")
        )
    except (ValueError, TypeError, KeyError):
        raise DomainError(
            "invalid_distribution", _("The distribution could not be read.")
        ) from None


def _plan_json(plan, entries) -> dict:
    """What distribution.js draws."""
    return {
        "days": [d.isoformat() for d in plan.days],
        "sessions": [
            {
                "id": s.id,
                "name_ar": s.name_ar,
                "name_en": s.name_en,
                "start": s.start_time.strftime("%H:%M"),
                "end": s.end_time.strftime("%H:%M"),
            }
            for s in plan.sessions
        ],
        "chairs": [
            {"id": c.id, "number": c.number, "name": c.display_name, "in_service": c.in_service}
            for c in plan.chairs
        ],
        "courses": {
            str(c.id): {"code": c.code, "name_ar": c.name_ar, "name_en": c.name_en}
            for c in plan.courses
        },
        "students": [
            {
                "id": s.id,
                "name_ar": s.name_ar,
                "name_en": s.name_en,
                "university_id": s.university_id,
            }
            for s in plan.students
        ],
        "students_per_chair": plan.course.students_per_chair if plan.course else 1,
        "entries": [
            {
                "day": e.day.isoformat(),
                "session_id": e.session_id,
                "chair_id": e.chair_id,
                "student_id": e.student_id,
            }
            for e in entries
        ],
        "taken": [
            {"day": d.isoformat(), "session_id": s, "chair_id": c, "course_id": k}
            for d, s, c, k in plan.taken
        ],
        "busy": [{"day": d.isoformat(), "session_id": s, "student_id": k} for d, s, k in plan.busy],
        "can_change": plan.can_change and plan.course is not None,
    }


def _affected_rows(plan) -> list[dict]:
    """Assignments on out-of-service chairs from today on, with names (BR-12)."""
    chairs = {c.id: c.display_name for c in plan.chairs}
    sessions = {s.id: s for s in plan.sessions}
    students = {s.id: s for s in plan.affected_students}
    courses = {c.id: c.code for c in plan.courses}
    return [
        {
            "day": a.day,
            "session": sessions.get(a.session_id),
            "chair": chairs.get(a.chair_id, a.chair_id),
            "course": courses.get(a.course_id, ""),
            "student": students.get(a.student_id),
        }
        for a in plan.affected
    ]


@admin.register(ChairAssignment)
class ChairAssignmentAdmin(DashboardModelAdmin):
    """The Scheduling group's pages hang on this screen. It has no list of its own: the
    model is on no sidebar screen, so its changelist opens for nobody."""

    def get_urls(self):
        return [
            path(
                "planner/",
                self.admin_site.admin_view(self.planner_view),
                name="scheduling_distribution",
            ),
            path(
                "attendance/",
                self.admin_site.admin_view(self.attendance_view),
                name="scheduling_attendance",
            ),
            path(
                "now/",
                self.admin_site.admin_view(self.chairs_now_view),
                name="scheduling_chairs_now",
            ),
            path(
                "now/<int:chair_id>/seat/",
                self.admin_site.admin_view(self.seat_view),
                name="scheduling_seat",
            ),
            path(
                "now/<int:chair_id>/free/",
                self.admin_site.admin_view(self.free_view),
                name="scheduling_free",
            ),
            *super().get_urls(),
        ]

    def _page_actor(self, request, url_name: str):
        actor = self.actor(request)
        if not screen_visible(url_name, actor.role, actor.user_id):
            raise Http404
        return actor

    def _pick(self, request, actor, query):
        """The clinic of the page (``?clinic=``, else the first one the user may open)."""
        clinics = query.clinics(actor)
        if not clinics:
            raise Http404
        wanted = _int(request.GET.get("clinic"))
        clinic = next((c for c in clinics if c.id == wanted), clinics[0])
        return clinics, clinic

    def _render(self, request, template: str, title, context: dict):
        # No ``opts``: Unfold would then show the model's name in the header; with
        # ``content_title`` it shows the page's own name.
        context = {
            **self.admin_site.each_context(request),
            "title": title,
            "content_title": title,
            **context,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, template, context)

    # The distribution planner ----------------------------------------------------------

    def planner_view(self, request):
        actor = self._page_actor(request, PLANNER_URL)
        query = container.distribution_query()
        clinics, clinic = self._pick(request, actor, query)
        today = query.today()
        start = _day(request.GET.get("start"), today)
        end = _day(request.GET.get("end"), start + timedelta(days=PLANNER_DAYS - 1))
        courses = query.courses(actor, clinic.id)
        wanted = _int(request.GET.get("course"))
        course = next((c for c in courses if c.id == wanted), courses[0] if courses else None)
        course_id = course.id if course else None
        error = notice = None
        entries = None
        if request.method == "POST":
            action = request.POST.get("action")
            try:
                if action == "suggest":
                    entries = container.suggest_distribution().execute(
                        actor, SuggestDistributionCommand(clinic.id, course_id, start, end)
                    )
                    notice = _("This is a suggestion. Change it if you need to, then save it.")
                elif action == "save":
                    entries = _entries(request.POST.get("entries"))
                    saved = container.save_distribution().execute(
                        actor,
                        SaveDistributionCommand(
                            clinic.id, course_id, _slots(request.POST.get("slots")), entries
                        ),
                    )
                    messages.success(
                        request,
                        _("The distribution was saved: %(added)d added, %(removed)d removed.")
                        % {"added": saved.added, "removed": saved.removed},
                    )
                    return HttpResponseRedirect(request.get_full_path())
                else:
                    raise PermissionDenied
            except DomainError as exc:
                error = localized_message(exc)
        try:
            plan = query.plan(actor, clinic.id, course_id, start, end)
        except DomainError as exc:
            error = error or localized_message(exc)
            start, end = today, today + timedelta(days=PLANNER_DAYS - 1)
            plan = query.plan(actor, clinic.id, course_id, start, end)
        context = {
            "clinics": clinics,
            "clinic": clinic,
            "courses": courses,
            "course": course,
            "start": start,
            "end": end,
            "today": today,
            "error": error,
            "notice": notice,
            "plan_data": _plan_json(plan, plan.entries if entries is None else entries),
            "affected": _affected_rows(plan),
            "can_change": plan.can_change and course is not None,
        }
        return self._render(
            request, "scheduling/dashboard/distribution.html", _("Chair distribution"), context
        )

    # Attendance ------------------------------------------------------------------------

    def attendance_view(self, request):
        actor = self._page_actor(request, ATTENDANCE_URL)
        query = container.distribution_query()
        clinics, clinic = self._pick(request, actor, query)
        today = query.today()
        day = _day(request.GET.get("date"), today)
        can_change = query.can_change(actor) and day <= today
        error = None
        if request.method == "POST":
            if not can_change:
                raise PermissionDenied
            marks = [
                AttendanceMark(pk, request.POST[key] == "1")
                for key in request.POST
                if key.startswith("mark-")
                and (pk := _int(key.removeprefix("mark-"))) is not None
                and request.POST[key] in ("0", "1")
            ]
            try:
                if marks:
                    container.mark_attendance().execute(actor, marks)
            except DomainError as exc:
                error = localized_message(exc)
            else:
                messages.success(request, _("Attendance was saved."))
                return HttpResponseRedirect(request.get_full_path())
        grid = container.clinic_day_query().day(actor, clinic.id, day)
        cells = {(c.session_id, c.chair_id): c for c in grid.cells}
        courses = {c.id: c for c in grid.courses}
        rows = [
            {
                "chair": chair,
                "cells": [
                    {
                        "session": session,
                        "cell": cell,
                        "course": courses.get(cell.course_id) if cell else None,
                    }
                    for session in grid.sessions
                    for cell in [cells.get((session.id, chair.id))]
                ],
            }
            for chair in grid.chairs
        ]
        context = {
            "clinics": clinics,
            "clinic": clinic,
            "day": day,
            "today": today,
            "grid": grid,
            "rows": rows,
            "can_change": can_change,
            "error": error,
            "planned": any(grid.cells),
        }
        return self._render(
            request, "scheduling/dashboard/attendance.html", _("Attendance"), context
        )

    # Chairs now ------------------------------------------------------------------------

    def chairs_now_view(self, request):
        actor = self._page_actor(request, CHAIRS_NOW_URL)
        clinics, clinic = self._pick(request, actor, container.distribution_query())
        now = container.chairs_now_query().chairs_now(actor, clinic.id)
        context = {
            "clinics": clinics,
            "clinic": clinic,
            "now": now,
            "rows": [
                {
                    "chair": chair,
                    "can_seat": not now.closed
                    and chair.state in (ChairState.AVAILABLE, ChairState.RESERVED),
                }
                for chair in now.chairs
            ],
        }
        return self._render(
            request, "scheduling/dashboard/chairs_now.html", _("Chairs now"), context
        )

    def _chair(self, request, chair_id: int):
        actor = self._page_actor(request, CHAIRS_NOW_URL)
        try:
            clinic, chair = container.chairs_now_query().chair(actor, chair_id)
        except NotFoundError:
            raise Http404 from None
        return actor, clinic, chair, f"{reverse(CHAIRS_NOW_URL)}?clinic={clinic.id}"

    def seat_view(self, request, chair_id):
        """The students to choose from, those planned on this chair chosen already. What the
        supervisor should know (BR-15) is shown once before the students are seated."""
        actor, clinic, chair, back = self._chair(request, chair_id)
        query = container.seatable_students_query()
        search = request.POST.get("q", "")
        chosen = tuple(pk for raw in request.POST.getlist("students") if (pk := _int(raw)))
        error = warnings = None
        if request.method == "POST" and request.POST.get("action") == "seat":
            found = query.warnings(actor, clinic.id, chosen)
            shown = ",".join(str(pk) for pk in sorted(chosen))
            if found.any and request.POST.get("warned") != shown:
                warnings = found
            else:
                try:
                    container.seat_student().execute(actor, SeatStudentCommand(chair.id, chosen))
                except DomainError as exc:
                    error = localized_message(exc)
                else:
                    messages.success(request, _("The students were seated."))
                    return HttpResponseRedirect(back)
        students = query.seatable(actor, clinic.id, search, keep=chosen)
        if request.method != "POST":
            chosen = tuple(
                s.id for s in students if s.planned_chair_id == chair.id and s.chair_id is None
            )
        context = {
            "clinic": clinic,
            "chair": chair,
            "students": students,
            "chosen": chosen,
            "warned": ",".join(str(pk) for pk in sorted(chosen)) if warnings else "",
            "warnings": warnings,
            "search": search,
            "error": error,
            "back": back,
        }
        return self._render(request, "scheduling/dashboard/seat.html", _("Seat students"), context)

    def free_view(self, request, chair_id):
        if request.method != "POST":
            return HttpResponseNotAllowed(["POST"])
        actor, _clinic, chair, back = self._chair(request, chair_id)
        try:
            container.free_chair().execute(actor, chair.id)
        except DomainError as exc:
            messages.error(request, localized_message(exc))
        else:
            messages.success(request, _("The chair is free."))
        return HttpResponseRedirect(back)


# --- Sidebar ------------------------------------------------------------------------------------

register_screen(
    Group.LIVE_CHAIRS,
    url_name=BOARD_URL,
    title=_("Live chair board"),
    icon="event_seat",
    visible_to=_can_view_board,
)
register_screen(
    Group.LIVE_CHAIRS,
    model=ChairBoardAccess,
    title=_("Board access"),
    icon="key",
    roles=[roles.DEAN],
)
register_screen(
    Group.SCHEDULING,
    url_name=PLANNER_URL,
    title=_("Chair distribution"),
    icon="calendar_view_week",
)
register_screen(
    Group.SCHEDULING,
    url_name=ATTENDANCE_URL,
    title=_("Attendance"),
    icon="fact_check",
)
register_screen(
    Group.SCHEDULING,
    url_name=CHAIRS_NOW_URL,
    title=_("Chairs now"),
    icon="airline_seat_recline_normal",
    roles=[roles.SUPERVISOR],
)
