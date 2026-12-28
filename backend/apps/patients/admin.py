"""Patients dashboard screens (DB-08 to DB-11, DB-20), sidebar group Patients: patients
(register with the duplicate warning, search, edit details with their history, "Send to
diagnosis clinic") and the diagnosis queue (today's and whoever still waits, with "Cancel").

Reception and the system administrator change patients; management sees them read-only (the
site's ``ReadOnlyForManagement``). Supervisors see the patients and the queue of their scope
read-only, under the Clinical group. Every change calls a patients service; the forms call it in
``clean()`` so each error shows on its field (the pattern of setup and academics). No screen
shows clinical data: patients' details only.
"""

from django import forms
from django.contrib import admin, messages
from django.core.exceptions import PermissionDenied
from django.db import transaction
from django.db.models import Q
from django.http import Http404, HttpResponseRedirect
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils import timezone
from django.utils.html import format_html, format_html_join
from django.utils.translation import get_language
from django.utils.translation import gettext_lazy as _
from unfold.decorators import action, display
from unfold.widgets import (
    UnfoldAdminSelectWidget,
    UnfoldAdminTextareaWidget,
    UnfoldBooleanSwitchWidget,
)

from apps.accounts.dashboard.navigation import Group, register_screen
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin
from apps.core.domain.errors import DomainError

from . import container
from .application.dtos import QueueStatus
from .application.services import (
    AssignFromQueueCommand,
    CancelQueueEntryCommand,
    EditPatientDetailsCommand,
    RegisterPatientCommand,
    SendToQueueCommand,
    TransferPatientCommand,
)
from .domain import roles
from .domain.errors import PossibleDuplicateError
from .domain.patient import PatientDetails
from .infrastructure.repositories import scope_filter, search_filter
from .models import DiagnosisQueueEntry, Patient

FORM_PAGE = "patients/dashboard/form_page.html"
DETAIL_FIELDS = ("full_name", "national_id", "date_of_birth", "sex", "job", "phone", "address")


def _arabic() -> bool:
    return (get_language() or "ar").startswith("ar")


def show_service_error(form: forms.Form, error: DomainError) -> None:
    """Show ``error`` on the field it names (``details["field"]``), or above the form."""
    field = str(error.details.get("field", ""))
    for name in (field, field.removesuffix("_id")):
        if name and name in form.fields:
            form.add_error(name, localized_message(error))
            return
    form.add_error(None, localized_message(error))


class ActorScreen(DashboardModelAdmin):
    def _role(self, request) -> str:
        return self.actor(request).role

    def _front_desk(self, request) -> bool:
        return self._role(request) in roles.FRONT_DESK


# --- Patients -----------------------------------------------------------------------------


class PatientForm(forms.ModelForm):
    """Register or edit a patient. ``clean()`` calls ``RegisterPatient`` or
    ``EditPatientDetails``; the form never saves the model itself."""

    confirm_duplicate = forms.BooleanField(
        label=_("Save anyway: this is a different person"),
        required=False,
        widget=forms.HiddenInput,
    )

    actor = None  # set by the screen's get_form, on a new class each time
    saved = None

    class Meta:
        model = Patient
        fields = DETAIL_FIELDS

    def _post_clean(self):
        pass  # the service checks the values, not the model

    def details(self) -> PatientDetails:
        data = self.cleaned_data
        return PatientDetails(
            full_name=data.get("full_name") or "",
            sex=data.get("sex") or "",
            date_of_birth=data.get("date_of_birth"),
            national_id=data.get("national_id") or None,
            phone=data.get("phone") or "",
            job=data.get("job") or "",
            address=data.get("address") or "",
        )

    def clean(self):
        cleaned = super().clean()
        if self.errors:
            return cleaned
        confirm = bool(cleaned.get("confirm_duplicate"))
        try:
            if self.instance.pk is None:
                self.saved = container.register_patient().execute(
                    self.actor, RegisterPatientCommand(self.details(), confirm)
                )
            else:
                self.saved = container.edit_patient_details().execute(
                    self.actor,
                    EditPatientDetailsCommand(self.instance.pk, self.details(), confirm),
                )
        except PossibleDuplicateError as error:
            # DB-08: show the matches and let the user confirm it is another person.
            self.fields["confirm_duplicate"].widget = UnfoldBooleanSwitchWidget()
            self.add_error("confirm_duplicate", localized_message(error))
        except DomainError as error:
            show_service_error(self, error)
        return cleaned


