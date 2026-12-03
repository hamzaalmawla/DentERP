"""Workcards dashboard screens (DB-21): sidebar groups Clinical and Approvals.

- Clinical → Work cards, Cases: read-only. Supervisors see the cards of the courses in their
  scope or run in their clinics, and the cases of their clinics or courses; management and the
  system administrator see all.
- Approvals → Steps to approve (supervisors): submitted steps in scope, with "Approve" (with
  the grade) and "Return"; Cases to complete: open cases whose steps are all approved, with
  "Confirm complete". They call the same services as the app's endpoints.

Names of patients, users, clinics, case types and courses come through the other modules'
facades.
"""

from decimal import Decimal, InvalidOperation

from django import forms
from django.contrib import admin, messages
from django.db.models import Q
from django.http import Http404, HttpResponseRedirect
from django.template.response import TemplateResponse
from django.urls import reverse
from django.utils import timezone
from django.utils.html import format_html, format_html_join
from django.utils.translation import get_language
from django.utils.translation import gettext_lazy as _
from unfold.decorators import action, display
from unfold.widgets import UnfoldAdminTextareaWidget, UnfoldAdminTextInputWidget

from apps.accounts.dashboard.navigation import Group, register_screen
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin
from apps.core.domain.errors import DomainError

from . import container
from .application.dtos import CaseStatus, StepStatus
from .application.services import (
    ApproveStepCommand,
    CompleteCaseCommand,
    ReturnStepCommand,
)
from .domain import roles
from .models import Case, CaseToComplete, SubmittedStep, WorkCard

FORM_PAGE = "workcards/dashboard/form_page.html"

