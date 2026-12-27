"""Maintenance dashboard screens (DB-14, design section 11): the sidebar group Maintenance.

- Chair status board (``/dashboard/maintenance/ticket/board/``): one card per clinic with its
  chairs in and out of service and open tickets, and its chairs, each with its status, why,
  and its open tickets. The system administrator and management.
- Tickets: every fault with its status and age, filtered by status, clinic, category and
  internal / external; a ticket's page shows its moves. Supervisors see the tickets of their
  clinics and those they reported, and can only report a fault ("Report a fault"); the system
  administrator also starts, sends outside and resolves tickets. Management reads.
- Rounds: every round with its failed checks, filtered by clinic and kind; a round's page
  shows its checks. Only the super admin (or the dean) changes a submitted round's check
  (BR-11).

Every action calls the same services as the app's endpoints. Names of clinics, chairs,
categories and users come through the other modules' facades.
"""

from django import forms
from django.contrib import admin, messages
from django.db.models import Q
from django.http import Http404, HttpResponseRedirect
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils import timezone
from django.utils.translation import get_language
from django.utils.translation import gettext_lazy as _
from unfold.decorators import action, display
from unfold.widgets import (
    UnfoldAdminSelectWidget,
    UnfoldAdminTextareaWidget,
    UnfoldBooleanSwitchWidget,
)

from apps.accounts.dashboard.navigation import Group, register_screen, screen_visible
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin, DashboardTabularInline
from apps.core.domain.errors import DomainError

from . import container
from .application.services import (
    AmendRoundCheckCommand,
    MarkExternalCommand,
    OpenTicketCommand,
    ResolveTicketCommand,
)
from .domain import roles
from .domain.workflow import NOTE_MAX
from .models import STATUS_CHOICES, ChairCheck, Round, Ticket, TicketEvent

FORM_PAGE = "maintenance/dashboard/form_page.html"
BOARD_URL = "admin:maintenance_board"
TICKETS = "admin:maintenance_ticket_changelist"

STATUS_LABELS = {
    _("Open"): "danger",
    _("In progress"): "warning",
    _("External repair"): "info",
    _("Resolved"): "success",
}

ROUND_TIMES = {_("Late"): "warning", _("On time"): "success"}


def _arabic() -> bool:
    return (get_language() or "ar").startswith("ar")


def _time(value) -> str:
    return timezone.localtime(value).strftime("%Y-%m-%d %H:%M") if value else "-"


def _names(request):
    if not hasattr(request, "maintenance_names"):
        request.maintenance_names = container.display_names()
    return request.maintenance_names


def _scope(request, admin_):
    """The clinics whose rows the user reads; ``None`` for all."""
    return container.queries().clinic_scope(admin_.actor(request))


class ClinicFilter(admin.SimpleListFilter):
    title = _("clinic")
    parameter_name = "clinic"

    def lookups(self, request, model_admin):
        return [(str(pk), name) for pk, name in _names(request).clinics(arabic=_arabic())]

    def queryset(self, request, queryset):
        value = self.value()
        return queryset.filter(clinic_id=value) if value and value.isdigit() else queryset


class CategoryFilter(admin.SimpleListFilter):
    title = _("fault category")
    parameter_name = "category"

    def lookups(self, request, model_admin):
        return [(str(pk), name) for pk, name, _b in _names(request).categories(arabic=_arabic())]

    def queryset(self, request, queryset):
        value = self.value()
        return queryset.filter(category_id=value) if value and value.isdigit() else queryset


# --- Forms -------------------------------------------------------------------------------------


def _note_field(label, help_text=""):
    return forms.CharField(
        label=label,
        required=False,
        max_length=NOTE_MAX,
        widget=UnfoldAdminTextareaWidget(attrs={"rows": 4}),
        help_text=help_text,
    )


