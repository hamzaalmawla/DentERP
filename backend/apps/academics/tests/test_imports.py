"""ImportStudents and ImportEnrollments with in-memory ports (US-03, DB-03)."""

import time

import pytest

from apps.academics.application.dtos import ImportOutcome, SheetRow
from apps.academics.domain.records import Table
from apps.core.domain.errors import AccessDeniedError

from .helpers import ADMIN, NOT_ADMINS, OLD_TERM, STUDENT, course


def _students(*rows) -> list[SheetRow]:
    columns = ("university_id", "full_name_ar", "full_name_en", "mobile", "study_year")
    return [
        SheetRow(n, dict(zip(columns, row, strict=False))) for n, row in enumerate(rows, start=2)
    ]


def _enrollments(*rows) -> list[SheetRow]:
    columns = ("university_id", "course_code", "term")
    return [
        SheetRow(n, dict(zip(columns, row, strict=False))) for n, row in enumerate(rows, start=2)
    ]


class TestImportStudents:
    def test_us03_new_students_get_an_account_and_a_temporary_password(self, fakes):
        report = fakes.import_students().execute(
            ADMIN, _students((2022001.0, "سارة", "Sara", "0991", 3))
        )

        [row] = report.rows
        assert (row.outcome, row.key, row.username) == (ImportOutcome.CREATED, "2022001", "2022001")
        assert row.temporary_password
        assert report.new_accounts == (row,)
        student = fakes.accounts.find_by_university_id("2022001")
        assert (student.full_name_ar, student.study_year, "student" in student.roles) == (
            "سارة",
            3,
            True,
        )

    def test_us03_rows_with_a_missing_university_id_are_listed_with_the_reason(self, fakes):
        report = fakes.import_students().execute(
            ADMIN, _students(("", "بلا رقم"), ("2022002", "سليم"), ("2022003", "ثالث", "", "", "x"))
        )

        rejected = {row.row_number: row.error_code for row in report.rejected}
        assert rejected == {2: "university_id_required", 4: "study_year_invalid"}
        assert report.count(ImportOutcome.CREATED) == 1

    def test_us03_importing_the_same_file_again_creates_no_duplicates(self, fakes):
        rows = _students(("2022001", "سارة"), ("2022002", "سليم"))
        fakes.import_students().execute(ADMIN, rows)
        users = len(fakes.accounts.users)

        again = fakes.import_students().execute(ADMIN, rows)

        assert [row.outcome for row in again.rows] == [ImportOutcome.UNCHANGED] * 2
        assert len(fakes.accounts.users) == users
        assert again.new_accounts == ()

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
    def test_only_the_administrator_imports(self, fakes, actor):
        with pytest.raises(AccessDeniedError):
            fakes.import_students().execute(actor, _students(("2022001", "سارة")))


class TestImportEnrollments:
    @pytest.fixture
    def endo(self, fakes):
        return fakes.save(Table.COURSE, **course(code="ENDO4"))

    def test_us03_enrolls_by_university_id_course_code_and_term(self, fakes, endo):
        report = fakes.import_enrollments().execute(
            ADMIN, _enrollments(("2021001", "endo4", "2026-2027 FALL"), ("2021002", "ENDO4", ""))
        )

        assert [row.outcome for row in report.rows] == [ImportOutcome.CREATED] * 2
        assert {e.student_id for e in fakes.facade().enrollments_of_course(endo)} == {STUDENT, 41}

    def test_us03_unknown_course_and_missing_university_id_are_rejected(self, fakes, endo):
        report = fakes.import_enrollments().execute(
            ADMIN,
            _enrollments(
                ("2021001", "ENDO9", ""),
                ("", "ENDO4", ""),
                ("9999999", "ENDO4", ""),
                ("2021001", "ENDO4", "Summer 1999"),
                ("2021001", "ENDO4", ""),
            ),
        )

        rejected = {
            row.row_number: (row.error_code, row.error_details["field"]) for row in report.rejected
        }
        assert rejected == {
            2: ("course_not_found", "course_code"),
            3: ("university_id_required", "university_id"),
            4: ("student_not_found", "university_id"),
            5: ("term_not_found", "term"),
        }
        assert report.count(ImportOutcome.CREATED) == 1
        assert all(row.error_message for row in report.rejected)

    def test_a_course_of_another_term(self, fakes):
        fakes.save(Table.COURSE, **course(code="OLD", term_id=OLD_TERM))

        report = fakes.import_enrollments().execute(
            ADMIN, _enrollments(("2021001", "OLD", ""), ("2021001", "OLD", "2025-2026 Spring"))
        )

        assert [row.outcome for row in report.rows] == [
            ImportOutcome.REJECTED,
            ImportOutcome.CREATED,
        ]

    def test_us03_importing_the_same_file_again_creates_no_duplicates(self, fakes, endo):
        rows = _enrollments(("2021001", "ENDO4", ""), ("2021002", "ENDO4", ""))
        fakes.import_enrollments().execute(ADMIN, rows)

        again = fakes.import_enrollments().execute(ADMIN, rows)

        assert [row.outcome for row in again.rows] == [ImportOutcome.UNCHANGED] * 2
        assert len(fakes.facade().enrollments_of_course(endo)) == 2

    def test_us03_200_rows(self, fakes, endo):
        students = _students(*((f"2023{n:03}", f"طالب {n}") for n in range(200)))
        enrollments = _enrollments(*((f"2023{n:03}", "ENDO4", "") for n in range(200)))
        started = time.monotonic()

        fakes.import_students().execute(ADMIN, students)
        report = fakes.import_enrollments().execute(ADMIN, enrollments)

        assert report.count(ImportOutcome.CREATED) == 200
        assert time.monotonic() - started < 60

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
    def test_only_the_administrator_imports(self, fakes, actor, endo):
        with pytest.raises(AccessDeniedError):
            fakes.import_enrollments().execute(actor, _enrollments(("2021001", "ENDO4", "")))
