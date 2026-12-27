"""ORM adapters of the academics repository ports."""

from collections.abc import Mapping, Sequence
from dataclasses import asdict
from datetime import datetime
from decimal import Decimal
from typing import Any

from django.db import IntegrityError, transaction
from django.db.models import Prefetch, Q

from apps.academics.application.dtos import (
    CaseRequirementDTO,
    CourseDTO,
    CourseType,
    EnrollmentDTO,
    GradingSchemeDTO,
    GradingType,
    ImportOutcome,
    ImportRowResult,
    SheetRow,
    StepTemplateDTO,
    StudentImportStatus,
    SupervisorScopeDTO,
)
from apps.academics.application.ports import StoredRecord, StoredStudentImport
from apps.academics.domain.errors import ImportRunningError
from apps.academics.domain.records import Table
from apps.academics.models import (
    CaseRequirement,
    Course,
    CourseClinic,
    Enrollment,
    GradingScheme,
    StepTemplate,
    StudentImport,
    SupervisorScope,
)

MODELS = {
    Table.COURSE: Course,
    Table.COURSE_CLINIC: CourseClinic,
    Table.CASE_REQUIREMENT: CaseRequirement,
    Table.GRADING_SCHEME: GradingScheme,
    Table.STEP_TEMPLATE: StepTemplate,
    Table.ENROLLMENT: Enrollment,
    Table.SUPERVISOR_SCOPE: SupervisorScope,
}

FIELDS: Mapping[Table, tuple[str, ...]] = {
    Table.COURSE: (
        "code",
        "name_ar",
        "name_en",
        "type",
        "department_id",
        "term_id",
        "students_per_chair",
        "any_step_order",
    ),
    Table.COURSE_CLINIC: ("course_id", "clinic_id"),
    Table.CASE_REQUIREMENT: ("course_id", "case_type_id", "required_count"),
    Table.GRADING_SCHEME: ("name_ar", "name_en", "type", "min_value", "max_value", "codes"),
    Table.STEP_TEMPLATE: (
        "course_id",
        "case_type_id",
        "order",
        "name_ar",
        "name_en",
        "grading_scheme_id",
        "photo_required",
        "xray_required",
    ),
    Table.ENROLLMENT: ("student_id", "course_id", "term_id"),
    Table.SUPERVISOR_SCOPE: ("supervisor_id", "course_id", "clinic_id"),
}


def _plain(value: Any) -> Any:
    """Enum members are stored as their text."""
    return value.value if hasattr(value, "value") and not isinstance(value, bool) else value


class OrmRecordRepository:
    def get(self, table: Table, record_id: int, *, for_update: bool = False) -> StoredRecord | None:
        rows = MODELS[table].all_objects.all()
        if for_update:
            rows = rows.select_for_update()
        row = rows.filter(pk=record_id).first()
        if row is None:
            return None
        values = {field: getattr(row, field) for field in FIELDS[table]}
        return StoredRecord(row.pk, values, row.is_active)

    def find(
        self, table: Table, values: Mapping[str, Any], *, exclude_id: int | None = None
    ) -> int | None:
        filters = {}
        for field, value in values.items():
            if value is None:
                filters[f"{field}__isnull"] = True
            else:
                filters[field] = _plain(value)
        rows = MODELS[table].all_objects.filter(**filters)
        if exclude_id is not None:
            rows = rows.exclude(pk=exclude_id)
        return rows.values_list("pk", flat=True).first()

    def create(self, table: Table, values: Mapping[str, Any]) -> int:
        row = MODELS[table](**{field: _plain(values[field]) for field in FIELDS[table]})
        row.save()
        return row.pk

    def update(self, table: Table, record_id: int, values: Mapping[str, Any]) -> None:
        row = MODELS[table].all_objects.get(pk=record_id)
        for field in FIELDS[table]:
            setattr(row, field, _plain(values[field]))
        row.save()

    def set_active(self, table: Table, record_id: int, active: bool) -> None:
        row = MODELS[table].all_objects.get(pk=record_id)
        if active:
            row.activate()
        else:
            row.deactivate()


