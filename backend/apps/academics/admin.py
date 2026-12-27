"""Academics dashboard screens (DB-03, DB-05, DB-07), sidebar group Academic setup: courses with
their clinics, case requirements, step templates and supervisors; grading schemes; enrollments;
supervisors; import students and enrollments from Excel.

Every change goes through an academics service (``SaveRecord``, ``SetRecordActive``,
``ImportStudents``, ``ImportEnrollments``); nothing here saves a model itself. The forms call the
services in ``clean()`` so each service error shows on its field (the pattern of setup, P1.1
#8). Terms, departments, clinics and case types are offered through ``SetupFacade``, students
and supervisors through ``AccountsFacade`` (the ``ListChoices`` query). Only the system
administrator sees this group (design section 11); the services check it again.
"""

from typing import Any

from django import forms
from django.contrib import admin, messages
from django.core.exceptions import PermissionDenied
from django.db import transaction
from django.http import Http404, HttpResponse, HttpResponseRedirect
from django.template.response import TemplateResponse
from django.urls import path, reverse
from django.utils.translation import get_language
from django.utils.translation import gettext_lazy as _
from unfold.decorators import display
from unfold.widgets import (
    UnfoldAdminRadioSelectWidget,
    UnfoldAdminSelectWidget,
    UnfoldAdminTextInputWidget,
    UnfoldBooleanSwitchWidget,
)

from apps.accounts.dashboard.navigation import Group, register_screen
from apps.core import container as core_container
from apps.core.api.errors import localized_message
from apps.core.dashboard import DashboardModelAdmin, DashboardTabularInline
from apps.core.domain.errors import DomainError, NotFoundError

from . import container
from .application.dtos import ImportOutcome
from .application.services import (
    ENROLLMENT_COLUMNS,
    STUDENT_COLUMNS,
    SaveRecordCommand,
    SetRecordActiveCommand,
)
from .domain.records import Table
from .models import (
    CaseRequirement,
    Course,
    CourseClinic,
    Enrollment,
    GradingScheme,
    StepTemplate,
    SupervisorScope,
)

IMPORT_PAGE = "academics/dashboard/import.html"
STUDENT_IMPORT_PAGE = "academics/dashboard/student_import.html"


def show_service_error(form: forms.Form, error: DomainError) -> None:
    """Show ``error`` on the field it names (``details["field"]``), or above the form."""
    field = str(error.details.get("field", ""))
    for name in (field, field.removesuffix("_id")):
        if name and name in form.fields:
            form.add_error(name, localized_message(error))
            return
    form.add_error(None, localized_message(error))


def _choices(kind: str) -> list[tuple[Any, str]]:
    """``ListChoices`` options in the page's language: ``"terms"``, ``"clinics"``, …"""
    arabic = (get_language() or "ar").startswith("ar")
    options = getattr(container.list_choices(), kind)()
    return [("", "---------"), *((c.id, c.label_ar if arabic else c.label_en) for c in options)]


def _choice_field(label, *, required: bool = True) -> forms.TypedChoiceField:
    return forms.TypedChoiceField(
        label=label,
        choices=(),  # filled per form, so new records show at once
        coerce=int,
        empty_value=None,
        required=required,
        widget=UnfoldAdminSelectWidget,
    )


# --- One form for every record --------------------------------------------------------


class RecordForm(forms.ModelForm):
    """A record's form. ``clean()`` hands the values to ``SaveRecord``; the model is never
    validated or saved by the form: the services hold the rules.

    ``outside`` maps a form field holding another module's record (``term_id``) to the
    ``ListChoices`` kind that fills it (``"terms"``).
    """

    actor = None  # set by the screen's get_form, on a new class each time
    table: Table | None = None
    outside: dict[str, str] = {}
    saved = None

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        for name, kind in self.outside.items():
            if name in self.fields:
                self.fields[name].choices = _choices(kind)
                if self.instance.pk is not None:
                    self.initial.setdefault(name, getattr(self.instance, name))

    def _post_clean(self):
        pass

    def record_values(self) -> dict[str, Any]:
        """The cleaned values as the service names them: a related record by its id."""
        model_fields = {f.name: f for f in self._meta.model._meta.concrete_fields}
        values = {}
        for name, value in self.cleaned_data.items():
            if name in self.outside:
                values[name] = value
                continue
            field = model_fields.get(name)
            if field is None:
                continue  # a form-only field
            if field.is_relation:
                values[field.attname] = value.pk if value is not None else None
            else:
                values[name] = value
        return values

    def stored_values(self) -> dict[str, Any]:
        if self.instance.pk is None:
            return {}
        return {
            f.attname: getattr(self.instance, f.attname)
            for f in self._meta.model._meta.concrete_fields
        }

    def clean(self):
        cleaned = super().clean()
        if self.errors:
            return cleaned
        try:
            self.saved = container.save_record().execute(
                self.actor,
                SaveRecordCommand(
                    self.table, {**self.stored_values(), **self.record_values()}, self.instance.pk
                ),
            )
        except DomainError as error:
            show_service_error(self, error)
        return cleaned


