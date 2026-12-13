"""SaveRecord and SetRecordActive with in-memory ports: the allowed path, each guard failure by
its code, and the role check (DB-04, DB-05, DB-07)."""

import pytest

from apps.academics.application.services import SaveRecordCommand, SetRecordActiveCommand
from apps.academics.domain.records import Table
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError

from .helpers import (
    ADMIN,
    ANTERIOR,
    DIAGNOSIS_CLINIC,
    ENDO_CLINIC,
    MOLAR,
    NOT_ADMINS,
    OLD_TERM,
    STUDENT,
    SUPERVISOR,
    TERM,
    course,
    numeric_scheme,
)


def _refused(fakes, table, record_id=None, **values) -> DomainError:
    with pytest.raises(DomainError) as error:
        fakes.save(table, record_id, **values)
    return error.value


@pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
def test_only_the_administrator_changes_courses(fakes, actor):
    with pytest.raises(AccessDeniedError):
        fakes.save_record().execute(actor, SaveRecordCommand(Table.COURSE, course()))
    with pytest.raises(AccessDeniedError):
        fakes.set_record_active().execute(actor, SetRecordActiveCommand(Table.COURSE, 1, False))

    assert fakes.audit.entries == []


class TestCourse:
    def test_create_writes_the_audit_log(self, fakes):
        course_id = fakes.save(Table.COURSE, **course())

        assert fakes.store.courses.get(course_id).code == "ENDO4"
        entry = fakes.audit.entries[-1]
        assert (entry.action, entry.model, entry.object_id) == (
            "create",
            "academics.Course",
            str(course_id),
        )

    def test_code_unique_per_term(self, fakes):
        fakes.save(Table.COURSE, **course())

        error = _refused(fakes, Table.COURSE, **course(code="ENDO4"))
        assert (error.code, error.details["field"]) == ("course_code_taken", "code")
        fakes.save(Table.COURSE, **course(term_id=OLD_TERM))  # another term is fine

    def test_code_stays_taken_by_a_deactivated_course(self, fakes):
        course_id = fakes.save(Table.COURSE, **course())
        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.COURSE, course_id, False)
        )

        assert _refused(fakes, Table.COURSE, **course()).code == "course_code_taken"

    @pytest.mark.parametrize(
        ("values", "code"),
        [
            ({"department_id": 999}, "department_not_found"),
            ({"term_id": 999}, "term_not_found"),
        ],
    )
    def test_references_must_exist(self, fakes, values, code):
        assert _refused(fakes, Table.COURSE, **course(**values)).code == code

    def test_the_term_never_changes(self, fakes):
        course_id = fakes.save(Table.COURSE, **course())

        fakes.save(Table.COURSE, course_id, **course(term_id=OLD_TERM, name_en="Endo"))

        stored = fakes.store.courses.get(course_id)
        assert (stored.term_id, stored.name_en) == (TERM, "Endo")

    def test_an_unchanged_save_writes_no_audit_entry(self, fakes):
        course_id = fakes.save(Table.COURSE, **course())
        entries = len(fakes.audit.entries)

        fakes.save(Table.COURSE, course_id, **course())

        assert len(fakes.audit.entries) == entries

    def test_a_deactivated_course_cannot_be_changed(self, fakes):
        course_id = fakes.save(Table.COURSE, **course())
        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.COURSE, course_id, False)
        )

        with pytest.raises(NotFoundError):
            fakes.save(Table.COURSE, course_id, **course())