def _course(row: Course) -> CourseDTO:
    return CourseDTO(
        id=row.pk,
        code=row.code,
        name_ar=row.name_ar,
        name_en=row.name_en,
        type=CourseType(row.type),
        department_id=row.department_id,
        term_id=row.term_id,
        students_per_chair=row.students_per_chair,
        any_step_order=row.any_step_order,
        clinic_ids=tuple(sorted(link.clinic_id for link in row.active_clinics)),
    )


def _courses():
    return Course.objects.prefetch_related(
        Prefetch(
            "course_clinics",
            queryset=CourseClinic.objects.all(),
            to_attr="active_clinics",
        )
    )


def _template(row: StepTemplate) -> StepTemplateDTO:
    return StepTemplateDTO(
        id=row.pk,
        course_id=row.course_id,
        case_type_id=row.case_type_id,
        order=row.order,
        name_ar=row.name_ar,
        name_en=row.name_en,
        grading_scheme_id=row.grading_scheme_id,
        photo_required=row.photo_required,
        xray_required=row.xray_required,
    )


class OrmCourseRepository:
    def get(self, course_id: int) -> CourseDTO | None:
        row = _courses().filter(pk=course_id).first()
        return _course(row) if row else None

    def get_many(self, course_ids: Sequence[int]) -> Sequence[CourseDTO]:
        return [_course(row) for row in _courses().filter(pk__in=course_ids)]

    def by_code(self, code: str, term_id: int) -> CourseDTO | None:
        row = _courses().filter(code__iexact=code, term_id=term_id).first()
        return _course(row) if row else None

    def list(self, *, term_id: int | None = None) -> Sequence[CourseDTO]:
        rows = _courses().order_by("code", "pk")
        if term_id is not None:
            rows = rows.filter(term_id=term_id)
        return [_course(row) for row in rows]

    def in_clinic(self, clinic_id: int, term_id: int) -> Sequence[CourseDTO]:
        rows = _courses().filter(
            term_id=term_id,
            course_clinics__clinic_id=clinic_id,
            course_clinics__is_active=True,
        )
        return [_course(row) for row in rows.distinct().order_by("code", "pk")]

    def requirements(self, course_id: int) -> Sequence[CaseRequirementDTO]:
        rows = CaseRequirement.objects.filter(course_id=course_id).order_by("pk")
        return [CaseRequirementDTO(r.course_id, r.case_type_id, r.required_count) for r in rows]

    def templates(self, course_id: int, case_type_id: int) -> Sequence[StepTemplateDTO]:
        rows = StepTemplate.objects.filter(
            Q(case_type_id__isnull=True) | Q(case_type_id=case_type_id),
            course_id=course_id,
        ).order_by("order", "pk")
        return [_template(row) for row in rows]


class OrmGradingSchemeRepository:
    def get(self, scheme_id: int) -> GradingSchemeDTO | None:
        row = GradingScheme.objects.filter(pk=scheme_id).first()
        return None if row is None else _scheme(row)

    def list_active(self) -> list[GradingSchemeDTO]:
        return [_scheme(row) for row in GradingScheme.objects.order_by("pk")]


def _scheme(row: GradingScheme) -> GradingSchemeDTO:
    return GradingSchemeDTO(
        id=row.pk,
        type=GradingType(row.type),
        min_value=Decimal(row.min_value) if row.min_value is not None else None,
        max_value=Decimal(row.max_value) if row.max_value is not None else None,
        codes=tuple(row.codes or ()),
    )


def _enrollment(row: Enrollment) -> EnrollmentDTO:
    return EnrollmentDTO(row.pk, row.student_id, row.course_id, row.term_id)


