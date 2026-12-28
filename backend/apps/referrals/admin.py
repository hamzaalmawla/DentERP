"""Referrals dashboard screen (DB-13): Clinical → Referral board.

Every referral with its status and age in days, filtered by clinic, department and status.
Supervisors see the referrals sent to or from their clinics and, on a referral to their clinic,
"Accept", "Reject" (with a reason) and "Assign" (to an eligible student, with their progress);
management and the system administrator see all, read-only. "Refer to a clinic" on an approved
diagnosis opens the page that creates a referral (SV-05, DB-21). The actions call the same services
as the app's endpoints.

Names of patients, users, clinics and departments come through the other modules' facades.
"""

from django import forms
from django.contrib import admin, messages
from django.core.exceptions import PermissionDenied
from django.db.models import Q
from django.http import Http404, HttpResponseRedirect
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils import timezone
from django.utils.translation import get_language
from django.utils.translation import gettext_lazy as _
from unfold.decorators import action, display
from unfold.widgets import (
    UnfoldAdminCheckboxSelectMultipleWidget,
    UnfoldAdminSelectWidget,
    UnfoldAdminTextareaWidget,
    UnfoldAdminTextInputWidget,
)

from apps.accounts.dashboard.navigation import Group, register_screen
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError

from . import container
from .application.dtos import ReferralStatus
from .application.services import (
    AcceptReferralCommand,
    AssignReferralCommand,
    CreateReferralCommand,
    RejectReferralCommand,
)
from .domain import roles
from .models import Referral

FORM_PAGE = "referrals/dashboard/form_page.html"
CHANGELIST = "admin:referrals_referral_changelist"

STATUS_LABELS = {
    _("Sent"): "warning",
    _("Accepted"): "info",
    _("Rejected"): "danger",
    _("Assigned"): "info",
    _("In treatment"): "info",
    _("Completed"): "success",
}


def _arabic() -> bool:
    return (get_language() or "ar").startswith("ar")


def _time(value) -> str:
    return timezone.localtime(value).strftime("%Y-%m-%d %H:%M") if value else "-"


def _names(request):
    if not hasattr(request, "referrals_names"):
        request.referrals_names = container.display_names()
    return request.referrals_names


def _age_days(obj) -> int:
    end = obj.completed_at or obj.rejected_at or timezone.now()
    return max((end - obj.sent_at).days, 0)


class ClinicFilter(admin.SimpleListFilter):
    """The receiving or the referring clinic."""

    title = _("clinic")
    parameter_name = "clinic"

    def lookups(self, request, model_admin):
        return [(str(pk), name) for pk, name, _dep in _names(request).clinics(arabic=_arabic())]

    def queryset(self, request, queryset):
        value = self.value()
        if value and value.isdigit():
            return queryset.filter(Q(to_clinic_id=value) | Q(from_clinic_id=value))
        return queryset


class DepartmentFilter(admin.SimpleListFilter):
    """The department of the receiving clinic."""

    title = _("department")
    parameter_name = "department"

    def lookups(self, request, model_admin):
        return [(str(pk), name) for pk, name in _names(request).departments(arabic=_arabic())]

    def queryset(self, request, queryset):
        value = self.value()
        if not (value and value.isdigit()):
            return queryset
        clinic_ids = [
            pk for pk, _n, dep in _names(request).clinics(arabic=False) if dep == int(value)
        ]
        return queryset.filter(to_clinic_id__in=clinic_ids)


class RejectForm(forms.Form):
    reason = forms.CharField(
        label=_("Reason"),
        required=False,
        max_length=1000,
        widget=UnfoldAdminTextareaWidget(attrs={"rows": 4}),
        help_text=_("Why the referral is rejected; the referring supervisor reads it."),
    )


class AssignForm(forms.Form):
    student = forms.TypedChoiceField(
        label=_("Student"),
        coerce=int,
        widget=UnfoldAdminSelectWidget(),
        help_text=_(
            "Students enrolled this term in a course run in this clinic, with their "
            "completed and required cases."
        ),
    )

    def __init__(self, candidates, *args, **kwargs):
        super().__init__(*args, **kwargs)
        arabic = _arabic()
        self.fields["student"].choices = [
            (
                c.student_id,
                f"{c.name_ar if arabic or not c.name_en else c.name_en}"
                f" ({c.university_id or c.student_id}) — {c.completed_count}/{c.required_count}",
            )
            for c in candidates
        ]