class TestCourseRows:
    @pytest.fixture
    def course_id(self, fakes):
        return fakes.save(Table.COURSE, **course())

    def test_clinic_once_per_course(self, fakes, course_id):
        fakes.save(Table.COURSE_CLINIC, course_id=course_id, clinic_id=ENDO_CLINIC)

        error = _refused(fakes, Table.COURSE_CLINIC, course_id=course_id, clinic_id=ENDO_CLINIC)
        assert error.code == "course_clinic_taken"

    def test_clinic_must_exist(self, fakes, course_id):
        error = _refused(fakes, Table.COURSE_CLINIC, course_id=course_id, clinic_id=999)

        assert (error.code, error.details["field"]) == ("clinic_not_found", "clinic_id")

    def test_course_must_be_active(self, fakes, course_id):
        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.COURSE, course_id, False)
        )

        error = _refused(fakes, Table.COURSE_CLINIC, course_id=course_id, clinic_id=ENDO_CLINIC)
        assert error.code == "course_not_found"

    def test_requirement_once_per_case_type(self, fakes, course_id):
        fakes.save(
            Table.CASE_REQUIREMENT, course_id=course_id, case_type_id=ANTERIOR, required_count=2
        )

        error = _refused(
            fakes,
            Table.CASE_REQUIREMENT,
            course_id=course_id,
            case_type_id=ANTERIOR,
            required_count=3,
        )
        assert error.code == "case_requirement_taken"

    def test_requirement_case_type_must_exist(self, fakes, course_id):
        error = _refused(
            fakes, Table.CASE_REQUIREMENT, course_id=course_id, case_type_id=999, required_count=1
        )
        assert error.code == "case_type_not_found"

    def test_a_row_stays_in_its_course(self, fakes, course_id):
        other = fakes.save(Table.COURSE, **course(code="DIAG"))
        row = fakes.save(Table.COURSE_CLINIC, course_id=course_id, clinic_id=ENDO_CLINIC)

        fakes.save(Table.COURSE_CLINIC, row, course_id=other, clinic_id=DIAGNOSIS_CLINIC)

        assert fakes.store.records.get(Table.COURSE_CLINIC, row).values["course_id"] == course_id


class TestStepTemplates:
    @pytest.fixture
    def ids(self, fakes):
        return {
            "course": fakes.save(Table.COURSE, **course()),
            "scheme": fakes.save(Table.GRADING_SCHEME, **numeric_scheme()),
        }

    def _step(self, fakes, ids, order, case_type=None, record_id=None):
        return fakes.save(
            Table.STEP_TEMPLATE,
            record_id,
            course_id=ids["course"],
            case_type_id=case_type,
            order=order,
            name_ar="خطوة",
            name_en="Step",
            grading_scheme_id=ids["scheme"],
        )

    def test_a_number_is_used_once_for_every_case_type(self, fakes, ids):
        self._step(fakes, ids, 1)

        with pytest.raises(DomainError) as error:
            self._step(fakes, ids, 1, ANTERIOR)
        assert (error.value.code, error.value.details["field"]) == ("step_order_taken", "order")

    def test_case_type_steps_may_share_a_number(self, fakes, ids):
        self._step(fakes, ids, 2, ANTERIOR)
        self._step(fakes, ids, 2, MOLAR)

        with pytest.raises(DomainError) as error:
            self._step(fakes, ids, 2)  # a course-wide step 2 would clash with both
        assert error.value.code == "step_order_taken"

    def test_changing_a_step_keeps_its_own_number(self, fakes, ids):
        step = self._step(fakes, ids, 3)

        self._step(fakes, ids, 3, record_id=step)

    def test_scheme_must_be_active(self, fakes, ids):
        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.GRADING_SCHEME, ids["scheme"], False)
        )

        with pytest.raises(DomainError) as error:
            self._step(fakes, ids, 1)
        assert error.value.code == "grading_scheme_not_found"


class TestEnrollment:
    @pytest.fixture
    def course_id(self, fakes):
        return fakes.save(Table.COURSE, **course(term_id=OLD_TERM))

    def test_the_term_is_the_course_term(self, fakes, course_id):
        enrollment = fakes.save(Table.ENROLLMENT, student_id=STUDENT, course_id=course_id)

        assert fakes.store.enrollments.get(enrollment).term_id == OLD_TERM

    def test_once_per_student_course_and_term(self, fakes, course_id):
        fakes.save(Table.ENROLLMENT, student_id=STUDENT, course_id=course_id)

        error = _refused(fakes, Table.ENROLLMENT, student_id=STUDENT, course_id=course_id)
        assert error.code == "enrollment_taken"

    @pytest.mark.parametrize("user_id", [SUPERVISOR, 999])
    def test_only_a_student_is_enrolled(self, fakes, course_id, user_id):
        error = _refused(fakes, Table.ENROLLMENT, student_id=user_id, course_id=course_id)

        assert (error.code, error.details["field"]) == ("student_not_found", "student_id")

    def test_unknown_course(self, fakes):
        assert _refused(fakes, Table.ENROLLMENT, student_id=STUDENT, course_id=999).code == (
            "course_not_found"
        )