class RecordAdmin(DashboardModelAdmin):
    """The screen of one academic table. Deactivated records stay in the list (filter
    "active") and are read-only; they can be activated again."""

    table: Table
    form = RecordForm
    list_filter: tuple = ("is_active",)
    actions = ["deactivate_selected", "activate_selected"]
    list_per_page = 50

    def get_queryset(self, request):
        return self.model.all_objects.all()

    def _changeform_view(self, request, object_id, form_url, extra_context):
        # Django runs this view in one transaction. The forms' services save in clean(); when
        # the page is shown again with an error (in the form or an inline), undo what they
        # saved.
        response = super()._changeform_view(request, object_id, form_url, extra_context)
        if request.method == "POST" and response.status_code == 200:
            transaction.set_rollback(True)
        return response

    def get_form(self, request, obj=None, change=False, **kwargs):
        form = super().get_form(request, obj, change=change, **kwargs)
        form.actor = self.actor(request)
        form.table = self.table
        return form

    def get_formset_kwargs(self, request, obj, inline, prefix):
        kwargs = super().get_formset_kwargs(request, obj, inline, prefix)
        kwargs["form_kwargs"] = {**kwargs.get("form_kwargs", {}), "actor": self.actor(request)}
        return kwargs

    def has_change_permission(self, request, obj=None):
        return super().has_change_permission(request, obj) and (
            obj is None or getattr(obj, "is_active", True)
        )

    def save_form(self, request, form, change):
        return self.model.all_objects.get(pk=form.saved.id)

    def save_model(self, request, obj, form, change):
        pass

    def save_related(self, request, form, formsets, change):
        pass  # the inline rows were saved by their forms' services

    def construct_change_message(self, request, form, formsets, add=False):
        return []  # Django's admin log is not written; the services audit every change

    @display(description=_("Status"), label={_("Active"): "success", _("Deactivated"): "danger"})
    def record_status(self, obj):
        return _("Active") if obj.is_active else _("Deactivated")

    def _set_active(self, request, queryset, active: bool) -> None:
        changed = 0
        for record_id in queryset.filter(is_active=not active).values_list("pk", flat=True):
            try:
                container.set_record_active().execute(
                    self.actor(request), SetRecordActiveCommand(self.table, record_id, active)
                )
                changed += 1
            except DomainError as error:
                self.message_user(request, localized_message(error), messages.ERROR)
        message = (
            _("Records activated: %(count)d.") if active else _("Records deactivated: %(count)d.")
        )
        self.message_user(request, message % {"count": changed}, messages.SUCCESS)

    @admin.action(description=_("Deactivate the selected records"), permissions=["change"])
    def deactivate_selected(self, request, queryset):
        self._set_active(request, queryset, False)

    @admin.action(description=_("Activate the selected records"), permissions=["change"])
    def activate_selected(self, request, queryset):
        self._set_active(request, queryset, True)


# --- Rows of a course (inlines) -------------------------------------------------------------