STATUS_LABELS = {
    _("Open"): "info",
    _("Completed"): "success",
    _("Cancelled"): "danger",
    _("Pending"): "info",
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


def _names(request):
    if not hasattr(request, "workcards_names"):
        request.workcards_names = container.display_names()
    return request.workcards_names


def _grade(step) -> str:
    if step.grade_code:
        return step.grade_code
    return "" if step.grade_value is None else str(step.grade_value)


def _steps_table(steps):
    arabic = _arabic()
    return _table(
        (_("No."), _("Step"), _("Status"), _("Grade"), _("Submitted"), _("Approved")),
        [
            (
                s.order,
                s.name_ar if arabic or not s.name_en else s.name_en,
                s.status.value,
                _grade(s) or "-",
                _time(s.submitted_at),
                _time(s.approved_at),
            )
            for s in steps
        ],
    )


class _ReadOnly(DashboardModelAdmin):
    list_per_page = 50
    show_full_result_count = False
    actions = None

    def has_add_permission(self, request):
        return False

    def has_change_permission(self, request, obj=None):
        return False


def _case_rows(actor, rows):
    """The cases of the actor's clinics or courses (all for management)."""
    scope = container.queries().dashboard_scope(actor)
    if scope is None:
        return rows
    clinic_ids, course_ids = scope
    return rows.filter(Q(clinic_id__in=clinic_ids) | Q(work_card__course_id__in=course_ids))


@admin.register(WorkCard)
class WorkCardAdmin(_ReadOnly):
    """Clinical → Work cards: each card with its progress and cases (ST-07)."""

    fields = ("card_no", "student_name", "course_name", "progress", "cases")
    readonly_fields = fields

    def get_queryset(self, request):
        rows = self.model.objects.all()
        actor = self.actor(request)
        queries = container.queries()
        if actor.role == roles.SUPERVISOR:
            rows = rows.filter(course_id__in=queries.supervisor_course_ids(actor.user_id))
        elif actor.role not in roles.SEE_ALL:
            rows = rows.none()
        return rows.order_by("course_id", "id")

    def get_list_display(self, request):
        names = _names(request)
        arabic = _arabic()

        @display(description=_("Student"))
        def student(obj):
            return names.user(obj.student_id, arabic=arabic)

        @display(description=_("Course"))
        def course(obj):
            return names.course(obj.course_id, arabic=arabic)

        return ("card_no", student, course)

    def get_object(self, request, object_id, from_field=None):
        obj = super().get_object(request, object_id, from_field)
        if obj is not None:
            obj.names = _names(request)
            obj.detail = container.queries().card(self.actor(request), obj.pk)
        return obj

    @display(description=_("Student"))
    def student_name(self, obj):
        return obj.names.user(obj.student_id, arabic=_arabic())

    @display(description=_("Course"))
    def course_name(self, obj):
        return obj.names.course(obj.course_id, arabic=_arabic())

    @display(description=_("Progress"))
    def progress(self, obj):
        arabic = _arabic()
        return _table(
            (_("Case type"), _("Done"), _("Required")),
            [
                (obj.names.case_type(i.case_type_id, arabic=arabic), i.completed, i.required)
                for i in obj.detail.progress.items
            ],
        )

    @display(description=_("Cases"))
    def cases(self, obj):
        arabic = _arabic()
        return _table(
            (_("Patient"), _("Case type"), _("No."), _("Tooth"), _("Status")),
            [
                (
                    obj.names.patient(c.case.patient_id),
                    obj.names.case_type(c.case.case_type_id, arabic=arabic),
                    c.case.exercise_no,
                    c.case.tooth or "-",
                    c.case.status.value,
                )
                for c in obj.detail.cases
            ],
        )


@admin.register(Case)
class CaseAdmin(_ReadOnly):
    """Clinical → Cases: a case with its steps and grades (ST-08), read-only."""

    list_filter = ("status",)
    fields = (
        "patient_name",
        "status_badge",
        "case_type_name",
        "clinic_name",
        "student_name",
        "tooth",
        "exercise_no",
        "completed",
        "steps_table",
    )
    readonly_fields = fields

    def get_queryset(self, request):
        actor = self.actor(request)
        rows = _case_rows(actor, self.model.objects.select_related("work_card"))
        if actor.role not in roles.SEE_ALL and actor.role != roles.SUPERVISOR:
            rows = rows.none()
        return rows.order_by("-created_at", "-id")

    def get_list_display(self, request):
        names = _names(request)
        arabic = _arabic()

        @display(description=_("Patient"))
        def patient(obj):
            return names.patient(obj.patient_id)

        @display(description=_("Case type"))
        def case_type(obj):
            return names.case_type(obj.case_type_id, arabic=arabic)

        @display(description=_("Student"))
        def student(obj):
            return names.user(obj.work_card.student_id, arabic=arabic)

        return (patient, case_type, student, "status_badge")

    def get_object(self, request, object_id, from_field=None):
        obj = super().get_object(request, object_id, from_field)
        if obj is not None:
            obj.names = _names(request)
            obj.detail = container.queries().case(self.actor(request), obj.pk)
        return obj

    @display(description=_("Status"), label=STATUS_LABELS)
    def status_badge(self, obj):
        return obj.get_status_display()

    @display(description=_("Patient"))
    def patient_name(self, obj):
        return obj.names.patient(obj.patient_id)

    @display(description=_("Case type"))
    def case_type_name(self, obj):
        return obj.names.case_type(obj.case_type_id, arabic=_arabic())

    @display(description=_("Clinic"))
    def clinic_name(self, obj):
        return obj.names.clinic(obj.clinic_id, arabic=_arabic())

    @display(description=_("Student"))
    def student_name(self, obj):
        return obj.names.user(obj.detail.case.student_id, arabic=_arabic())

    @display(description=_("Completed"))
    def completed(self, obj):
        if obj.completed_at is None:
            return "-"
        by = obj.names.user(obj.completed_by_id, arabic=_arabic())
        return f"{_time(obj.completed_at)} — {by}"

    @display(description=_("Steps"))
    def steps_table(self, obj):
        return _steps_table(obj.detail.steps)


# --- Approvals --------------------------------------------------------------------------------


class _Review:
    """Shared by the approvals screens: supervisors only, one record in scope."""

    def has_review_permission(self, request, object_id=None):
        return self.has_view_permission(request) and self.actor(request).role == roles.SUPERVISOR

    def _object(self, request, object_id):
        obj = self.get_queryset(request).filter(pk=object_id).first()
        if obj is None:
            raise Http404
        return obj

    def _page(self, request, title, subtitle, form, submit_label, cancel_url):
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

    def _done(self, request, message, changelist):
        self.message_user(request, message, messages.SUCCESS)
        return HttpResponseRedirect(reverse(changelist))


class ApproveForm(forms.Form):
    grade = forms.CharField(
        label=_("Grade"),
        required=False,
        max_length=20,
        widget=UnfoldAdminTextInputWidget(),
        help_text=_("A number, a grade code, or pass / fail, by the step's grading scheme."),
    )
    comment = forms.CharField(
        label=_("Comment"),
        required=False,
        max_length=1000,
        widget=UnfoldAdminTextareaWidget(attrs={"rows": 3}),
    )

    def command(self, step_id: int) -> ApproveStepCommand:
        grade = (self.cleaned_data["grade"] or "").strip()
        try:
            value = Decimal(grade)
        except InvalidOperation:
            return ApproveStepCommand(step_id, None, grade, self.cleaned_data["comment"])
        return ApproveStepCommand(step_id, value, None, self.cleaned_data["comment"])


class ReturnForm(forms.Form):
    comment = forms.CharField(
        label=_("Comment"),
        required=False,
        max_length=1000,
        widget=UnfoldAdminTextareaWidget(attrs={"rows": 4}),
        help_text=_("What the student should fix."),
    )


@admin.register(SubmittedStep)
class SubmittedStepAdmin(_Review, _ReadOnly):
    """Approvals → Steps to approve: a supervisor grades and approves or returns (US-07)."""

    actions_detail = ["approve_action", "return_action"]
    fields = ("patient_name", "step_name", "student_name", "submitted", "note", "case_steps")
    readonly_fields = fields
    changelist = "admin:workcards_submittedstep_changelist"

    def get_queryset(self, request):
        actor = self.actor(request)
        if actor.role != roles.SUPERVISOR:
            return self.model.objects.none()
        ids = [w.step.id for w in container.queries().waiting_steps(actor)]
        return (
            self.model.objects.filter(pk__in=ids)
            .select_related("case", "case__work_card")
            .order_by("submitted_at", "id")
        )

    def get_list_display(self, request):
        names = _names(request)
        arabic = _arabic()

        @display(description=_("Patient"))
        def patient(obj):
            return names.patient(obj.case.patient_id)

        @display(description=_("Step"))
        def step(obj):
            return f"{obj.order}. {obj.name_ar if arabic or not obj.name_en else obj.name_en}"

        @display(description=_("Student"))
        def student(obj):
            return names.user(obj.student_id, arabic=arabic)

        @display(description=_("Submitted"), ordering="submitted_at")
        def submitted(obj):
            return _time(obj.submitted_at)

        return (patient, step, student, submitted)

    def get_object(self, request, object_id, from_field=None):
        obj = super().get_object(request, object_id, from_field)
        if obj is not None:
            obj.names = _names(request)
            obj.detail = container.queries().case(self.actor(request), obj.case_id)
        return obj

    @display(description=_("Patient"))
    def patient_name(self, obj):
        return obj.names.patient(obj.case.patient_id)

    @display(description=_("Step"))
    def step_name(self, obj):
        return f"{obj.order}. {obj.name_ar if _arabic() or not obj.name_en else obj.name_en}"

    @display(description=_("Student"))
    def student_name(self, obj):
        return obj.names.user(obj.student_id, arabic=_arabic())

    @display(description=_("Submitted"))
    def submitted(self, obj):
        return _time(obj.submitted_at)

    @display(description=_("Steps of the case"))
    def case_steps(self, obj):
        return _steps_table(obj.detail.steps)

    def _change_url(self, obj):
        return reverse("admin:workcards_submittedstep_change", args=[obj.pk])

    @action(description=_("Approve"), url_path="approve", icon="task_alt", permissions=["review"])
    def approve_action(self, request, object_id):
        obj = self._object(request, object_id)
        form = ApproveForm(request.POST or None)
        if request.method == "POST" and form.is_valid():
            try:
                container.approve_step().execute(self.actor(request), form.command(obj.pk))
            except DomainError as error:
                field = error.details.get("field")
                form.add_error(field if field in form.fields else None, localized_message(error))
            else:
                return self._done(request, _("The step was approved."), self.changelist)
        return self._page(
            request,
            _("Approve the step"),
            _names(request).patient(obj.case.patient_id),
            form,
            _("Approve"),
            self._change_url(obj),
        )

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
                container.return_step().execute(
                    self.actor(request), ReturnStepCommand(obj.pk, form.cleaned_data["comment"])
                )
            except DomainError as error:
                field = error.details.get("field")
                form.add_error(field if field in form.fields else None, localized_message(error))
            else:
                return self._done(
                    request, _("The step was returned to the student."), self.changelist
                )
        return self._page(
            request,
            _("Return the step"),
            _names(request).patient(obj.case.patient_id),
            form,
            _("Return"),
            self._change_url(obj),
        )


@admin.register(CaseToComplete)
class CaseToCompleteAdmin(_Review, CaseAdmin):
    """Approvals → Cases to complete: every step approved; the supervisor confirms (SV-08)."""

    list_filter = ()
    actions_detail = ["complete_action"]
    changelist = "admin:workcards_casetocomplete_changelist"

    def get_queryset(self, request):
        if self.actor(request).role != roles.SUPERVISOR:
            return self.model.objects.none()
        rows = (
            super()
            .get_queryset(request)
            .filter(status=CaseStatus.OPEN.value)
            .exclude(steps__status__in=[s.value for s in StepStatus if s != StepStatus.APPROVED])
        )
        return rows.order_by("id")

    def get_list_display(self, request):
        columns = list(super().get_list_display(request))
        columns.remove("status_badge")
        return columns

    @action(
        description=_("Confirm complete"),
        url_path="complete",
        icon="done_all",
        permissions=["review"],
    )
    def complete_action(self, request, object_id):
        obj = self._object(request, object_id)
        cancel_url = reverse("admin:workcards_casetocomplete_change", args=[obj.pk])
        if request.method != "POST":
            return self._page(
                request,
                _("Confirm the case is complete"),
                _names(request).patient(obj.patient_id),
                forms.Form(),
                _("Confirm complete"),
                cancel_url,
            )
        try:
            container.complete_case().execute(self.actor(request), CompleteCaseCommand(obj.pk))
        except DomainError as error:
            self.message_user(request, localized_message(error), messages.ERROR)
            return HttpResponseRedirect(cancel_url)
        return self._done(request, _("The case is complete."), self.changelist)


# --- Sidebar ------------------------------------------------------------------------------------

register_screen(Group.CLINICAL, model=WorkCard, title=_("Work cards"), icon="badge")
register_screen(Group.CLINICAL, model=Case, title=_("Cases"), icon="dentistry")
register_screen(
    Group.APPROVALS,
    model=SubmittedStep,
    title=_("Steps to approve"),
    icon="rule",
    roles=[roles.SUPERVISOR],
)
register_screen(
    Group.APPROVALS,
    model=CaseToComplete,
    title=_("Cases to complete"),
    icon="done_all",
    roles=[roles.SUPERVISOR],
)