@admin.register(Patient)
class PatientAdmin(ActorScreen):
    form = PatientForm
    list_display = ("file_no", "full_name", "sex", "phone", "national_id", "registered_on")
    list_display_links = ("file_no", "full_name")
    list_filter = ("sex",)
    search_fields = ("file_no",)  # shows the search box; get_search_results does the search
    search_help_text = _("File number, national ID, name or phone, or part of one.")
    list_per_page = 50
    show_full_result_count = False
    actions = None
    actions_detail = ["send_to_queue_action", "transfer_action"]

    def get_queryset(self, request):
        scope = container.resolve_scope().for_actor(self.actor(request))
        return scope_filter(Patient.objects.all(), scope).order_by("-created_at", "-id")

    def get_search_results(self, request, queryset, search_term):
        return search_filter(queryset, search_term), False

    def get_fields(self, request, obj=None):
        fields = [*DETAIL_FIELDS]
        if obj is not None:
            fields = ["file_no", *fields, "change_history"]
        if self.has_change_permission(request, obj):
            fields.append("confirm_duplicate")
        return fields

    def get_readonly_fields(self, request, obj=None):
        return ("file_no", "change_history") if obj is not None else ()

    def get_form(self, request, obj=None, change=False, **kwargs):
        form = super().get_form(request, obj, change=change, **kwargs)
        form.actor = self.actor(request)
        return form

    def has_add_permission(self, request):
        return super().has_add_permission(request) and self._front_desk(request)

    def has_change_permission(self, request, obj=None):
        return (
            super().has_change_permission(request, obj)
            and self._front_desk(request)
            and (obj is None or obj.is_active)
        )

    def _changeform_view(self, request, object_id, form_url, extra_context):
        # The form's service saved in clean(); when the page is shown again with an error,
        # undo it (the view runs in one transaction).
        response = super()._changeform_view(request, object_id, form_url, extra_context)
        if request.method == "POST" and response.status_code == 200:
            transaction.set_rollback(True)
        return response

    def save_form(self, request, form, change):
        return Patient.objects.get(pk=form.saved.id)

    def save_model(self, request, obj, form, change):
        pass

    def save_related(self, request, form, formsets, change):
        pass

    def construct_change_message(self, request, form, formsets, add=False):
        return []

    @display(description=_("Registered"), ordering="created_at")
    def registered_on(self, obj):
        return timezone.localtime(obj.created_at).date()

    @display(description=_("Change history"))
    def change_history(self, obj):
        """DB-11: every version of the details, newest first, with who changed what."""
        versions = list(obj.history.select_related("history_user").order_by("-history_id")[:50])
        rows = []
        for index, version in enumerate(versions):
            older = versions[index + 1] if index + 1 < len(versions) else None
            if older is None:
                what = str(_("Registered"))
            else:
                changes = version.diff_against(older).changes
                what = ", ".join(
                    str(Patient._meta.get_field(change.field).verbose_name) for change in changes
                ) or str(_("No change"))
            when = timezone.localtime(version.history_date).strftime("%Y-%m-%d %H:%M")
            rows.append((when, str(version.history_user or _("System")), what))
        if not rows:
            return "-"
        return format_html(
            '<table class="w-full text-sm"><tbody>{}</tbody></table>',
            format_html_join(
                "",
                '<tr><td class="pe-4 py-1 whitespace-nowrap" dir="ltr">{}</td>'
                '<td class="pe-4 py-1">{}</td><td class="py-1">{}</td></tr>',
                rows,
            ),
        )

    # "Send to diagnosis clinic" (DB-09) ----------------------------------------------------

    def has_send_to_queue_permission(self, request, object_id=None):
        return self.has_change_permission(request)

    @action(
        description=_("Send to diagnosis clinic"),
        url_path="send-to-queue",
        icon="send",
        permissions=["send_to_queue"],
    )
    def send_to_queue_action(self, request, object_id):
        patient = self.get_queryset(request).filter(pk=object_id).first()
        if patient is None:
            raise Http404
        change_url = reverse("admin:patients_patient_change", args=[patient.pk])
        clinics = container.diagnosis_clinics().list()
        form = SendToQueueForm(
            request.POST or None,
            clinics=[
                (c.id, f"{c.number} — {c.name_ar if _arabic() else c.name_en}") for c in clinics
            ],
        )
        if request.method == "POST" and form.is_valid():
            try:
                container.send_to_diagnosis_queue().execute(
                    self.actor(request),
                    SendToQueueCommand(patient.pk, form.cleaned_data["clinic_id"]),
                )
            except DomainError as error:
                show_service_error(form, error)
            else:
                self.message_user(
                    request,
                    _("The patient was sent to the diagnosis clinic's queue."),
                    messages.SUCCESS,
                )
                return HttpResponseRedirect(change_url)
        context = {
            **self.admin_site.each_context(request),
            "title": _("Send to diagnosis clinic"),
            "subtitle": str(patient),
            "opts": self.model._meta,
            "form": form,
            "submit_label": _("Send"),
            "cancel_url": change_url,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)

    # "Transfer to another student" (SV-09, DB-21) ------------------------------------------

    def has_transfer_permission(self, request, object_id=None):
        return self._role(request) == roles.SUPERVISOR

    @action(
        description=_("Transfer to another student"),
        url_path="transfer",
        icon="swap_horiz",
        permissions=["transfer"],
    )
    def transfer_action(self, request, object_id):
        patient = self.get_queryset(request).filter(pk=object_id).first()
        if patient is None:
            raise Http404
        change_url = reverse("admin:patients_patient_change", args=[patient.pk])
        students = container.student_choices().for_transfer(self.actor(request), patient.pk)
        form = TransferForm(request.POST or None, students=students)
        if request.method == "POST" and form.is_valid():
            data = form.cleaned_data
            try:
                container.transfer_patient().execute(
                    self.actor(request),
                    TransferPatientCommand(
                        patient.pk,
                        data["to_student_id"],
                        data["reason"],
                        data.get("from_student_id"),
                    ),
                )
            except DomainError as error:
                show_service_error(form, error)
            else:
                self.message_user(request, _("The patient was transferred."), messages.SUCCESS)
                return HttpResponseRedirect(change_url)
        context = {
            **self.admin_site.each_context(request),
            "title": _("Transfer to another student"),
            "subtitle": str(patient),
            "opts": self.model._meta,
            "form": form,
            "submit_label": _("Transfer"),
            "cancel_url": change_url,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)