class RowForm(RecordForm):
    """One row of a course's table. A changed row is saved by ``SaveRecord``; the "active"
    switch deactivates or activates it through ``SetRecordActive``. Unchanged rows are left
    alone."""

    active = forms.BooleanField(
        label=_("Active"), required=False, initial=True, widget=UnfoldBooleanSwitchWidget
    )

    def __init__(self, *args, actor=None, **kwargs):
        super().__init__(*args, **kwargs)
        self.actor = actor
        if self.instance.pk is not None:
            self.initial["active"] = self.instance.is_active

    def clean(self):
        cleaned = forms.ModelForm.clean(self)
        if self.errors or (self.instance.pk is not None and not self.has_changed()):
            return cleaned
        active = cleaned.get("active", True)
        try:
            with core_container.unit_of_work():
                if self.instance.pk is not None and active != self.instance.is_active:
                    container.set_record_active().execute(
                        self.actor,
                        SetRecordActiveCommand(self.table, self.instance.pk, active),
                    )
                if active:
                    self.saved = container.save_record().execute(
                        self.actor,
                        SaveRecordCommand(
                            self.table,
                            {**self.stored_values(), **self.record_values()},
                            self.instance.pk,
                        ),
                    )
        except DomainError as error:
            show_service_error(self, error)
        return cleaned


class RowInline(DashboardTabularInline):
    table: Table
    form = RowForm

    def get_queryset(self, request):
        return self.model.all_objects.all()

    def get_formset(self, request, obj=None, **kwargs):
        formset = super().get_formset(request, obj, **kwargs)
        formset.form.table = self.table
        return formset


class CourseClinicForm(RowForm):
    outside = {"clinic_id": "clinics"}
    clinic_id = _choice_field(_("clinic"))


class CourseClinicInline(RowInline):
    model = CourseClinic
    table = Table.COURSE_CLINIC
    form = CourseClinicForm
    fields = ("clinic_id", "active")
    verbose_name = _("clinic where the course runs")
    verbose_name_plural = _("clinics where the course runs")


class CaseRequirementForm(RowForm):
    outside = {"case_type_id": "case_types"}
    case_type_id = _choice_field(_("case type"))


class CaseRequirementInline(RowInline):
    model = CaseRequirement
    table = Table.CASE_REQUIREMENT
    form = CaseRequirementForm
    fields = ("case_type_id", "required_count", "active")


class StepTemplateForm(RowForm):
    outside = {"case_type_id": "case_types"}
    case_type_id = _choice_field(_("case type (empty: every case type)"), required=False)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        if "grading_scheme" in self.fields:
            self.fields["grading_scheme"].queryset = GradingScheme.objects.all()


class StepTemplateInline(RowInline):
    model = StepTemplate
    table = Table.STEP_TEMPLATE
    form = StepTemplateForm
    fields = (
        "order",
        "case_type_id",
        "name_ar",
        "name_en",
        "grading_scheme",
        "photo_required",
        "xray_required",
        "active",
    )
    ordering = ("order", "case_type_id")


class CourseSupervisorForm(RowForm):
    outside = {"supervisor_id": "supervisors", "clinic_id": "clinics"}
    supervisor_id = _choice_field(_("supervisor"))
    clinic_id = _choice_field(_("and clinic (optional)"), required=False)


class CourseSupervisorInline(RowInline):
    model = SupervisorScope
    table = Table.SUPERVISOR_SCOPE
    form = CourseSupervisorForm
    fields = ("supervisor_id", "clinic_id", "active")
    verbose_name = _("supervisor")
    verbose_name_plural = _("supervisors")


# --- Courses (DB-04, DB-05) -------------------------------------------------------------------


class CourseForm(RecordForm):
    outside = {"department_id": "departments", "term_id": "terms"}
    department_id = _choice_field(_("department"))
    term_id = _choice_field(_("term"))

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        if self.instance.pk is None:
            self.initial.setdefault("term_id", container.list_choices().current_term_id())
        else:
            self.fields["term_id"].disabled = True  # a course stays in its term


@admin.register(Course)
class CourseAdmin(RecordAdmin):
    table = Table.COURSE
    form = CourseForm
    list_display = (
        "code",
        "name_ar",
        "name_en",
        "type",
        "term",
        "department",
        "students_per_chair",
        "record_status",
    )
    list_filter = ("type", "term", "department", "is_active")
    list_select_related = ("term", "department")
    search_fields = ("code", "name_ar", "name_en")
    fields = (
        "code",
        "name_ar",
        "name_en",
        "type",
        "department_id",
        "term_id",
        "students_per_chair",
        "any_step_order",
    )

    def get_inlines(self, request, obj):
        # A new course is saved first; its clinics, requirements, steps and supervisors are
        # added on its page.
        if obj is None:
            return []
        return [
            CourseClinicInline,
            CaseRequirementInline,
            StepTemplateInline,
            CourseSupervisorInline,
        ]


# --- Grading schemes (DB-05) -------------------------------------------------------------------


