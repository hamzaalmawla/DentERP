"""The Academic setup screens (design section 11): super admin only, every change through a
service, and the Excel import (US-03) end to end against PostgreSQL."""

import time
from datetime import date, timedelta
from io import BytesIO

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from django.urls import reverse
from openpyxl import Workbook, load_workbook

from apps.academics.application.dtos import ImportOutcome
from apps.academics.models import (
    CaseRequirement,
    Course,
    CourseClinic,
    Enrollment,
    GradingScheme,
    StepTemplate,
    StudentImport,
)
from apps.accounts.models import User
from apps.core.models import AuditLog
from apps.setup.models import CaseType, Clinic, Department, Term

pytestmark = pytest.mark.django_db

SCREENS = [
    "admin:academics_course_changelist",
    "admin:academics_course_add",
    "admin:academics_gradingscheme_changelist",
    "admin:academics_enrollment_changelist",
    "admin:academics_supervisorscope_changelist",
    "admin:academics_enrollment_import",
]


@pytest.fixture
def world(db):
    term = Term.objects.create(
        name="2026-2027 Fall",
        start_date=date(2026, 9, 14),
        end_date=date(2027, 1, 29),
        is_current=True,
    )
    return {
        "term": term,
        "department": Department.objects.create(name_ar="اللبية", name_en="Endodontics"),
        "clinic": Clinic.objects.create(
            number="2", name_ar="لبية", name_en="Endo", type="treatment"
        ),
        "case_type": CaseType.objects.create(name_ar="أمامية", name_en="Anterior", kind="clinical"),
        "scheme": GradingScheme.objects.create(
            name_ar="0-100", name_en="0-100", type="numeric", min_value=0, max_value=100
        ),
    }


def _course(world, **values) -> Course:
    return Course.objects.create(
        code="ENDO4",
        name_ar="لبية",
        name_en="Endo",
        type="clinical",
        department=world["department"],
        term=world["term"],
        **values,
    )


@pytest.mark.parametrize("url", SCREENS)
def test_the_super_admin_opens_every_screen(dashboard, world, url):
    assert dashboard("super_admin").get(reverse(url)).status_code == 200


@pytest.mark.parametrize("role", ["management", "reception", "supervisor"])
@pytest.mark.parametrize("url", SCREENS)
def test_other_dashboard_roles_are_refused(dashboard, world, role, url):
    assert dashboard(role).get(reverse(url)).status_code == 403


def test_the_sidebar_lists_the_academic_setup_group(dashboard, world):
    page = dashboard("super_admin").get(reverse("admin:index")).content.decode()

    for title in ("Academic setup", "Courses", "Grading schemes", "Enrollments", "Import students"):
        assert title in page


class TestCourses:
    def _post(self, client, **values):
        data = {
            "code": "endo4",
            "name_ar": "مداواة",
            "name_en": "Endodontics",
            "type": "clinical",
            "students_per_chair": "1",
            **values,
        }
        return client.post(reverse("admin:academics_course_add"), data)

    def test_create_a_course_through_the_service(self, dashboard, world):
        client = dashboard("super_admin")

        response = self._post(
            client, department_id=world["department"].pk, term_id=world["term"].pk
        )

        assert response.status_code == 302
        course = Course.objects.get()
        assert (course.code, course.term, course.department) == (
            "ENDO4",
            world["term"],
            world["department"],
        )
        assert AuditLog.objects.filter(model="academics.Course", action="create").exists()

    def test_a_service_error_shows_on_its_field(self, dashboard, world):
        _course(world)
        client = dashboard("super_admin")

        response = self._post(
            client, department_id=world["department"].pk, term_id=world["term"].pk
        )

        assert response.status_code == 200
        assert response.context["adminform"].form.errors["code"]
        assert Course.objects.count() == 1

    def test_us02_add_clinic_requirements_and_steps_on_the_course_page(self, dashboard, world):
        course = _course(world)
        client = dashboard("super_admin")
        url = reverse("admin:academics_course_change", args=[course.pk])
        page = client.get(url)
        assert page.status_code == 200
        data = {
            "code": "ENDO4",
            "name_ar": "لبية",
            "name_en": "Endo",
            "type": "clinical",
            "department_id": world["department"].pk,
            "term_id": world["term"].pk,
            "students_per_chair": "1",
        }
        filled = {CourseClinic, CaseRequirement, StepTemplate}  # no supervisor row
        for formset in page.context["inline_admin_formsets"]:
            prefix = formset.formset.prefix
            data |= {
                f"{prefix}-TOTAL_FORMS": "1" if formset.formset.model in filled else "0",
                f"{prefix}-INITIAL_FORMS": "0",
                f"{prefix}-MIN_NUM_FORMS": "0",
                f"{prefix}-MAX_NUM_FORMS": "1000",
            }
        prefixes = {
            f.formset.model: f.formset.prefix for f in page.context["inline_admin_formsets"]
        }
        data |= {
            f"{prefixes[CourseClinic]}-0-clinic_id": world["clinic"].pk,
            f"{prefixes[CourseClinic]}-0-active": "on",
            f"{prefixes[CaseRequirement]}-0-case_type_id": world["case_type"].pk,
            f"{prefixes[CaseRequirement]}-0-required_count": "2",
            f"{prefixes[CaseRequirement]}-0-active": "on",
            f"{prefixes[StepTemplate]}-0-order": "1",
            f"{prefixes[StepTemplate]}-0-name_ar": "صورة شعاعية",
            f"{prefixes[StepTemplate]}-0-name_en": "X-ray",
            f"{prefixes[StepTemplate]}-0-grading_scheme": world["scheme"].pk,
            f"{prefixes[StepTemplate]}-0-xray_required": "on",
            f"{prefixes[StepTemplate]}-0-active": "on",
        }

        response = client.post(url, data)

        assert response.status_code == 302, response.context and [
            f.formset.errors for f in response.context["inline_admin_formsets"]
        ]
        assert list(course.course_clinics.values_list("clinic_id", flat=True)) == [
            world["clinic"].pk
        ]
        assert course.case_requirements.get().required_count == 2
        assert course.step_templates.get().xray_required

    def test_a_new_course_has_no_inlines_until_saved(self, dashboard, world):
        page = dashboard("super_admin").get(reverse("admin:academics_course_add"))

        assert page.context["inline_admin_formsets"] == []

    def test_deactivate_a_course_from_the_list(self, dashboard, world):
        course = _course(world)

        dashboard("super_admin").post(
            reverse("admin:academics_course_changelist"),
            {"action": "deactivate_selected", "_selected_action": [course.pk]},
        )

        assert not Course.all_objects.get(pk=course.pk).is_active