def _student_choices(students) -> list[tuple[int | str, str]]:
    """The options of a student field: name, university ID and, when known, the progress."""
    arabic = _arabic()
    options: list[tuple[int | str, str]] = [("", "---------")]
    for s in students:
        parts = [s.name_ar if arabic else s.name_en or s.name_ar, s.university_id or ""]
        if s.required:
            parts.append(f"{s.completed}/{s.required}")
        options.append((s.id, " — ".join(p for p in parts if p)))
    return options


class AssignStudentForm(forms.Form):
    student_id = forms.TypedChoiceField(
        label=_("Student"),
        coerce=int,
        widget=UnfoldAdminSelectWidget,
        help_text=_("Students enrolled this term in a course of this clinic."),
    )

    def __init__(self, *args, students, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["student_id"].choices = _student_choices(students)


class TransferForm(forms.Form):
    from_student_id = forms.TypedChoiceField(
        label=_("From student"), coerce=int, widget=UnfoldAdminSelectWidget
    )
    to_student_id = forms.TypedChoiceField(
        label=_("To student"),
        coerce=int,
        widget=UnfoldAdminSelectWidget,
        help_text=_("The open cases move with the patient."),
    )
    reason = forms.CharField(label=_("Reason"), max_length=500, widget=UnfoldAdminTextareaWidget)

    def __init__(self, *args, students, **kwargs):
        super().__init__(*args, **kwargs)
        if len(students.current) > 1:
            self.fields["from_student_id"].choices = _student_choices(students.current)
        else:  # nothing to choose
            del self.fields["from_student_id"]
        self.fields["to_student_id"].choices = _student_choices(students.others)


class SendToQueueForm(forms.Form):
    clinic_id = forms.TypedChoiceField(
        label=_("Diagnosis clinic"), coerce=int, widget=UnfoldAdminSelectWidget
    )

    def __init__(self, *args, clinics, **kwargs):
        super().__init__(*args, **kwargs)
        self.fields["clinic_id"].choices = clinics
        if len(clinics) == 1:
            self.fields["clinic_id"].initial = clinics[0][0]


class CancelQueueEntryForm(forms.Form):
    reason = forms.CharField(
        label=_("Reason"),
        max_length=500,
        widget=UnfoldAdminTextareaWidget,
        help_text=_("For example: the patient left, or did not come."),
    )


# --- Diagnosis queue ----------------------------------------------------------------------------


class SentDayFilter(admin.SimpleListFilter):
    """By default today's queue and whoever still waits from an earlier day (DB-20), so nobody is
    forgotten; "Today" and "All days" narrow or widen it."""

    title = _("day")
    parameter_name = "day"

    def lookups(self, request, model_admin):
        return (
            ("open", _("Today and still waiting")),
            ("today", _("Today")),
            ("all", _("All days")),
        )

    def queryset(self, request, queryset):
        if self.value() == "all":
            return queryset
        today = Q(sent_at__date=timezone.localdate())
        if self.value() == "today":
            return queryset.filter(today)
        return queryset.filter(today | Q(status=QueueStatus.WAITING.value))

    def choices(self, changelist):
        current = self.value() or "open"
        for value, title in self.lookup_choices:
            yield {
                "selected": current == value,
                "query_string": changelist.get_query_string({self.parameter_name: value}),
                "display": title,
            }


@admin.register(DiagnosisQueueEntry)
class DiagnosisQueueAdmin(ActorScreen):
    """The diagnosis queue: entries are added with "Send to diagnosis clinic". Supervisors give a
    waiting patient to a student with "Assign", as in the app (SV-03, DB-21); "Cancel" takes out
    a patient who left (DB-20)."""

    list_filter = (SentDayFilter, "status")
    list_per_page = 100
    actions = None
    search_fields = ("patient__file_no",)
    search_help_text = _("File number, national ID, name or phone, or part of one.")

    def get_queryset(self, request):
        rows = DiagnosisQueueEntry.objects.filter(patient__is_active=True).select_related("patient")
        actor = self.actor(request)
        if actor.role in roles.SEE_ALL:
            return rows.order_by("sent_at", "id")
        if actor.role == roles.SUPERVISOR:
            clinic_ids = container.resolve_scope().for_actor(actor).clinic_ids
            return rows.filter(clinic_id__in=clinic_ids).order_by("sent_at", "id")
        return rows.none()

    def get_search_results(self, request, queryset, search_term):
        patients = search_filter(Patient.objects.all(), search_term)
        return queryset.filter(patient__in=patients), False

    def get_list_display(self, request):
        arabic = _arabic()
        clinics = {
            c.id: f"{c.number} — {c.name_ar if arabic else c.name_en}"
            for c in container.diagnosis_clinics().list()
        }
        names = container.user_names()

        @display(description=_("Clinic"))
        def clinic(obj):
            return clinics.get(obj.clinic_id, obj.clinic_id)

        @display(description=_("Student"))
        def student(obj):
            """Who has the patient, or the button that gives a waiting one to a student."""
            if can_assign and obj.status == QueueStatus.WAITING:
                return format_html(
                    '<a class="text-primary-600 dark:text-primary-500" href="{}">{}</a>',
                    reverse("admin:patients_diagnosisqueueentry_assign", args=[obj.pk]),
                    _("Assign"),
                )
            return names.name(obj.assigned_student_id, arabic=arabic) or "-"

        can_cancel = self._role(request) in roles.CANCEL_WAITING
        can_assign = self._role(request) == roles.SUPERVISOR

        @display(description=_("Cancellation"))
        def cancellation(obj):
            """The button of a waiting row, or why the entry was cancelled."""
            if obj.status != QueueStatus.WAITING:
                return obj.cancel_reason or "-"
            if not can_cancel:
                return "-"
            return format_html(
                '<a class="text-primary-600 dark:text-primary-500" href="{}">{}</a>',
                reverse("admin:patients_diagnosisqueueentry_cancel", args=[obj.pk]),
                _("Cancel"),
            )

        columns = ("sent_time", "file_no", "patient_name", clinic, "queue_status", student)
        return (*columns, cancellation)

    def get_list_display_links(self, request, list_display):
        return None

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def get_urls(self):
        def page(action: str, view):
            name = f"patients_diagnosisqueueentry_{action}"
            return path(f"<int:object_id>/{action}/", self.admin_site.admin_view(view), name=name)

        pages = [page("cancel", self.cancel_view), page("assign", self.assign_view)]
        return [*pages, *super().get_urls()]

    def assign_view(self, request, object_id):
        """SV-03: choose the student; the service decides whether it is allowed."""
        if self._role(request) != roles.SUPERVISOR:
            raise PermissionDenied
        entry = self.get_queryset(request).filter(pk=object_id).first()
        if entry is None:
            raise Http404
        actor = self.actor(request)
        list_url = reverse("admin:patients_diagnosisqueueentry_changelist")
        form = AssignStudentForm(
            request.POST or None,
            students=container.student_choices().for_queue(actor, entry.clinic_id),
        )
        if request.method == "POST" and form.is_valid():
            try:
                container.assign_from_queue().execute(
                    actor, AssignFromQueueCommand(entry.pk, form.cleaned_data["student_id"])
                )
            except DomainError as error:
                show_service_error(form, error)
            else:
                self.message_user(
                    request, _("The patient was given to the student."), messages.SUCCESS
                )
                return HttpResponseRedirect(list_url)
        context = {
            **self.admin_site.each_context(request),
            "title": _("Give the patient to a student"),
            "subtitle": f"{entry.patient.file_no} — {entry.patient.full_name}",
            "opts": self.model._meta,
            "form": form,
            "submit_label": _("Assign"),
            "cancel_url": list_url,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)

    def cancel_view(self, request, object_id):
        """The reason form of "Cancel"; the service decides whether it is allowed."""
        if self._role(request) not in roles.CANCEL_WAITING:
            raise PermissionDenied
        entry = self.get_queryset(request).filter(pk=object_id).first()
        if entry is None:
            raise Http404
        list_url = reverse("admin:patients_diagnosisqueueentry_changelist")
        form = CancelQueueEntryForm(request.POST or None)
        if request.method == "POST" and form.is_valid():
            try:
                container.cancel_queue_entry().execute(
                    self.actor(request),
                    CancelQueueEntryCommand(entry.pk, form.cleaned_data["reason"]),
                )
            except DomainError as error:
                show_service_error(form, error)
            else:
                self.message_user(
                    request, _("The patient was taken out of the queue."), messages.SUCCESS
                )
                return HttpResponseRedirect(list_url)
        context = {
            **self.admin_site.each_context(request),
            "title": _("Cancel the waiting patient"),
            "subtitle": f"{entry.patient.file_no} — {entry.patient.full_name}",
            "opts": self.model._meta,
            "form": form,
            "submit_label": _("Take out of the queue"),
            "cancel_url": list_url,
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)

    @display(description=_("Sent at"), ordering="sent_at")
    def sent_time(self, obj):
        return timezone.localtime(obj.sent_at).strftime("%Y-%m-%d %H:%M")

    @display(description=_("File number"))
    def file_no(self, obj):
        return obj.patient.file_no

    @display(description=_("Patient"))
    def patient_name(self, obj):
        return obj.patient.full_name

    @display(
        description=_("Status"),
        label={
            _("Waiting"): "warning",
            _("Assigned"): "info",
            _("Done"): "success",
            _("Cancelled"): "danger",
        },
    )
    def queue_status(self, obj):
        return obj.get_status_display()


# --- Sidebar ------------------------------------------------------------------------------------

register_screen(Group.PATIENTS, model=Patient, title=_("Patients"), icon="personal_injury")
register_screen(Group.PATIENTS, model=DiagnosisQueueEntry, title=_("Diagnosis queue"), icon="queue")
# Supervisors have no Patients group (design section 11): they read the patients and the queue
# of their scope under Clinical.
register_screen(
    Group.CLINICAL,
    model=Patient,
    title=_("Patients"),
    icon="personal_injury",
    roles=[roles.SUPERVISOR],
)
register_screen(
    Group.CLINICAL,
    model=DiagnosisQueueEntry,
    title=_("Diagnosis queue"),
    icon="queue",
    roles=[roles.SUPERVISOR],
)
