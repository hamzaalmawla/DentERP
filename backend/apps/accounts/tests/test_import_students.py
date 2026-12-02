"""ImportStudents (DB-03, US-03) with in-memory ports, and AccountsFacadeService over the
database (P1.2, docs/contracts.md)."""

import pytest

from apps.accounts import container
from apps.accounts.application.dtos import ImportOutcome, StudentRow
from apps.accounts.application.services import ImportStudents
from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, NotFoundError

ADMIN = Actor(1, "super_admin")


@pytest.fixture
def service(fakes):
    fakes.accounts.add("admin", roles=("super_admin",))  # id 1
    return ImportStudents(fakes.accounts, fakes.hasher, fakes.passwords, fakes.audit, fakes.uow)


def _row(university_id="2021001", name="سارة", **values) -> StudentRow:
    return StudentRow(university_id=university_id, full_name_ar=name, **values)


class TestImportStudents:
    def test_a_new_student_logs_in_with_the_university_id(self, fakes, service):
        [result] = service.execute(ADMIN, [_row(" 2021001 ", full_name_en="Sara", study_year=2)])

        assert (result.outcome, result.username, result.temporary_password) == (
            ImportOutcome.CREATED,
            "2021001",
            "Temp-Pass-4821",
        )
        account = fakes.accounts.stored(result.user_id)
        assert (account.username, account.university_id, account.must_change_password) == (
            "2021001",
            "2021001",
            True,
        )
        assert account.password_hash == "hashed:Temp-Pass-4821"
        assert fakes.accounts.roles_of(result.user_id) == {"student"}
        assert fakes.accounts.details_of(result.user_id).study_year == 2
        assert fakes.audit.actions()[-1] == "create"

    def test_us03_the_same_rows_again_create_nothing(self, fakes, service):
        rows = [_row(), _row("2021002", "سليم")]
        service.execute(ADMIN, rows)
        users = len(fakes.accounts.users)

        results = service.execute(ADMIN, rows)

        assert [r.outcome for r in results] == [ImportOutcome.UNCHANGED] * 2
        assert all(r.temporary_password is None for r in results)
        assert len(fakes.accounts.users) == users

    def test_a_changed_row_updates_the_student_and_keeps_what_is_left_empty(self, fakes, service):
        [created] = service.execute(ADMIN, [_row(phone="0991", study_year=2)])

        [result] = service.execute(ADMIN, [_row(name="سارة أحمد", study_year=3)])

        details = fakes.accounts.details_of(created.user_id)
        assert result.outcome == ImportOutcome.UPDATED
        assert (details.full_name_ar, details.phone, details.study_year) == ("سارة أحمد", "0991", 3)

    def test_a_row_twice_in_one_file(self, fakes, service):
        results = service.execute(ADMIN, [_row(), _row()])

        assert [r.outcome for r in results] == [ImportOutcome.CREATED, ImportOutcome.UNCHANGED]

    @pytest.mark.parametrize(
        ("row", "code"),
        [
            (_row(""), "university_id_required"),
            (_row(name=" "), "full_name_required"),
            (_row("20 21"), "username_invalid"),
            (_row(study_year=9), "study_year_invalid"),
        ],
    )
    def test_us03_a_refused_row_has_its_reason_and_the_others_are_saved(
        self, fakes, service, row, code
    ):
        results = service.execute(ADMIN, [row, _row("2021009")])

        assert (results[0].outcome, results[0].error_code) == (ImportOutcome.REJECTED, code)
        assert results[0].error_message
        assert results[1].outcome == ImportOutcome.CREATED

    def test_not_a_student(self, fakes, service):
        fakes.accounts.add("dr.sami", roles=("supervisor",), university_id="2021001")

        [result] = service.execute(ADMIN, [_row()])

        assert (result.outcome, result.error_code) == (ImportOutcome.REJECTED, "not_a_student")

    def test_a_deactivated_student(self, fakes, service):
        fakes.accounts.add("2021001", university_id="2021001", is_active=False)

        [result] = service.execute(ADMIN, [_row()])

        assert result.error_code == "user_deactivated"

    def test_the_username_is_taken_by_another_user(self, fakes, service):
        fakes.accounts.add("2021001", roles=("technician",))

        [result] = service.execute(ADMIN, [_row()])

        assert result.error_code == "username_taken"

    @pytest.mark.parametrize("role", ["management", "reception", "supervisor", "student"])
    def test_only_the_administrator_imports(self, fakes, service, role):
        with pytest.raises(AccessDeniedError):
            service.execute(Actor(1, role), [_row()])


@pytest.mark.django_db
class TestAccountsFacade:
    def test_reads_active_users_with_their_roles(self, make_user):
        student = make_user("2021001", "student", university_id="2021001", study_year=3)
        supervisor = make_user("dr.sami", "supervisor", "student")
        gone = make_user("gone", "supervisor")
        gone.deactivate()
        accounts = container.facade()

        summary = accounts.get_user(student.pk)
        assert (summary.university_id, summary.roles, summary.study_year) == (
            "2021001",
            {"student"},
            3,
        )
        assert accounts.has_role(supervisor.pk, "supervisor")
        assert not accounts.has_role(student.pk, "supervisor")
        assert not accounts.has_role(gone.pk, "supervisor")
        assert [u.id for u in accounts.users_with_role("supervisor")] == [supervisor.pk]
        assert accounts.find_by_university_id(" 2021001 ").id == student.pk
        assert accounts.find_by_university_id("") is None
        with pytest.raises(NotFoundError):
            accounts.get_user(gone.pk)

    def test_import_students_through_the_facade(self, make_user):
        admin = make_user("admin", "super_admin")

        [result] = container.facade().import_students(
            Actor(admin.pk, "super_admin"), [StudentRow("2021001", "سارة", study_year=1)]
        )

        assert result.outcome == ImportOutcome.CREATED
        assert container.facade().find_by_university_id("2021001").study_year == 1