class TestSupervisorScope:
    def test_only_a_supervisor(self, fakes):
        error = _refused(
            fakes, Table.SUPERVISOR_SCOPE, supervisor_id=STUDENT, clinic_id=ENDO_CLINIC
        )

        assert error.code == "supervisor_not_found"

    def test_once_per_course_and_clinic(self, fakes):
        fakes.save(Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, clinic_id=ENDO_CLINIC)

        error = _refused(
            fakes, Table.SUPERVISOR_SCOPE, supervisor_id=SUPERVISOR, clinic_id=ENDO_CLINIC
        )
        assert error.code == "supervisor_scope_taken"


class TestSetRecordActive:
    def test_deactivate_then_activate(self, fakes):
        course_id = fakes.save(Table.COURSE, **course())
        service = fakes.set_record_active()

        service.execute(ADMIN, SetRecordActiveCommand(Table.COURSE, course_id, False))
        assert fakes.store.courses.get(course_id) is None
        service.execute(ADMIN, SetRecordActiveCommand(Table.COURSE, course_id, True))

        assert fakes.store.courses.get(course_id) is not None
        assert [e.action for e in fakes.audit.entries[-2:]] == ["deactivate", "activate"]

    def test_no_change_writes_nothing(self, fakes):
        course_id = fakes.save(Table.COURSE, **course())
        entries = len(fakes.audit.entries)

        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.COURSE, course_id, True)
        )

        assert len(fakes.audit.entries) == entries

    def test_missing_record(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.set_record_active().execute(
                ADMIN, SetRecordActiveCommand(Table.COURSE, 99, False)
            )


class TestLookupsVersion:
    """P1.15: grading schemes are in GET /lookups/, so a change to one changes the lookups
    version (through setup); other academic records are not in the lookups."""

    def test_creating_a_scheme_bumps_the_version(self, fakes):
        version = fakes.setup.lookups_version

        fakes.save(Table.GRADING_SCHEME, **numeric_scheme())

        assert fakes.setup.lookups_version == version + 1

    def test_changing_a_scheme_bumps_the_version(self, fakes):
        scheme_id = fakes.save(Table.GRADING_SCHEME, **numeric_scheme())
        version = fakes.setup.lookups_version

        fakes.save(Table.GRADING_SCHEME, scheme_id, **numeric_scheme(max_value="20"))

        assert fakes.setup.lookups_version == version + 1

    def test_an_unchanged_save_keeps_the_version(self, fakes):
        scheme_id = fakes.save(Table.GRADING_SCHEME, **numeric_scheme())
        version = fakes.setup.lookups_version

        fakes.save(Table.GRADING_SCHEME, scheme_id, **numeric_scheme())

        assert fakes.setup.lookups_version == version

    def test_deactivating_and_activating_a_scheme_bump_the_version(self, fakes):
        scheme_id = fakes.save(Table.GRADING_SCHEME, **numeric_scheme())
        service = fakes.set_record_active()
        version = fakes.setup.lookups_version

        service.execute(ADMIN, SetRecordActiveCommand(Table.GRADING_SCHEME, scheme_id, False))
        service.execute(ADMIN, SetRecordActiveCommand(Table.GRADING_SCHEME, scheme_id, False))
        assert fakes.setup.lookups_version == version + 1
        service.execute(ADMIN, SetRecordActiveCommand(Table.GRADING_SCHEME, scheme_id, True))

        assert fakes.setup.lookups_version == version + 2

    def test_other_records_keep_the_version(self, fakes):
        version = fakes.setup.lookups_version

        course_id = fakes.save(Table.COURSE, **course())
        fakes.save(Table.COURSE, course_id, **course(name_en="Endodontics 2"))
        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.COURSE, course_id, False)
        )

        assert fakes.setup.lookups_version == version

    def test_a_refused_save_keeps_the_version(self, fakes):
        version = fakes.setup.lookups_version

        _refused(fakes, Table.GRADING_SCHEME, **numeric_scheme(min_value="10", max_value="5"))

        assert fakes.setup.lookups_version == version