class GradingSchemeForm(RecordForm):
    codes = forms.CharField(
        label=_("codes"),
        required=False,
        help_text=_("For a code list: the codes separated by commas, for example A, B, C."),
        widget=UnfoldAdminTextInputWidget,
    )

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        if self.instance.pk is not None:
            self.initial["codes"] = ", ".join(self.instance.codes or ())


@admin.register(GradingScheme)
class GradingSchemeAdmin(RecordAdmin):
    table = Table.GRADING_SCHEME
    form = GradingSchemeForm
    list_display = ("name_ar", "name_en", "type", "range_or_codes", "record_status")
    list_filter = ("type", "is_active")
    fields = ("name_ar", "name_en", "type", "min_value", "max_value", "codes")

    @display(description=_("Range or codes"))
    def range_or_codes(self, obj):
        if obj.min_value is not None and obj.max_value is not None:
            return f"{obj.min_value.normalize():f} - {obj.max_value.normalize():f}"
        return ", ".join(obj.codes or ())


# --- Supervisors (DB-07) ------------------------------------------------------------------------


class SupervisorScopeForm(RecordForm):
    outside = {"supervisor_id": "supervisors", "clinic_id": "clinics"}
    supervisor_id = _choice_field(_("supervisor"))
    clinic_id = _choice_field(_("clinic"), required=False)

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        if "course" in self.fields:
            self.fields["course"].queryset = Course.objects.select_related("term")
            self.fields["course"].required = False
        if self.instance.pk is not None:
            self.fields["supervisor_id"].disabled = True


@admin.register(SupervisorScope)
class SupervisorScopeAdmin(RecordAdmin):
    table = Table.SUPERVISOR_SCOPE
    form = SupervisorScopeForm
    list_display = ("supervisor", "course", "clinic", "record_status")
    list_filter = ("course", "clinic", "is_active")
    list_select_related = ("supervisor", "course", "clinic")
    search_fields = ("supervisor__full_name_ar", "supervisor__username")
    fields = ("supervisor_id", "course", "clinic_id")


# --- Enrollments and the Excel import (DB-03, US-03) -----------------------------------------


class EnrollmentForm(RecordForm):
    outside = {"student_id": "students"}
    student_id = _choice_field(_("student"))

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        if "course" in self.fields:
            self.fields["course"].queryset = Course.objects.select_related("term")


class ImportForm(forms.Form):
    KINDS = [("students", _("Students")), ("enrollments", _("Enrollments"))]

    kind = forms.ChoiceField(
        label=_("What the file holds"),
        choices=KINDS,
        initial="students",
        widget=UnfoldAdminRadioSelectWidget,
    )
    file = forms.FileField(label=_("Excel file (.xlsx)"))


IMPORT_COLUMNS = {"students": STUDENT_COLUMNS, "enrollments": ENROLLMENT_COLUMNS}


def _report_context(report) -> dict[str, Any]:
    """What ``import_result.html`` shows: the counts and the rejected rows with the reason."""
    return {
        "report": report,
        "rejected": [
            (
                row,
                localized_message(
                    DomainError(row.error_code, row.error_message, row.error_details)
                ),
            )
            for row in report.rejected
        ],
        "counts": [
            (_("Created"), report.count(ImportOutcome.CREATED)),
            (_("Updated"), report.count(ImportOutcome.UPDATED)),
            (_("Already there"), report.count(ImportOutcome.UNCHANGED)),
            (_("Rejected"), report.count(ImportOutcome.REJECTED)),
        ],
    }