def _xlsx(header, *rows) -> SimpleUploadedFile:
    workbook = Workbook()
    sheet = workbook.active
    sheet.append(header)
    for row in rows:
        sheet.append(row)
    output = BytesIO()
    workbook.save(output)
    return SimpleUploadedFile("import.xlsx", output.getvalue())


STUDENT_HEADER = [
    "University ID",
    "Full name (Arabic)",
    "Full name (English)",
    "Mobile",
    "Study year",
]
ENROLLMENT_HEADER = ["الرقم الجامعي", "رمز المقرر", "الفصل"]


class TestImport:
    url = "admin:academics_enrollment_import"

    @pytest.fixture(autouse=True)
    def _worker(self, django_capture_on_commit_callbacks):
        self.commit = django_capture_on_commit_callbacks

    def _import(self, client, kind, file):
        """Upload; for students the worker's jobs run and the import's page is returned."""
        with self.commit(execute=True):
            response = client.post(reverse(self.url), {"kind": kind, "file": file})
        return client.get(response["Location"]) if response.status_code == 302 else response

    def test_us03_200_rows_import_in_under_a_minute(self, dashboard, world):
        _course(world)
        client = dashboard("super_admin")
        students = [[f"2024{n:03}", f"طالب {n}", f"Student {n}", "0999", 4] for n in range(200)]
        enrollments = [[f"2024{n:03}", "endo4", "2026-2027 Fall"] for n in range(200)]
        started = time.monotonic()

        first = self._import(client, "students", _xlsx(STUDENT_HEADER, *students))
        second = self._import(client, "enrollments", _xlsx(ENROLLMENT_HEADER, *enrollments))

        assert time.monotonic() - started < 60
        assert first.status_code == second.status_code == 200
        assert len(first.context["report"].new_accounts) == 200
        assert "no-cache" in first["Cache-Control"] or "no-store" in first["Cache-Control"]
        assert Enrollment.objects.count() == 200
        student = User.objects.get(username="2024007")
        assert (student.university_id, student.study_year, student.must_change_password) == (
            "2024007",
            4,
            True,
        )

    def test_us03_rejected_rows_are_listed_with_the_reason(self, dashboard, world):
        _course(world)
        client = dashboard("super_admin")
        self._import(client, "students", _xlsx(STUDENT_HEADER, ["2024001", "سارة"]))

        response = self._import(
            client,
            "enrollments",
            _xlsx(
                ENROLLMENT_HEADER,
                ["2024001", "ENDO4", ""],
                ["", "ENDO4", ""],
                ["2024001", "NOPE", ""],
            ),
        )

        reasons = {row.row_number: reason for row, reason in response.context["rejected"]}
        assert set(reasons) == {3, 4}
        assert "university ID is missing" in reasons[3]
        assert "No active course has this code" in reasons[4]
        assert Enrollment.objects.count() == 1

    def test_us03_importing_the_same_file_again_creates_no_duplicates(self, dashboard, world):
        _course(world)
        client = dashboard("super_admin")
        students = _xlsx(STUDENT_HEADER, ["2024001", "سارة"], ["2024002", "سليم"])
        enrollments = [["2024001", "ENDO4", ""], ["2024002", "ENDO4", ""]]
        self._import(client, "students", students)
        self._import(client, "enrollments", _xlsx(ENROLLMENT_HEADER, *enrollments))
        students.seek(0)

        again = self._import(client, "students", students)
        self._import(client, "enrollments", _xlsx(ENROLLMENT_HEADER, *enrollments))

        assert again.context["report"].new_accounts == ()
        assert again.context["report"].count(ImportOutcome.UNCHANGED) == 2
        assert User.objects.filter(university_id__startswith="2024").count() == 2
        assert Enrollment.objects.count() == 2

    def test_a_file_without_the_columns(self, dashboard, world):
        response = self._import(dashboard("super_admin"), "students", _xlsx(["Name"], ["x"]))

        assert "University ID" in str(response.context["form"].errors["file"])

    def test_not_an_excel_file(self, dashboard, world):
        file = SimpleUploadedFile("students.xlsx", b"not a workbook")

        response = self._import(dashboard("super_admin"), "students", file)

        assert response.context["form"].errors["file"]

    @pytest.mark.parametrize(
        ("kind", "first"), [("students", "University ID"), ("enrollments", "Course code")]
    )
    def test_template_download(self, dashboard, world, kind, first):
        response = dashboard("super_admin").get(
            reverse("admin:academics_enrollment_import_template", args=[kind])
        )

        sheet = load_workbook(BytesIO(response.content)).active
        assert response.status_code == 200
        assert first in [cell.value for cell in sheet[1]]

    def test_template_download_refused_to_other_roles(self, dashboard, world):
        response = dashboard("management").get(
            reverse("admin:academics_enrollment_import_template", args=["students"])
        )

        assert response.status_code == 403

    def test_the_upload_answers_before_the_students_are_imported(self, dashboard, world):
        client = dashboard("super_admin")
        file = _xlsx(STUDENT_HEADER, ["2024001", "سارة"])

        response = client.post(reverse(self.url), {"kind": "students", "file": file}, follow=True)

        assert response.context["item"].is_running
        assert b'http-equiv="refresh"' in response.content
        assert not User.objects.filter(username="2024001").exists()
        assert "A student import is running" in client.get(reverse(self.url)).content.decode()
        again = client.post(
            reverse(self.url),
            {"kind": "students", "file": _xlsx(STUDENT_HEADER, ["2024002", "سليم"])},
        )
        assert "still running" in str(again.context["form"].errors)

    def test_the_passwords_stay_until_they_are_confirmed(self, dashboard, world):
        client = dashboard("super_admin")
        page = self._import(client, "students", _xlsx(STUDENT_HEADER, ["2024001", "سارة"]))
        url = page.request["PATH_INFO"]
        [row] = page.context["report"].new_accounts
        assert User.objects.get(username="2024001").check_password(row.temporary_password)

        assert row.temporary_password in client.get(url).content.decode()
        assert url in client.get(reverse(self.url)).content.decode()

        closed = client.post(url, {"action": "close"}, follow=True).content.decode()
        assert row.temporary_password not in closed
        assert url not in client.get(reverse(self.url)).content.decode()

    def test_a_stuck_import_can_be_continued(self, dashboard, world):
        client = dashboard("super_admin")
        file = _xlsx(STUDENT_HEADER, ["2024001", "سارة"])
        client.post(reverse(self.url), {"kind": "students", "file": file})
        item = StudentImport.objects.get()
        StudentImport.objects.update(updated_at=item.updated_at - timedelta(minutes=5))
        url = reverse("admin:academics_enrollment_student_import", args=[item.pk])
        assert "Continue the import" in client.get(url).content.decode()

        with self.commit(execute=True):
            waiting = client.post(url, {"action": "continue"}, follow=True)
        page = client.get(url)

        assert "Continue the import" not in waiting.content.decode()
        assert len(page.context["report"].new_accounts) == 1

    @pytest.mark.parametrize("role", ["management", "reception", "supervisor"])
    def test_an_import_page_is_the_administrators_alone(self, dashboard, world, role):
        self._import(
            dashboard("super_admin"), "students", _xlsx(STUDENT_HEADER, ["2024001", "سارة"])
        )
        url = reverse(
            "admin:academics_enrollment_student_import", args=[StudentImport.objects.get().pk]
        )

        client = dashboard(role)
        assert client.get(url).status_code == 403
        assert client.post(url, {"action": "close"}).status_code == 403
        assert StudentImport.objects.get().password_key

    def test_an_unknown_import(self, dashboard, world):
        url = reverse("admin:academics_enrollment_student_import", args=[999])
        client = dashboard("super_admin")

        assert client.get(url).status_code == 404
        assert client.post(url, {"action": "close"}).status_code == 404