class OrmEnrollmentRepository:
    """Active enrollments of active courses."""

    def _rows(self):
        return Enrollment.objects.filter(course__is_active=True)

    def get(self, enrollment_id: int) -> EnrollmentDTO | None:
        row = self._rows().filter(pk=enrollment_id).first()
        return _enrollment(row) if row else None

    def of_course(self, course_id: int, term_id: int) -> Sequence[EnrollmentDTO]:
        rows = self._rows().filter(course_id=course_id, term_id=term_id).order_by("pk")
        return [_enrollment(row) for row in rows]

    def of_student(self, student_id: int, term_id: int) -> Sequence[EnrollmentDTO]:
        rows = self._rows().filter(student_id=student_id, term_id=term_id).order_by("pk")
        return [_enrollment(row) for row in rows]


class OrmSupervisorScopeRepository:
    def scope_of(self, user_id: int) -> SupervisorScopeDTO:
        rows = SupervisorScope.objects.filter(supervisor_id=user_id).filter(
            Q(course__isnull=True) | Q(course__is_active=True)
        )
        clinic_ids, course_ids = set(), set()
        for course_id, clinic_id in rows.values_list("course_id", "clinic_id"):
            if course_id is not None:
                course_ids.add(course_id)
            if clinic_id is not None:
                clinic_ids.add(clinic_id)
        return SupervisorScopeDTO(user_id, frozenset(clinic_ids), frozenset(course_ids))


def _stored_import(row: StudentImport) -> StoredStudentImport:
    return StoredStudentImport(
        id=row.pk,
        status=StudentImportStatus(row.status),
        total=row.total,
        waiting=tuple(SheetRow(**values) for values in row.waiting),
        results=tuple(
            ImportRowResult(**{**values, "outcome": ImportOutcome(values["outcome"])})
            for values in row.results
        ),
        password_key=row.password_key,
        started_at=row.created_at,
        updated_at=row.updated_at,
    )


def _saved_result(result: ImportRowResult) -> dict[str, Any]:
    values = asdict(result)
    del values["temporary_password"]  # never stored
    return values


class OrmStudentImportRepository:
    def start(self, rows: Sequence[SheetRow], password_key: str) -> int:
        try:
            with transaction.atomic():
                row = StudentImport.objects.create(
                    total=len(rows), waiting=[asdict(r) for r in rows], password_key=password_key
                )
        except IntegrityError:
            raise ImportRunningError() from None
        return row.pk

    def get(self, import_id: int, *, for_update: bool = False) -> StoredStudentImport | None:
        rows = StudentImport.objects.filter(pk=import_id)
        row = (rows.select_for_update() if for_update else rows).first()
        return _stored_import(row) if row else None

    def open(self) -> Sequence[StoredStudentImport]:
        rows = StudentImport.objects.filter(Q(status=StudentImport.RUNNING) | ~Q(password_key=""))
        return [_stored_import(row) for row in rows]

    def save_batch(
        self, import_id: int, results: Sequence[ImportRowResult], waiting: Sequence[SheetRow]
    ) -> None:
        row = StudentImport.objects.get(pk=import_id)
        row.results = [*row.results, *(_saved_result(result) for result in results)]
        row.waiting = [asdict(r) for r in waiting]
        if not waiting:
            row.status = StudentImportStatus.DONE.value
        row.save(update_fields=["results", "waiting", "status"])

    def touch(self, import_id: int) -> None:
        for row in StudentImport.objects.filter(pk=import_id):
            row.save(update_fields=["updated_at"])

    def fail(self, import_id: int) -> None:
        for row in StudentImport.objects.filter(pk=import_id, status=StudentImport.RUNNING):
            row.status = StudentImportStatus.FAILED.value
            row.waiting = []
            row.save(update_fields=["status", "waiting"])

    def forget_key(self, import_id: int) -> None:
        for row in StudentImport.objects.filter(pk=import_id):
            row.password_key = ""
            row.save(update_fields=["password_key"])

    def forget_keys_before(self, moment: datetime) -> int:
        return (
            StudentImport.objects.filter(created_at__lt=moment)
            .exclude(status=StudentImport.RUNNING)
            .exclude(password_key="")
            .update(password_key="")
        )