class ReportFaultForm(forms.Form):
    chair = forms.TypedChoiceField(label=_("Chair"), coerce=int, widget=UnfoldAdminSelectWidget)
    category = forms.TypedChoiceField(
        label=_("Fault category"), coerce=int, widget=UnfoldAdminSelectWidget
    )
    description = _note_field(_("What is wrong"), _("The technicians read it."))

    def __init__(self, chairs, categories, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["chair"].choices = [("", "—"), *chairs]
        self.fields["category"].choices = [
            ("", "—"),
            *(
                (pk, f"{name} ({_('blocks the chair')})" if blocks else name)
                for pk, name, blocks in categories
            ),
        ]


class ExternalForm(forms.Form):
    note = _note_field(_("Note"), _("Who repairs it outside, and why."))


class ResolveForm(forms.Form):
    resolution = _note_field(_("Repair note"), _("How the fault was repaired."))


class AmendCheckForm(forms.Form):
    check = forms.TypedChoiceField(label=_("Check"), coerce=int, widget=UnfoldAdminSelectWidget)
    ok = forms.BooleanField(label=_("OK"), required=False, widget=UnfoldBooleanSwitchWidget)
    note = _note_field(_("Note"), _("Required when the check failed."))
    category = forms.TypedChoiceField(
        label=_("Fault category"),
        coerce=int,
        required=False,
        empty_value=None,
        widget=UnfoldAdminSelectWidget,
        help_text=_("Needed when a check that was OK becomes failed: it opens a ticket."),
    )

    def __init__(self, checks, categories, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["check"].choices = [("", "—"), *checks]
        self.fields["category"].choices = [("", "—"), *((pk, n) for pk, n, _b in categories)]


def _show_error(form, error: DomainError, aliases: dict | None = None) -> None:
    field = error.details.get("field")
    field = (aliases or {}).get(field, field)
    form.add_error(field if field in form.fields else None, localized_message(error))


class _Pages:
    """A form page and the redirect after it, shared by the screens."""

    def _page(self, request, title, form, submit_label, cancel_url, subtitle=""):
        context = {
            **self.admin_site.each_context(request),
            "title": title,
            "subtitle": subtitle,
            "opts": self.model._meta,
            "form": form,
            "submit_label": submit_label,
            "cancel_url": cancel_url,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)


# --- Tickets -----------------------------------------------------------------------------------


class TicketEventInline(DashboardTabularInline):
    model = TicketEvent
    fk_name = "ticket"
    verbose_name = _("move")
    verbose_name_plural = _("moves")
    fields = ("at_time", "from_status", "to_status", "by_name", "note")
    readonly_fields = fields
    can_delete = False

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    @display(description=_("Time"))
    def at_time(self, obj):
        return _time(obj.at)

    @display(description=_("By"))
    def by_name(self, obj):
        return _names(self.request).user(obj.by_id, arabic=_arabic()) if obj.by_id else "-"

    def get_formset(self, request, obj=None, **kwargs):
        self.request = request
        return super().get_formset(request, obj, **kwargs)


@admin.register(Ticket)
class TicketAdmin(_Pages, DashboardModelAdmin):
    """Maintenance → Tickets (MT-05, SV-13, DB-14)."""

    list_per_page = 50
    show_full_result_count = False
    actions = None
    list_filter = ("status", ClinicFilter, CategoryFilter, "is_external")
    actions_detail = ["start_action", "external_action", "resolve_action"]
    inlines = [TicketEventInline]
    fields = (
        "number",
        "status_badge",
        "clinic_name",
        "chair_name",
        "category_name",
        "blocks_chair",
        "is_external",
        "description",
        "reported",
        "round_info",
        "resolved",
        "resolution",
    )
    readonly_fields = fields

    def get_queryset(self, request):
        rows = self.model.objects.all()
        actor = self.actor(request)
        if actor.role in roles.SEE_ALL:
            return rows.order_by("-opened_at", "-id")
        if actor.role != roles.SUPERVISOR:
            return rows.none()
        clinic_ids = list(_scope(request, self))
        return rows.filter(Q(clinic_id__in=clinic_ids) | Q(opened_by_id=actor.user_id)).order_by(
            "-opened_at", "-id"
        )

    def has_add_permission(self, request):
        return super().has_add_permission(request) and self.actor(request).role in roles.REPORTERS

    def has_change_permission(self, request, obj=None):
        return False

    def get_list_display(self, request):
        names = _names(request)
        arabic = _arabic()

        @display(description=_("Ticket"), ordering="id")
        def number(obj):
            return f"#{obj.pk}"

        @display(description=_("Clinic"))
        def clinic(obj):
            return names.clinic(obj.clinic_id, arabic=arabic)

        @display(description=_("Chair"))
        def chair(obj):
            return names.chair(obj.chair_id)

        @display(description=_("Fault category"))
        def category(obj):
            return names.category(obj.category_id, arabic=arabic)

        @display(description=_("Age (days)"))
        def age(obj):
            end = obj.resolved_at or timezone.now()
            return max((end - obj.opened_at).days, 0)

        @display(description=_("Opened"), ordering="opened_at")
        def opened(obj):
            return _time(obj.opened_at)

        return (number, clinic, chair, category, "status_badge", "is_external", age, opened)

    def get_object(self, request, object_id, from_field=None):
        obj = super().get_object(request, object_id, from_field)
        if obj is not None:
            obj.names = _names(request)
        return obj

    @display(description=_("Ticket"))
    def number(self, obj):
        return f"#{obj.pk}"

    @display(description=_("Status"), label=STATUS_LABELS)
    def status_badge(self, obj):
        return obj.get_status_display()

    @display(description=_("Clinic"))
    def clinic_name(self, obj):
        return obj.names.clinic(obj.clinic_id, arabic=_arabic())

    @display(description=_("Chair"))
    def chair_name(self, obj):
        return obj.names.chair(obj.chair_id)

    @display(description=_("Fault category"))
    def category_name(self, obj):
        return obj.names.category(obj.category_id, arabic=_arabic())

    @display(description=_("Reported"))
    def reported(self, obj):
        who = obj.names.user(obj.opened_by_id, arabic=_arabic()) if obj.opened_by_id else ""
        return f"{_time(obj.opened_at)} — {who}" if who else _time(obj.opened_at)

    @display(description=_("Round"))
    def round_info(self, obj):
        check = obj.chair_check
        if check is None:
            return "-"
        round_ = check.round
        return f"{round_.day} — {round_.get_kind_display()}"

    @display(description=_("Fixed"))
    def resolved(self, obj):
        if obj.resolved_at is None:
            return "-"
        return f"{_time(obj.resolved_at)} — {obj.names.user(obj.resolved_by_id, arabic=_arabic())}"

    # --- Report a fault (supervisors, the system administrator) ------------------------------

    def add_view(self, request, form_url="", extra_context=None):
        if not self.has_add_permission(request):
            raise Http404
        actor = self.actor(request)
        names = _names(request)
        arabic = _arabic()
        scope = _scope(request, self)
        clinic_ids = [pk for pk, _n in names.clinics(arabic=arabic) if scope is None or pk in scope]
        form = ReportFaultForm(
            names.chairs_of(clinic_ids, arabic=arabic),
            names.categories(arabic=arabic),
            request.POST or None,
        )
        if request.method == "POST" and form.is_valid():
            data = form.cleaned_data
            try:
                ticket = container.open_ticket().execute(
                    actor, OpenTicketCommand(data["chair"], data["category"], data["description"])
                )
            except DomainError as error:
                _show_error(form, error, {"chair_id": "chair", "category_id": "category"})
            else:
                self.message_user(
                    request,
                    _("The fault was reported: ticket #%(id)d.") % {"id": ticket.id},
                    messages.SUCCESS,
                )
                return HttpResponseRedirect(reverse(TICKETS))
        return self._page(request, _("Report a fault"), form, _("Report"), reverse(TICKETS))

    # --- Work a ticket (the system administrator; technicians use the app) -------------------

    def _works(self, request) -> bool:
        return self.has_view_permission(request) and self.actor(request).role in roles.WORKERS

    def has_start_permission(self, request, object_id=None):
        return self._works(request)

    def has_external_permission(self, request, object_id=None):
        return self._works(request)

    def has_resolve_permission(self, request, object_id=None):
        return self._works(request)

    def _object(self, request, object_id):
        obj = self.get_queryset(request).filter(pk=object_id).first()
        if obj is None:
            raise Http404
        return obj

    def _detail(self, obj) -> str:
        return reverse("admin:maintenance_ticket_change", args=[obj.pk])

    def _done(self, request, obj, message):
        self.message_user(request, message, messages.SUCCESS)
        return HttpResponseRedirect(self._detail(obj))

    @action(description=_("Start"), url_path="start", icon="build", permissions=["start"])
    def start_action(self, request, object_id):
        obj = self._object(request, object_id)
        form = forms.Form(request.POST or None)
        if request.method == "POST":
            try:
                container.start_ticket().execute(self.actor(request), obj.pk)
            except DomainError as error:
                _show_error(form, error)
            else:
                return self._done(request, obj, _("Work on the ticket started."))
        return self._page(
            request,
            _("Start work on the ticket"),
            form,
            _("Start"),
            self._detail(obj),
            f"#{obj.pk}",
        )

    @action(
        description=_("External repair"),
        url_path="external",
        icon="local_shipping",
        permissions=["external"],
    )
    def external_action(self, request, object_id):
        obj = self._object(request, object_id)
        form = ExternalForm(request.POST or None)
        if request.method == "POST" and form.is_valid():
            try:
                container.mark_external().execute(
                    self.actor(request), MarkExternalCommand(obj.pk, form.cleaned_data["note"])
                )
            except DomainError as error:
                _show_error(form, error)
            else:
                return self._done(request, obj, _("The ticket was sent for external repair."))
        return self._page(
            request, _("Send for external repair"), form, _("Send"), self._detail(obj), f"#{obj.pk}"
        )

    @action(description=_("Resolve"), url_path="resolve", icon="task_alt", permissions=["resolve"])
    def resolve_action(self, request, object_id):
        obj = self._object(request, object_id)
        form = ResolveForm(request.POST or None)
        if request.method == "POST" and form.is_valid():
            try:
                container.resolve_ticket().execute(
                    self.actor(request),
                    ResolveTicketCommand(obj.pk, form.cleaned_data["resolution"]),
                )
            except DomainError as error:
                _show_error(form, error)
            else:
                return self._done(request, obj, _("The ticket was resolved."))
        return self._page(
            request, _("Resolve the ticket"), form, _("Resolve"), self._detail(obj), f"#{obj.pk}"
        )

    # --- The chair status board --------------------------------------------------------------

    def get_urls(self):
        return [
            path("board/", self.admin_site.admin_view(self.board_view), name="maintenance_board"),
            *super().get_urls(),
        ]

    def board_view(self, request):
        actor = self.actor(request)
        if not screen_visible(BOARD_URL, actor.role, actor.user_id):
            raise Http404
        queries = container.queries()
        names = _names(request)
        arabic = _arabic()
        now = container.clock().now()
        cards = []
        for clinic in queries.clinics(actor):
            rows = []
            for chair in queries.chairs(actor, clinic.id):
                rows.append(
                    {
                        "chair": chair,
                        "since": _time(chair.status_since) if chair.status_since else "",
                        "tickets": [
                            {
                                "ticket": t,
                                "status": dict(STATUS_CHOICES)[t.status.value],
                                "category": names.category(t.category_id, arabic=arabic),
                                "age": t.age_days(now),
                                "url": reverse("admin:maintenance_ticket_change", args=[t.id]),
                            }
                            for t in chair.open_tickets
                        ],
                    }
                )
            cards.append(
                {
                    "clinic": clinic,
                    "name": clinic.name_ar if arabic or not clinic.name_en else clinic.name_en,
                    "oldest": _time(clinic.oldest_open_at) if clinic.oldest_open_at else "",
                    "rows": rows,
                    "tickets_url": f"{reverse(TICKETS)}?clinic={clinic.id}&status__exact=open",
                }
            )
        context = {
            **self.admin_site.each_context(request),
            "title": _("Chair status board"),
            "content_title": _("Chair status board"),
            "cards": cards,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, "maintenance/dashboard/board.html", context)


# --- Rounds ------------------------------------------------------------------------------------


class ChairCheckInline(DashboardTabularInline):
    model = ChairCheck
    fk_name = "round"
    verbose_name = _("check")
    verbose_name_plural = _("checks")
    fields = ("chair_name", "item_name", "ok", "note", "ticket_link")
    readonly_fields = fields
    can_delete = False

    def has_add_permission(self, request, obj=None):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def get_formset(self, request, obj=None, **kwargs):
        self.request = request
        return super().get_formset(request, obj, **kwargs)

    @display(description=_("Chair"))
    def chair_name(self, obj):
        return _names(self.request).chair(obj.chair_id)

    @display(description=_("Checklist item"))
    def item_name(self, obj):
        return _names(self.request).item(obj.item_id, arabic=_arabic())

    @display(description=_("Ticket"))
    def ticket_link(self, obj):
        ticket = obj.tickets.order_by("id").first()
        return f"#{ticket.pk}" if ticket else "-"


@admin.register(Round)
class RoundAdmin(_Pages, DashboardModelAdmin):
    """Maintenance → Rounds (MT-03, BR-11)."""

    list_per_page = 50
    show_full_result_count = False
    actions = None
    list_filter = ("kind", "late", ClinicFilter, "day")
    actions_detail = ["amend_action"]
    inlines = [ChairCheckInline]
    fields = ("clinic_name", "day", "kind", "technician", "submitted", "late_badge", "failed")
    readonly_fields = fields

    def get_queryset(self, request):
        return self.model.objects.order_by("-day", "-submitted_at", "-id")

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def get_list_display(self, request):
        names = _names(request)
        arabic = _arabic()

        @display(description=_("Clinic"))
        def clinic(obj):
            return names.clinic(obj.clinic_id, arabic=arabic)

        @display(description=_("Technician"))
        def technician(obj):
            return names.user(obj.by_id, arabic=arabic)

        @display(description=_("Failed checks"))
        def failed(obj):
            return obj.checks.filter(ok=False).count()

        @display(description=_("Submitted"), ordering="submitted_at")
        def submitted(obj):
            return _time(obj.submitted_at)

        return ("day", "kind", clinic, technician, failed, submitted, "late_badge")

    def get_object(self, request, object_id, from_field=None):
        obj = super().get_object(request, object_id, from_field)
        if obj is not None:
            obj.names = _names(request)
        return obj

    @display(description=_("In time"), ordering="late", label=ROUND_TIMES)
    def late_badge(self, obj):
        return _("Late") if obj.late else _("On time")

    @display(description=_("Clinic"))
    def clinic_name(self, obj):
        return obj.names.clinic(obj.clinic_id, arabic=_arabic())

    @display(description=_("Technician"))
    def technician(self, obj):
        return obj.names.user(obj.by_id, arabic=_arabic())

    @display(description=_("Submitted"))
    def submitted(self, obj):
        return _time(obj.submitted_at)

    @display(description=_("Failed checks"))
    def failed(self, obj):
        return obj.checks.filter(ok=False).count()

    # --- Change a check (the super admin or the dean, BR-11) ---------------------------------

    def has_amend_permission(self, request, object_id=None):
        return self.has_view_permission(request) and self.actor(request).role in roles.ADMIN_ROLES

    @action(description=_("Change a check"), url_path="amend", icon="edit", permissions=["amend"])
    def amend_action(self, request, object_id):
        obj = self.get_queryset(request).filter(pk=object_id).first()
        if obj is None:
            raise Http404
        names = _names(request)
        arabic = _arabic()
        checks = [
            (
                c.pk,
                f"{names.chair(c.chair_id)} — {names.item(c.item_id, arabic=arabic)}"
                f" ({_('OK') if c.ok else _('Failed')})",
            )
            for c in obj.checks.order_by("chair_id", "item_id", "id")
        ]
        form = AmendCheckForm(checks, names.categories(arabic=arabic), request.POST or None)
        detail = reverse("admin:maintenance_round_change", args=[obj.pk])
        if request.method == "POST" and form.is_valid():
            data = form.cleaned_data
            try:
                container.amend_round_check().execute(
                    self.actor(request),
                    AmendRoundCheckCommand(
                        data["check"], data["ok"], data["note"], data["category"]
                    ),
                )
            except DomainError as error:
                _show_error(form, error, {"category_id": "category"})
            else:
                self.message_user(request, _("The check was changed."), messages.SUCCESS)
                return HttpResponseRedirect(detail)
        return self._page(
            request,
            _("Change a check of the round"),
            form,
            _("Save"),
            detail,
            f"{obj.day} — {obj.get_kind_display()} — {names.clinic(obj.clinic_id, arabic=arabic)}",
        )


# --- Sidebar ------------------------------------------------------------------------------------

_BOARD_ROLES = [*roles.ADMIN_ROLES, roles.MANAGEMENT]

register_screen(
    Group.MAINTENANCE,
    url_name=BOARD_URL,
    title=_("Chair status board"),
    icon="build_circle",
    roles=_BOARD_ROLES,
)
register_screen(Group.MAINTENANCE, model=Ticket, title=_("Tickets"), icon="handyman")
register_screen(
    Group.MAINTENANCE, model=Round, title=_("Rounds"), icon="checklist", roles=_BOARD_ROLES
)