class CreateForm(forms.Form):
    plan_item_ids = forms.TypedMultipleChoiceField(
        label=_("Treatments to refer"),
        coerce=int,
        widget=UnfoldAdminCheckboxSelectMultipleWidget,
        help_text=_("The treatments of the plan that are not referred yet."),
    )
    to_clinic_id = forms.TypedChoiceField(
        label=_("To clinic"), coerce=int, widget=UnfoldAdminSelectWidget
    )
    procedure = forms.CharField(
        label=_("Procedure"), required=False, widget=UnfoldAdminTextInputWidget
    )
    note = forms.CharField(
        label=_("Note"), required=False, widget=UnfoldAdminTextareaWidget(attrs={"rows": 4})
    )

    def __init__(self, choices, *args, **kwargs):
        super().__init__(*args, **kwargs)
        arabic = _arabic()

        def name(row) -> str:
            return row.name_ar if arabic or not row.name_en else row.name_en

        def item(i) -> str:
            teeth = " ".join(str(tooth) for tooth in i.teeth)
            return " — ".join(part for part in (name(i), teeth, i.note) if part)

        self.fields["plan_item_ids"].choices = [(i.id, item(i)) for i in choices.items]
        clinics = [(c.id, f"{c.number} — {name(c)}") for c in choices.clinics]
        self.fields["to_clinic_id"].choices = [("", "---------"), *clinics]
        if len(clinics) == 1:
            self.fields["to_clinic_id"].initial = clinics[0][0]


