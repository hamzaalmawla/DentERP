"""The student import as a background job (US-03): the services with in-memory ports, then the
repository and the job against PostgreSQL."""

from datetime import timedelta

import pytest

from apps.academics import container
from apps.academics.application.dtos import ImportOutcome, SheetRow, StudentImportStatus
from apps.academics.application.services import STUDENT_IMPORT_BATCH
from apps.academics.domain.errors import ImportRunningError, InvalidValueError
from apps.academics.models import StudentImport
from apps.accounts.models import User
from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.core.infrastructure.request_context import acting_as

from .helpers import ADMIN, NOT_ADMINS

ROWS = STUDENT_IMPORT_BATCH * 2 + 5


def _sheet(count=ROWS, first=0) -> list[SheetRow]:
    return [
        SheetRow(n + 2, {"university_id": float(2022000 + n), "full_name_ar": f"طالب {n}"})
        for n in range(first, first + count)
    ]


def _run_all(fakes) -> None:
    """What the worker does: take jobs until none is left."""
    while fakes.queue.jobs:
        import_id, actor = fakes.queue.jobs.pop(0)
        fakes.run_student_import_batch().execute(import_id, actor)


class TestStart:
    def test_saves_the_rows_and_leaves_the_work_to_the_worker(self, fakes):
        users = len(fakes.accounts.users)

        import_id = fakes.start_student_import().execute(ADMIN, _sheet())

        assert fakes.queue.jobs == [(import_id, ADMIN)]
        assert len(fakes.accounts.users) == users
        view = fakes.get_student_import().execute(ADMIN, import_id)
        assert (view.status, view.done, view.total) == (StudentImportStatus.RUNNING, 0, ROWS)
        assert fakes.audit.actions() == ["create"]

    def test_a_second_import_is_refused_while_one_is_running(self, fakes):
        fakes.start_student_import().execute(ADMIN, _sheet())

        with pytest.raises(ImportRunningError):
            fakes.start_student_import().execute(ADMIN, _sheet())
        assert len(fakes.queue.jobs) == 1

    def test_a_file_with_no_rows(self, fakes):
        with pytest.raises(InvalidValueError) as error:
            fakes.start_student_import().execute(ADMIN, [])
        assert error.value.code == "import_empty"

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
    def test_only_the_administrator(self, fakes, actor):
        with pytest.raises(AccessDeniedError):
            fakes.start_student_import().execute(actor, _sheet())


class TestRun:
    def test_us03_every_new_student_and_their_password(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())

        _run_all(fakes)

        view = fakes.get_student_import().execute(ADMIN, import_id)
        assert (view.status, view.done) == (StudentImportStatus.DONE, ROWS)
        assert view.report.count(ImportOutcome.CREATED) == ROWS
        assert [r.row_number for r in view.report.rows] == list(range(2, ROWS + 2))
        assert len({r.temporary_password for r in view.report.new_accounts}) == ROWS

    def test_one_job_imports_one_batch_and_asks_for_the_next(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())
        fakes.queue.jobs.clear()

        fakes.run_student_import_batch().execute(import_id, ADMIN)

        view = fakes.get_student_import().execute(ADMIN, import_id)
        assert (view.status, view.done) == (StudentImportStatus.RUNNING, STUDENT_IMPORT_BATCH)
        assert fakes.queue.jobs == [(import_id, ADMIN)]

    def test_refused_rows_keep_their_reason(self, fakes):
        rows = [*_sheet(1), SheetRow(3, {"university_id": "", "full_name_ar": "بلا رقم"})]
        import_id = fakes.start_student_import().execute(ADMIN, rows)

        _run_all(fakes)

        view = fakes.get_student_import().execute(ADMIN, import_id)
        [rejected] = view.report.rejected
        assert (rejected.row_number, rejected.error_code) == (3, "university_id_required")
        assert len(view.report.new_accounts) == 1

    def test_a_job_that_arrives_after_the_end_does_nothing(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet(3))
        _run_all(fakes)
        users = len(fakes.accounts.users)

        fakes.run_student_import_batch().execute(import_id, ADMIN)
        fakes.run_student_import_batch().execute(999, ADMIN)

        assert len(fakes.accounts.users) == users
        assert fakes.queue.jobs == []

    def test_an_unexpected_error_stops_the_import_and_keeps_what_was_done(self, fakes, monkeypatch):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())
        fakes.run_student_import_batch().execute(import_id, ADMIN)

        def broken(*args, **kwargs):
            raise RuntimeError("the database went away")

        monkeypatch.setattr(fakes.accounts, "import_students", broken)
        with pytest.raises(RuntimeError):  # still raised, so it is logged and reported
            fakes.run_student_import_batch().execute(import_id, ADMIN)

        view = fakes.get_student_import().execute(ADMIN, import_id)
        assert (view.status, view.done) == (StudentImportStatus.FAILED, STUDENT_IMPORT_BATCH)
        assert len(view.report.new_accounts) == STUDENT_IMPORT_BATCH
        # The same file can be imported again.
        fakes.start_student_import().execute(ADMIN, _sheet())


