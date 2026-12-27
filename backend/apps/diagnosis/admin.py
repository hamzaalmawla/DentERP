"""Diagnosis dashboard screens (DB-21): sidebar groups Clinical and Approvals.

- Clinical → Diagnoses: read-only, every F1 section of a diagnosis. Supervisors see the
  diagnoses of the clinics they work in; management and the system administrator see all.
- Approvals → Diagnoses to approve (supervisors): the submitted diagnoses of their clinics, with
  "Approve" and "Return" on each, calling the same services as the app's endpoints.

Names of patients, users, clinics and the F1 lists come through the other modules' facades.
"""

from django import forms
from django.contrib import admin, messages
from django.http import Http404, HttpResponseRedirect
from django.template.response import TemplateResponse
from django.urls import reverse
from django.utils import timezone
from django.utils.html import format_html, format_html_join
from django.utils.translation import get_language
from django.utils.translation import gettext_lazy as _
from unfold.decorators import action, display
from unfold.widgets import UnfoldAdminTextareaWidget

from apps.accounts.dashboard.navigation import Group, register_screen
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin
from apps.core.domain.errors import DomainError

from . import container
from .application.dtos import DiagnosisStatus
from .application.services import ReviewCommand
from .domain import roles
from .models import Diagnosis, SubmittedDiagnosis

FORM_PAGE = "diagnosis/dashboard/form_page.html"

STATUS_LABELS = {
    _("Draft"): "info",
    _("Submitted"): "warning",
    _("Approved"): "success",
    _("Returned"): "danger",
}


def _arabic() -> bool:
    return (get_language() or "ar").startswith("ar")


def _time(value) -> str:
    return timezone.localtime(value).strftime("%Y-%m-%d %H:%M") if value else "-"


def _table(headers, rows):
    if not rows:
        return "-"
    return format_html(
        '<table class="w-full text-sm"><thead><tr>{}</tr></thead><tbody>{}</tbody></table>',
        format_html_join("", '<th class="pe-4 py-1 text-start">{}</th>', ((h,) for h in headers)),
        format_html_join(
            "",
            "<tr>{}</tr>",
            (
                (format_html_join("", '<td class="pe-4 py-1">{}</td>', ((c,) for c in row)),)
                for row in rows
            ),
        ),
    )


