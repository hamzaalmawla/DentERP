"""The academics module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never academics' models or repositories. Every function takes and
returns ids and DTOs. A missing or inactive row raises ``NotFoundError`` (404 ``not_found``).
``term_id=None`` means the current term (``SetupFacade.current_term``).
"""

from collections.abc import Mapping, Sequence
from decimal import Decimal
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.academics.domain.grading import check_grade
from apps.core.domain.errors import NotFoundError

from .dtos import (
    CaseRequirementDTO,
    CourseDTO,
    EligibleStudentDTO,
    EnrollmentDTO,
    GradingSchemeDTO,
    StepTemplateDTO,
    SupervisorScopeDTO,
)

if TYPE_CHECKING:  # the facade file imports only its DTOs, its domain and core at run time
    from .ports import (
        CourseRepository,
        EnrollmentRepository,
        GradingSchemeRepository,
        SetupFacade,
        SupervisorScopeRepository,
        WorkcardsFacade,
    )


@runtime_checkable
class AcademicsFacade(Protocol):
    def get_course(self, course_id: int) -> CourseDTO: ...

    def get_courses(self, course_ids: Sequence[int]) -> Mapping[int, CourseDTO]:
        """P1.14: the active courses among the ids, by id, in one read; missing and
        deactivated courses are left out (names on the work cards)."""
        ...

    def courses_in_clinic(
        self, clinic_id: int, *, term_id: int | None = None
    ) -> Sequence[CourseDTO]:
        """The courses that run in the clinic in the term."""
        ...

    def students_per_chair(self, course_id: int) -> int:
        """How many students share one chair in this course (1 to 3)."""
        ...

    def case_requirements(self, course_id: int) -> Sequence[CaseRequirementDTO]: ...

    def step_templates(self, course_id: int, case_type_id: int) -> Sequence[StepTemplateDTO]:
        """The steps a new case of this type gets, in order (the course-wide steps and the
        steps of the case type)."""
        ...

    def get_grading_scheme(self, scheme_id: int) -> GradingSchemeDTO: ...

    def list_grading_schemes(self) -> Sequence[GradingSchemeDTO]:
        """P1.15: every active grading scheme, by id (``GET /lookups/`` sends them so the app
        builds the grade input of a step from its ``grading_scheme_id``)."""
        ...

    def validate_grade(
        self, scheme_id: int, *, value: Decimal | None = None, code: str | None = None
    ) -> None:
        """Raise ``DomainError("invalid_grade")`` unless the grade fits the scheme: a number
        within min to max, one of the codes, or pass / fail."""
        ...

    def get_enrollment(self, enrollment_id: int) -> EnrollmentDTO: ...

    def enrollments_of_course(
        self, course_id: int, *, term_id: int | None = None
    ) -> Sequence[EnrollmentDTO]: ...

    def enrollments_of_student(
        self, student_id: int, *, term_id: int | None = None
    ) -> Sequence[EnrollmentDTO]: ...

    def eligible_students(
        self, clinic_id: int, *, term_id: int | None = None
    ) -> Sequence[EligibleStudentDTO]:
        """Students enrolled in the term in a course that runs in the clinic (BR-05), with
        their progress from the workcards facade."""
        ...

    def supervisor_scope(self, user_id: int) -> SupervisorScopeDTO:
        """The supervisor's clinics and courses; empty sets for a user with no scope."""
        ...

    def supervisor_clinic_ids(self, user_id: int) -> frozenset[int]:
        """P1.4: the clinics a supervisor works in: the clinics of their scope and the clinics
        where the courses of their scope run. The one rule for "a supervisor of this clinic"
        (assigning from a diagnosis queue, approving a diagnosis)."""
        ...