class TestContinue:
    def test_an_import_that_stopped_goes_on(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())
        fakes.run_student_import_batch().execute(import_id, ADMIN)
        fakes.queue.jobs.clear()  # the worker died: its job is gone
        fakes.clock.advance(minutes=3)
        assert fakes.get_student_import().execute(ADMIN, import_id).is_stuck

        fakes.continue_student_import().execute(ADMIN, import_id)
        _run_all(fakes)

        view = fakes.get_student_import().execute(ADMIN, import_id)
        assert view.status == StudentImportStatus.DONE
        assert len(view.report.new_accounts) == ROWS
        assert not view.is_stuck

    def test_its_page_shows_it_working_again_at_once(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())
        fakes.queue.jobs.clear()
        fakes.clock.advance(minutes=3)

        fakes.continue_student_import().execute(ADMIN, import_id)
        fakes.continue_student_import().execute(ADMIN, import_id)  # a second click

        assert not fakes.get_student_import().execute(ADMIN, import_id).is_stuck
        assert len(fakes.queue.jobs) == 1

    def test_not_while_it_is_working(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())

        fakes.continue_student_import().execute(ADMIN, import_id)

        assert len(fakes.queue.jobs) == 1

    def test_a_finished_import(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet(1))
        _run_all(fakes)
        fakes.clock.advance(minutes=3)

        fakes.continue_student_import().execute(ADMIN, import_id)

        assert fakes.queue.jobs == []

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
    def test_only_the_administrator(self, fakes, actor):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())
        with pytest.raises(AccessDeniedError):
            fakes.continue_student_import().execute(actor, import_id)


class TestPasswords:
    @pytest.fixture
    def finished(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet(2))
        _run_all(fakes)
        return import_id

    def test_can_be_shown_again_until_confirmed(self, fakes, finished):
        first = fakes.get_student_import().execute(ADMIN, finished)
        again = fakes.get_student_import().execute(ADMIN, finished)
        assert first.report.new_accounts == again.report.new_accounts
        assert [i.id for i in fakes.open_student_imports().execute(ADMIN)] == [finished]

        fakes.close_student_import().execute(ADMIN, finished)

        closed = fakes.get_student_import().execute(ADMIN, finished)
        assert not closed.has_passwords
        assert all(row.temporary_password is None for row in closed.report.rows)
        assert closed.report.count(ImportOutcome.CREATED) == 2
        assert fakes.open_student_imports().execute(ADMIN) == ()

    def test_nothing_to_confirm_when_no_student_was_new(self, fakes, finished):
        fakes.close_student_import().execute(ADMIN, finished)

        fakes.start_student_import().execute(ADMIN, _sheet(2))
        _run_all(fakes)

        assert fakes.open_student_imports().execute(ADMIN) == ()

    def test_a_running_import_cannot_be_closed(self, fakes):
        import_id = fakes.start_student_import().execute(ADMIN, _sheet())

        with pytest.raises(ImportRunningError):
            fakes.close_student_import().execute(ADMIN, import_id)

    def test_are_forgotten_after_24_hours(self, fakes, finished):
        fakes.clock.advance(hours=23)
        assert fakes.forget_import_passwords().execute() == 0

        fakes.clock.advance(hours=2)
        assert fakes.forget_import_passwords().execute() == 1

        assert not fakes.get_student_import().execute(ADMIN, finished).has_passwords

    def test_a_running_import_keeps_its_key(self, fakes):
        fakes.start_student_import().execute(ADMIN, _sheet())
        fakes.clock.advance(hours=25)

        assert fakes.forget_import_passwords().execute() == 0

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
    def test_only_the_administrator(self, fakes, finished, actor):
        for service in (fakes.get_student_import(), fakes.close_student_import()):
            with pytest.raises(AccessDeniedError):
                service.execute(actor, finished)
        with pytest.raises(AccessDeniedError):
            fakes.open_student_imports().execute(actor)

    def test_an_unknown_import(self, fakes):
        for service in (
            fakes.get_student_import(),
            fakes.close_student_import(),
            fakes.continue_student_import(),
        ):
            with pytest.raises(NotFoundError):
                service.execute(ADMIN, 999)