@admin.register(Diagnosis)
class DiagnosisAdmin(DashboardModelAdmin):
    """Clinical → Diagnoses: every section, read-only. "Refer to a clinic" on an approved one
    opens the referral board's page for a new referral (SV-05, DB-21)."""

    actions_detail = ["refer_action"]

    list_per_page = 50
    show_full_result_count = False
    actions = None
    list_filter = ("status",)
    fields = (
        "patient_name",
        "status_badge",
        "version",
        "clinic_name",
        "student_name",
        "supervisor_name",
        "times",
        "return_comment",
        "chief_complaint",
        "medical_history",
        "dental_chart",
        "soft_tissue",
        "soft_tissue_notes",
        "indices",
        "xray_findings",
        "xray_media_ids",
        "diagnosis_text",
        "plan",
    )
    readonly_fields = fields

    def get_queryset(self, request):
        rows = self.model.objects.all()
        clinics = container.diagnosis_queries().dashboard_clinics(self.actor(request))
        if clinics is not None:
            rows = rows.filter(clinic_id__in=clinics)
        return rows.order_by("-created_at", "-id")

    def get_list_display(self, request):
        names = container.display_names()
        arabic = _arabic()

        @display(description=_("Patient"))
        def patient(obj):
            return names.patient(obj.patient_id)

        @display(description=_("Clinic"))
        def clinic(obj):
            return names.clinic(obj.clinic_id, arabic=arabic)

        @display(description=_("Student"))
        def student(obj):
            return names.user(obj.student_id, arabic=arabic)

        return (patient, "version", "status_badge", clinic, student, "submitted_on")

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False

    def get_object(self, request, object_id, from_field=None):
        obj = super().get_object(request, object_id, from_field)
        if obj is not None:
            # The read-only fields show names and sections read through the facades.
            obj.names = self._names(request)
            obj.dto = container.diagnosis_queries().get(self.actor(request), obj.pk)
        return obj

    def has_refer_permission(self, request, object_id=None):
        """Supervisors, on an approved diagnosis of the clinics they work in."""
        if self.actor(request).role != roles.SUPERVISOR:
            return False
        if object_id is None:
            return True
        approved = DiagnosisStatus.APPROVED.value
        return self.get_queryset(request).filter(pk=object_id, status=approved).exists()

    @action(
        description=_("Refer to a clinic"),
        url_path="refer",
        icon="move_up",
        permissions=["refer"],
    )
    def refer_action(self, request, object_id):
        return HttpResponseRedirect(reverse("admin:referrals_referral_create", args=[object_id]))

    @staticmethod
    def _names(request):
        if not hasattr(request, "diagnosis_names"):
            request.diagnosis_names = container.display_names()
        return request.diagnosis_names

    # --- Columns and fields ------------------------------------------------------------------

    @display(description=_("Status"), label=STATUS_LABELS)
    def status_badge(self, obj):
        return obj.get_status_display()

    @display(description=_("Submitted"), ordering="submitted_at")
    def submitted_on(self, obj):
        return _time(obj.submitted_at)

    @display(description=_("Patient"))
    def patient_name(self, obj):
        return obj.names.patient(obj.patient_id)

    @display(description=_("Clinic"))
    def clinic_name(self, obj):
        return obj.names.clinic(obj.clinic_id, arabic=_arabic())

    @display(description=_("Student"))
    def student_name(self, obj):
        return obj.names.user(obj.student_id, arabic=_arabic())

    @display(description=_("Supervisor"))
    def supervisor_name(self, obj):
        return obj.names.user(obj.supervisor_id, arabic=_arabic()) or "-"

    @display(description=_("Dates"))
    def times(self, obj):
        return _table(
            (_("Started"), _("Submitted"), _("Returned"), _("Approved")),
            [
                (
                    _time(obj.created_at),
                    _time(obj.submitted_at),
                    _time(obj.returned_at),
                    _time(obj.approved_at),
                )
            ],
        )

    @display(description=_("Medical history"))
    def medical_history(self, obj):
        questions = obj.names.lists(arabic=_arabic())["history"]
        return _table(
            (_("Question"), _("Answer"), _("Details")),
            [
                (questions.get(a.item_id, a.item_id), a.answer, a.details)
                for a in obj.dto.medical_history
            ],
        )

    @display(description=_("Dental chart"))
    def dental_chart(self, obj):
        codes = obj.names.lists(arabic=_arabic())["codes"]
        return _table(
            (_("Tooth"), _("Code")),
            [(f.tooth, codes.get(f.code_id, f.code_id)) for f in obj.dto.tooth_findings],
        )

    @display(description=_("Soft tissue"))
    def soft_tissue(self, obj):
        sites = obj.names.lists(arabic=_arabic())["sites"]
        return _table(
            (_("Site"), _("Normal"), _("Note")),
            [
                (sites.get(f.site_id, f.site_id), _("Yes") if f.is_normal else _("No"), f.note)
                for f in obj.dto.soft_tissue_findings
            ],
        )

    @display(description=_("Calculus and plaque indices"))
    def indices(self, obj):
        surfaces = obj.names.lists(arabic=_arabic())["indices"]
        return _table(
            (_("Surface"), _("Score")),
            [
                (surfaces.get(s.definition_id, s.definition_id), s.score)
                for s in obj.dto.index_scores
            ],
        )

    @display(description=_("Treatment plan"))
    def plan(self, obj):
        names = obj.names
        return _table(
            (_("Treatment"), _("Teeth"), _("Note"), _("Status")),
            [
                (
                    names.treatment_type(i.treatment_type_id, arabic=_arabic()),
                    " ".join(str(t) for t in i.teeth),
                    i.note,
                    i.status.value,
                )
                for i in obj.dto.plan_items
            ],
        )