@admin.register(Enrollment)
class EnrollmentAdmin(RecordAdmin):
    table = Table.ENROLLMENT
    form = EnrollmentForm
    list_display = ("student", "university_id", "course", "term", "record_status")
    list_filter = ("course", "term", "is_active")
    list_select_related = ("student", "course", "term")
    search_fields = ("student__university_id", "student__full_name_ar", "course__code")
    fields = ("student_id", "course")

    def has_change_permission(self, request, obj=None):
        # An enrollment is ended (deactivated), never moved to another student or course.
        return super().has_change_permission(request) and obj is None

    @display(description=_("university ID"))
    def university_id(self, obj):
        return obj.student.university_id or "—"

    def get_urls(self):
        info = self.opts.app_label, self.opts.model_name
        return [
            path(
                "import/",
                self.admin_site.admin_view(self.import_view),
                name="{}_{}_import".format(*info),
            ),
            path(
                "import/students/<int:import_id>/",
                self.admin_site.admin_view(self.student_import_view),
                name="{}_{}_student_import".format(*info),
            ),
            path(
                "import/template/<str:kind>/",
                self.admin_site.admin_view(self.template_view),
                name="{}_{}_import_template".format(*info),
            ),
            *super().get_urls(),
        ]

    def template_view(self, request, kind: str):
        if not self.has_add_permission(request):
            raise PermissionDenied
        if kind not in IMPORT_COLUMNS:
            raise Http404
        language = "ar" if (get_language() or "ar").startswith("ar") else "en"
        content = container.sheets().template(IMPORT_COLUMNS[kind], language=language)
        response = HttpResponse(
            content,
            content_type="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        )
        response["Content-Disposition"] = f'attachment; filename="{kind}-template.xlsx"'
        return response

    def import_view(self, request):
        """Enrollments are imported in the request. Students go to the worker, because hashing
        their passwords takes longer than a request may, and have their own page."""
        if not self.has_add_permission(request):
            raise PermissionDenied
        form = ImportForm(request.POST or None, request.FILES or None)
        actor = self.actor(request)
        report = None
        if request.method == "POST" and form.is_valid():
            kind = form.cleaned_data["kind"]
            try:
                rows = container.sheets().read(form.cleaned_data["file"], IMPORT_COLUMNS[kind])
                if kind == "students":
                    import_id = container.start_student_import().execute(actor, rows)
                    return HttpResponseRedirect(self._student_import_url(import_id))
                report = container.import_enrollments().execute(actor, rows)
            except DomainError as error:
                show_service_error(form, error)
        context = {
            **self.admin_site.each_context(request),
            "title": _("Import students and enrollments"),
            "opts": self.opts,
            "form": form,
            "open_imports": [
                {
                    "url": self._student_import_url(item.id),
                    "running": item.is_running,
                    "done": item.done,
                    "total": item.total,
                    "started_at": item.started_at,
                }
                for item in container.open_student_imports().execute(actor)
            ],
            "templates": [
                (label, reverse("admin:academics_enrollment_import_template", args=[kind]))
                for kind, label in ImportForm.KINDS
            ],
            **(_report_context(report) if report else {}),
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, IMPORT_PAGE, context)

    @staticmethod
    def _student_import_url(import_id: int) -> str:
        return reverse("admin:academics_enrollment_student_import", args=[import_id])

    def student_import_view(self, request, import_id: int):
        # Admin views are never cached (Cache-Control: no-store), so the passwords are not kept.
        if not self.has_add_permission(request):
            raise PermissionDenied
        actor = self.actor(request)
        actions = {
            "continue": container.continue_student_import,
            "close": container.close_student_import,
        }
        try:
            if request.method == "POST":
                service = actions.get(request.POST.get("action", ""))
                if service is not None:
                    try:
                        service().execute(actor, import_id)
                    except NotFoundError:
                        raise
                    except DomainError as error:
                        messages.error(request, localized_message(error))
                return HttpResponseRedirect(self._student_import_url(import_id))
            item = container.get_student_import().execute(actor, import_id)
        except NotFoundError:
            raise Http404 from None
        context = {
            **self.admin_site.each_context(request),
            "title": _("Student import"),
            "opts": self.opts,
            "item": item,
            "import_url": reverse("admin:academics_enrollment_import"),
            **_report_context(item.report),
        }
        request.current_app = self.admin_site.name
        return TemplateResponse(request, STUDENT_IMPORT_PAGE, context)


# --- Sidebar ------------------------------------------------------------------------------------

register_screen(Group.ACADEMIC_SETUP, model=Course, title=_("Courses"), icon="school")
register_screen(Group.ACADEMIC_SETUP, model=GradingScheme, title=_("Grading schemes"), icon="grade")
register_screen(Group.ACADEMIC_SETUP, model=Enrollment, title=_("Enrollments"), icon="how_to_reg")
register_screen(
    Group.ACADEMIC_SETUP, model=SupervisorScope, title=_("Supervisors"), icon="supervisor_account"
)
register_screen(
    Group.ACADEMIC_SETUP,
    url_name="admin:academics_enrollment_import",
    title=_("Import students"),
    icon="upload_file",
)