@admin.register(Referral)
class ReferralAdmin(DashboardModelAdmin):
    """Clinical → Referral board (DB-13, SV-06)."""

    list_per_page = 50
    show_full_result_count = False
    actions = None
    list_filter = ("status", ClinicFilter, DepartmentFilter)
    actions_detail = ["accept_action", "reject_action", "assign_action"]
    fields = (
        "patient_name",
        "status_badge",
        "from_clinic_name",
        "to_clinic_name",
        "referred_by_name",
        "procedure",
        "note",
        "sent",
        "age",
        "accepted",
        "assigned_student_name",
        "reject_reason",
        "completed",
    )
    readonly_fields = fields

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def get_queryset(self, request):
        rows = self.model.objects.all()
        actor = self.actor(request)
        if actor.role in roles.SEE_ALL:
            return rows.order_by("-sent_at", "-id")
        if actor.role != roles.SUPERVISOR:
            return rows.none()
        clinic_ids = list(container.queries().clinic_scope(actor))
        return rows.filter(
            Q(to_clinic_id__in=clinic_ids) | Q(from_clinic_id__in=clinic_ids)
        ).order_by("-sent_at", "-id")

    def get_list_display(self, request):
        names = _names(request)
        arabic = _arabic()

        @display(description=_("Patient"))
        def patient(obj):
            return names.patient(obj.patient_id)

        @display(description=_("From clinic"))
        def from_clinic(obj):
            return names.clinic(obj.from_clinic_id, arabic=arabic)

        @display(description=_("To clinic"))
        def to_clinic(obj):
            return names.clinic(obj.to_clinic_id, arabic=arabic)

        @display(description=_("Age (days)"))
        def age(obj):
            return _age_days(obj)

        @display(description=_("Sent"), ordering="sent_at")
        def sent(obj):
            return _time(obj.sent_at)

        return (patient, from_clinic, to_clinic, "status_badge", age, sent)

    def get_object(self, request, object_id, from_field=None):
        obj = super().get_object(request, object_id, from_field)
        if obj is not None:
            obj.names = _names(request)
        return obj

    @display(description=_("Status"), label=STATUS_LABELS)
    def status_badge(self, obj):
        return obj.get_status_display()

    @display(description=_("Patient"))
    def patient_name(self, obj):
        return obj.names.patient(obj.patient_id)

    @display(description=_("From clinic"))
    def from_clinic_name(self, obj):
        return obj.names.clinic(obj.from_clinic_id, arabic=_arabic())

    @display(description=_("To clinic"))
    def to_clinic_name(self, obj):
        return obj.names.clinic(obj.to_clinic_id, arabic=_arabic())

    @display(description=_("Referred by"))
    def referred_by_name(self, obj):
        return obj.names.user(obj.referred_by_id, arabic=_arabic())

    @display(description=_("Sent"))
    def sent(self, obj):
        return _time(obj.sent_at)

    @display(description=_("Age (days)"))
    def age(self, obj):
        return _age_days(obj)

    @display(description=_("Accepted"))
    def accepted(self, obj):
        if obj.accepted_at is None:
            return "-"
        return f"{_time(obj.accepted_at)} — {obj.names.user(obj.accepted_by_id, arabic=_arabic())}"

    @display(description=_("Assigned student"))
    def assigned_student_name(self, obj):
        return obj.names.user(obj.assigned_student_id, arabic=_arabic()) or "-"

    @display(description=_("Completed"))
    def completed(self, obj):
        return _time(obj.completed_at)

    # --- "Refer to a clinic" on an approved diagnosis (SV-05, DB-21) ---------------------------

    def get_urls(self):
        view = self.admin_site.admin_view(self.create_view)
        name = "referrals_referral_create"
        return [path("create/<int:diagnosis_id>/", view, name=name), *super().get_urls()]

    def create_view(self, request, diagnosis_id):
        actor = self.actor(request)
        diagnosis_url = reverse("admin:diagnosis_diagnosis_change", args=[diagnosis_id])
        try:
            choices = container.referral_choices().of(actor, diagnosis_id)
        except AccessDeniedError:
            raise PermissionDenied from None
        except NotFoundError:
            raise Http404 from None
        except DomainError as error:
            self.message_user(request, localized_message(error), messages.ERROR)
            return HttpResponseRedirect(diagnosis_url)
        form = CreateForm(choices, request.POST or None)
        if request.method == "POST" and form.is_valid():
            data = form.cleaned_data
            try:
                referral = container.create_referral().execute(
                    actor,
                    CreateReferralCommand(
                        diagnosis_id,
                        tuple(data["plan_item_ids"]),
                        data["to_clinic_id"],
                        data["procedure"],
                        data["note"],
                    ),
                )
            except DomainError as error:
                self._show_error(form, error)
            else:
                self.message_user(request, _("The referral was sent."), messages.SUCCESS)
                url = reverse("admin:referrals_referral_change", args=[referral.id])
                return HttpResponseRedirect(url)
        context = {
            **self.admin_site.each_context(request),
            "title": _("Refer to a clinic"),
            "subtitle": _names(request).patient(choices.patient_id),
            "opts": self.model._meta,
            "form": form,
            "submit_label": _("Send"),
            "cancel_url": diagnosis_url,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)

    # --- Actions of a supervisor of the receiving clinic -------------------------------------

    def _receives(self, request, object_id) -> bool:
        actor = self.actor(request)
        if actor.role != roles.SUPERVISOR:
            return False
        if object_id is None:
            return True
        obj = Referral.objects.filter(pk=object_id).first()
        return obj is not None and obj.to_clinic_id in container.queries().clinic_scope(actor)

    def has_accept_permission(self, request, object_id=None):
        return self.has_view_permission(request) and self._receives(request, object_id)

    def has_reject_permission(self, request, object_id=None):
        return self.has_accept_permission(request, object_id)

    def has_assign_permission(self, request, object_id=None):
        return self.has_accept_permission(request, object_id)

    def _object(self, request, object_id):
        obj = self.get_queryset(request).filter(pk=object_id).first()
        if obj is None:
            raise Http404
        return obj

    def _page(self, request, obj, title, form, submit_label):
        context = {
            **self.admin_site.each_context(request),
            "title": title,
            "subtitle": _names(request).patient(obj.patient_id),
            "opts": self.model._meta,
            "form": form,
            "submit_label": submit_label,
            "cancel_url": reverse("admin:referrals_referral_change", args=[obj.pk]),
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)

    def _done(self, request, message):
        self.message_user(request, message, messages.SUCCESS)
        return HttpResponseRedirect(reverse(CHANGELIST))

    @staticmethod
    def _show_error(form, error: DomainError) -> None:
        field = error.details.get("field")
        if field == "student_id":
            field = "student"
        form.add_error(field if field in form.fields else None, localized_message(error))

    @action(description=_("Accept"), url_path="accept", icon="check", permissions=["accept"])
    def accept_action(self, request, object_id):
        obj = self._object(request, object_id)
        form = forms.Form(request.POST or None)
        if request.method == "POST":
            try:
                container.accept_referral().execute(
                    self.actor(request), AcceptReferralCommand(obj.pk)
                )
            except DomainError as error:
                self._show_error(form, error)
            else:
                return self._done(request, _("The referral was accepted."))
        return self._page(request, obj, _("Accept the referral"), form, _("Accept"))

    @action(description=_("Reject"), url_path="reject", icon="block", permissions=["reject"])
    def reject_action(self, request, object_id):
        obj = self._object(request, object_id)
        form = RejectForm(request.POST or None)
        if request.method == "POST" and form.is_valid():
            try:
                container.reject_referral().execute(
                    self.actor(request), RejectReferralCommand(obj.pk, form.cleaned_data["reason"])
                )
            except DomainError as error:
                self._show_error(form, error)
            else:
                return self._done(request, _("The referral was rejected."))
        return self._page(request, obj, _("Reject the referral"), form, _("Reject"))

    @action(
        description=_("Assign to a student"),
        url_path="assign",
        icon="person_add",
        permissions=["assign"],
    )
    def assign_action(self, request, object_id):
        obj = self._object(request, object_id)
        actor = self.actor(request)
        candidates = container.queries().eligible_students(actor, obj.pk)
        form = AssignForm(candidates, request.POST or None)
        if obj.status != ReferralStatus.ACCEPTED.value and request.method != "POST":
            self.message_user(request, _("Accept the referral before assigning a student."))
        if request.method == "POST" and form.is_valid():
            try:
                container.assign_referral().execute(
                    actor, AssignReferralCommand(obj.pk, form.cleaned_data["student"])
                )
            except DomainError as error:
                self._show_error(form, error)
            else:
                return self._done(request, _("The referral was assigned; the case is open."))
        return self._page(request, obj, _("Assign to a student"), form, _("Assign"))


register_screen(Group.CLINICAL, model=Referral, title=_("Referral board"), icon="move_up")