@pytest.mark.django_db
class TestAgainstPostgres:
    @pytest.fixture
    def admin(self, make_user):
        return Actor(make_user("admin", "super_admin").pk, "super_admin")

    def test_every_password_logs_its_student_in(self, admin, django_capture_on_commit_callbacks):
        with acting_as(admin.user_id), django_capture_on_commit_callbacks(execute=True):
            import_id = container.start_student_import().execute(admin, _sheet())

        view = container.get_student_import().execute(admin, import_id)
        assert (view.status, len(view.report.new_accounts)) == (StudentImportStatus.DONE, ROWS)
        for row in view.report.new_accounts:
            user = User.objects.get(username=row.username)
            assert user.check_password(row.temporary_password)
            assert (user.must_change_password, user.created_by_id) == (True, admin.user_id)

    def test_no_password_and_no_waiting_row_is_stored(
        self, admin, django_capture_on_commit_callbacks
    ):
        with acting_as(admin.user_id), django_capture_on_commit_callbacks(execute=True):
            import_id = container.start_student_import().execute(admin, _sheet(3))

        stored = StudentImport.objects.get(pk=import_id)
        view = container.get_student_import().execute(admin, import_id)
        for row in view.report.new_accounts:
            assert row.temporary_password not in str(stored.results)
        assert stored.waiting == []

        container.close_student_import().execute(admin, import_id)
        stored.refresh_from_db()
        assert stored.password_key == ""

    def test_a_batch_that_breaks_leaves_nothing_behind(self, admin, monkeypatch):
        import_id = container.start_student_import().execute(admin, _sheet(5))
        from apps.academics.infrastructure.repositories import OrmStudentImportRepository

        def broken(*args, **kwargs):
            raise RuntimeError("stopped before the progress was saved")

        monkeypatch.setattr(OrmStudentImportRepository, "save_batch", broken)
        with pytest.raises(RuntimeError):
            container.run_student_import_batch().execute(import_id, admin)

        assert not User.objects.filter(university_id__startswith="2022").exists()
        view = container.get_student_import().execute(admin, import_id)
        assert (view.status, view.done) == (StudentImportStatus.FAILED, 0)

    def test_one_running_import_at_a_time(self, admin):
        container.start_student_import().execute(admin, _sheet(1))

        with pytest.raises(ImportRunningError):
            container.start_student_import().execute(admin, _sheet(1))
        assert StudentImport.objects.count() == 1

    def test_the_clean_up_is_scheduled(self, settings):
        job = settings.CELERY_BEAT_SCHEDULE["academics.forget_import_passwords"]
        assert (job["task"], job["schedule"]) == ("academics.forget_import_passwords", 3600.0)

    def test_the_clean_up_task(self, admin, django_capture_on_commit_callbacks):
        from apps.academics.tasks import forget_import_passwords

        with acting_as(admin.user_id), django_capture_on_commit_callbacks(execute=True):
            import_id = container.start_student_import().execute(admin, _sheet(1))
        assert forget_import_passwords() == 0
        old = StudentImport.objects.get(pk=import_id).created_at - timedelta(hours=25)
        StudentImport.objects.filter(pk=import_id).update(created_at=old)

        assert forget_import_passwords() == 1
        assert StudentImport.objects.get(pk=import_id).password_key == ""