class ReturnForm(forms.Form):
    comment = forms.CharField(
        label=_("Comment"),
        required=False,
        max_length=1000,
        widget=UnfoldAdminTextareaWidget(attrs={"rows": 4}),
        help_text=_("What the student should fix."),
    )


@admin.register(SubmittedDiagnosis)
class SubmittedDiagnosisAdmin(DiagnosisAdmin):
    """Approvals → Diagnoses to approve: a supervisor approves or returns (US-13, DB-21)."""

    list_filter = ()
    actions_detail = ["approve_action", "return_action"]

    def get_queryset(self, request):
        if self.actor(request).role != roles.SUPERVISOR:
            return self.model.objects.none()
        rows = super().get_queryset(request).filter(status=DiagnosisStatus.SUBMITTED.value)
        return rows.order_by("submitted_at", "id")

    def get_list_display(self, request):
        columns = list(super().get_list_display(request))
        columns.remove("status_badge")
        return columns

    def has_review_permission(self, request, object_id=None):
        return self.has_view_permission(request) and self.actor(request).role == roles.SUPERVISOR

    def _object(self, request, object_id):
        obj = self.get_queryset(request).filter(pk=object_id).first()
        if obj is None:
            raise Http404
        return obj

    def _done(self, request, message):
        self.message_user(request, message, messages.SUCCESS)
        return HttpResponseRedirect(reverse("admin:diagnosis_submitteddiagnosis_changelist"))

    def _change_url(self, obj):
        return reverse("admin:diagnosis_submitteddiagnosis_change", args=[obj.pk])

    @action(
        description=_("Approve"),
        url_path="approve",
        icon="task_alt",
        permissions=["review"],
    )
    def approve_action(self, request, object_id):
        obj = self._object(request, object_id)
        if request.method != "POST":
            context = {
                **self.admin_site.each_context(request),
                "title": _("Approve the diagnosis"),
                "subtitle": self._names(request).patient(obj.patient_id),
                "opts": self.model._meta,
                "form": forms.Form(),
                "submit_label": _("Approve"),
                "cancel_url": self._change_url(obj),
            }
            request.current_app = self.admin_site.name
            return TemplateResponse(request, FORM_PAGE, context)
        try:
            container.approve_diagnosis().execute(self.actor(request), ReviewCommand(obj.pk))
        except DomainError as error:
            self.message_user(request, localized_message(error), messages.ERROR)
            return HttpResponseRedirect(self._change_url(obj))
        return self._done(request, _("The diagnosis was approved."))

    @action(
        description=_("Return to the student"),
        url_path="return",
        icon="undo",
        permissions=["review"],
    )
    def return_action(self, request, object_id):
        obj = self._object(request, object_id)
        form = ReturnForm(request.POST or None)
        if request.method == "POST" and form.is_valid():
            try:
                container.return_diagnosis().execute(
                    self.actor(request), ReviewCommand(obj.pk, form.cleaned_data["comment"])
                )
            except DomainError as error:
                field = error.details.get("field")
                form.add_error(field if field in form.fields else None, localized_message(error))
            else:
                return self._done(request, _("The diagnosis was returned to the student."))
        context = {
            **self.admin_site.each_context(request),
            "title": _("Return the diagnosis"),
            "subtitle": self._names(request).patient(obj.patient_id),
            "opts": self.model._meta,
            "form": form,
            "submit_label": _("Return"),
            "cancel_url": self._change_url(obj),
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, FORM_PAGE, context)


# --- Sidebar ------------------------------------------------------------------------------------

register_screen(Group.CLINICAL, model=Diagnosis, title=_("Diagnoses"), icon="stethoscope")
register_screen(
    Group.APPROVALS,
    model=SubmittedDiagnosis,
    title=_("Diagnoses to approve"),
    icon="fact_check",
    roles=[roles.SUPERVISOR],
)