class AcademicsFacadeService:
    """The academics facade the container hands out. Missing and deactivated rows raise
    ``NotFoundError``. Terms come from ``SetupFacade``, progress from ``WorkcardsFacade``."""

    def __init__(
        self,
        *,
        courses: "CourseRepository",
        schemes: "GradingSchemeRepository",
        enrollments: "EnrollmentRepository",
        scopes: "SupervisorScopeRepository",
        setup: "SetupFacade",
        workcards: "WorkcardsFacade",
    ) -> None:
        self._courses = courses
        self._schemes = schemes
        self._enrollments = enrollments
        self._scopes = scopes
        self._setup = setup
        self._workcards = workcards

    def _term(self, term_id: int | None) -> int:
        return self._setup.current_term().id if term_id is None else term_id

    def get_course(self, course_id: int) -> CourseDTO:
        return _found(self._courses.get(course_id))

    def get_courses(self, course_ids: Sequence[int]) -> Mapping[int, CourseDTO]:
        ids = sorted(set(course_ids))
        return {course.id: course for course in self._courses.get_many(ids)} if ids else {}

    def courses_in_clinic(
        self, clinic_id: int, *, term_id: int | None = None
    ) -> Sequence[CourseDTO]:
        return tuple(self._courses.in_clinic(clinic_id, self._term(term_id)))

    def students_per_chair(self, course_id: int) -> int:
        return self.get_course(course_id).students_per_chair

    def case_requirements(self, course_id: int) -> Sequence[CaseRequirementDTO]:
        self.get_course(course_id)
        return tuple(self._courses.requirements(course_id))

    def step_templates(self, course_id: int, case_type_id: int) -> Sequence[StepTemplateDTO]:
        self.get_course(course_id)
        return tuple(self._courses.templates(course_id, case_type_id))

    def get_grading_scheme(self, scheme_id: int) -> GradingSchemeDTO:
        return _found(self._schemes.get(scheme_id))

    def list_grading_schemes(self) -> Sequence[GradingSchemeDTO]:
        return tuple(self._schemes.list_active())

    def validate_grade(
        self, scheme_id: int, *, value: Decimal | None = None, code: str | None = None
    ) -> None:
        scheme = self.get_grading_scheme(scheme_id)
        check_grade(
            scheme.type,
            min_value=scheme.min_value,
            max_value=scheme.max_value,
            codes=scheme.codes,
            value=value,
            code=code,
        )

    def get_enrollment(self, enrollment_id: int) -> EnrollmentDTO:
        return _found(self._enrollments.get(enrollment_id))

    def enrollments_of_course(
        self, course_id: int, *, term_id: int | None = None
    ) -> Sequence[EnrollmentDTO]:
        return tuple(self._enrollments.of_course(course_id, self._term(term_id)))

    def enrollments_of_student(
        self, student_id: int, *, term_id: int | None = None
    ) -> Sequence[EnrollmentDTO]:
        return tuple(self._enrollments.of_student(student_id, self._term(term_id)))

    def eligible_students(
        self, clinic_id: int, *, term_id: int | None = None
    ) -> Sequence[EligibleStudentDTO]:
        term = self._term(term_id)
        eligible = []
        for course in self._courses.in_clinic(clinic_id, term):
            for enrollment in self._enrollments.of_course(course.id, term):
                progress = self._workcards.progress_of(enrollment.id)
                eligible.append(
                    EligibleStudentDTO(
                        student_id=enrollment.student_id,
                        enrollment_id=enrollment.id,
                        course_id=course.id,
                        completed_count=progress.completed,
                        required_count=progress.required,
                    )
                )
        return tuple(eligible)

    def supervisor_scope(self, user_id: int) -> SupervisorScopeDTO:
        return self._scopes.scope_of(user_id)

    def supervisor_clinic_ids(self, user_id: int) -> frozenset[int]:
        scope = self._scopes.scope_of(user_id)
        clinic_ids = set(scope.clinic_ids)
        for course_id in scope.course_ids:
            course = self._courses.get(course_id)
            if course is not None:
                clinic_ids |= set(course.clinic_ids)
        return frozenset(clinic_ids)


def _found[T](item: T | None) -> T:
    if item is None:
        raise NotFoundError()
    return item
