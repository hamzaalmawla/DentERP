"""Scheduling dashboard screens (design section 11).

P1.5b: the sidebar group Live chairs with two screens:

- Live chair board: a custom page at ``/dashboard/live-chairs/``, refreshed every 10 seconds
  from ``/dashboard/live-chairs/data/`` (JSON, session login, ETag / 304; the routes are in
  ``config/urls.py``, ``live_chair_urls``). Shown to the dean and to users the dean
  granted; everyone else gets 404 on the page and its data.
- Board access (dean only): the active grants, "Grant access" and "Remove".

P1.8 adds the Scheduling group (distribution planner, attendance).
"""

from django import forms
from django.contrib import admin, messages
from django.core.exceptions import PermissionDenied
from django.http import Http404, HttpResponseNotModified, HttpResponseRedirect, JsonResponse
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils.translation import gettext_lazy as _
from unfold.widgets import UnfoldAdminSelectWidget

from apps.accounts.dashboard.navigation import Group, register_screen, screen_visible
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin
from apps.core.domain.errors import DomainError

from . import container
from .api.serializers import ClinicNowSerializer
from .domain import roles
from .models import ChairBoardAccess

BOARD_URL = "scheduling_live_board"


def _can_view_board(user_id: int) -> bool:
    return container.facade().can_view_board(user_id)


class GrantAccessForm(forms.Form):
    user = forms.TypedChoiceField(label=_("User"), coerce=int, widget=UnfoldAdminSelectWidget)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        users = {
            user.id: f"{user.full_name_ar} ({user.username})"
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
            "opts": self.opts,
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
