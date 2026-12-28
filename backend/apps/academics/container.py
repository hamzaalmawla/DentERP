"""Builds the academics services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): workcards needs academics and
academics needs workcards, so neither container builds the other while it is being built.
"""

from apps.accounts import container as accounts
from apps.core import container as core
from apps.setup import container as setup
from apps.workcards import container as workcards

from .application.facade import AcademicsFacade, AcademicsFacadeService
from .application.queries import GetStudentImport, ListChoices, ListOpenStudentImports
from .application.services import (
    CloseStudentImport,
    ContinueStudentImport,
    ForgetImportPasswords,
    ImportEnrollments,
    ImportStudents,
    RunStudentImportBatch,
    SaveRecord,
    SeedAcademics,
    SetRecordActive,
    StartStudentImport,
)
from .infrastructure.excel import ExcelSheets
from .infrastructure.repositories import (
    OrmCourseRepository,
    OrmEnrollmentRepository,
    OrmGradingSchemeRepository,
    OrmRecordRepository,
    OrmStudentImportRepository,
    OrmSupervisorScopeRepository,
)
from .infrastructure.seed import JsonSeedSource
from .infrastructure.student_import_queue import CeleryStudentImportQueue


def facade() -> AcademicsFacade:
    """What other modules' containers pass to their services as the academics port."""
    return AcademicsFacadeService(
        courses=OrmCourseRepository(),
        schemes=OrmGradingSchemeRepository(),
        enrollments=OrmEnrollmentRepository(),
        scopes=OrmSupervisorScopeRepository(),
        setup=core.lazy(setup.facade),
        workcards=core.lazy(workcards.facade),
    )


def save_record() -> SaveRecord:
    return SaveRecord(
        OrmRecordRepository(),
        core.lazy(setup.facade),
        core.lazy(accounts.facade),
        core.lazy(workcards.facade),
        core.audit_logger(),
        core.unit_of_work(),
    )


def set_record_active() -> SetRecordActive:
    return SetRecordActive(
        OrmRecordRepository(), core.lazy(setup.facade), core.audit_logger(), core.unit_of_work()
    )


def import_students() -> ImportStudents:
    return ImportStudents(core.lazy(accounts.facade))


def start_student_import() -> StartStudentImport:
    return StartStudentImport(
        OrmStudentImportRepository(),
        CeleryStudentImportQueue(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def run_student_import_batch() -> RunStudentImportBatch:
    return RunStudentImportBatch(
        OrmStudentImportRepository(),
        import_students(),
        CeleryStudentImportQueue(),
        core.unit_of_work(),
    )


def continue_student_import() -> ContinueStudentImport:
    return ContinueStudentImport(
        OrmStudentImportRepository(),
        CeleryStudentImportQueue(),
        core.clock(),
        core.unit_of_work(),
    )


def close_student_import() -> CloseStudentImport:
    return CloseStudentImport(
        OrmStudentImportRepository(), core.audit_logger(), core.unit_of_work()
    )


def forget_import_passwords() -> ForgetImportPasswords:
    return ForgetImportPasswords(OrmStudentImportRepository(), core.clock())


def get_student_import() -> GetStudentImport:
    return GetStudentImport(OrmStudentImportRepository(), core.lazy(accounts.facade), core.clock())


def open_student_imports() -> ListOpenStudentImports:
    return ListOpenStudentImports(OrmStudentImportRepository(), core.clock())


def import_enrollments() -> ImportEnrollments:
    return ImportEnrollments(
        OrmRecordRepository(),
        OrmCourseRepository(),
        core.lazy(setup.facade),
        core.lazy(accounts.facade),
        core.lazy(workcards.facade),
        core.audit_logger(),
        core.unit_of_work(),
    )


def seed_academics() -> SeedAcademics:
    return SeedAcademics(
        OrmRecordRepository(),
        core.lazy(setup.facade),
        core.lazy(accounts.facade),
        core.lazy(workcards.facade),
        JsonSeedSource(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def list_choices() -> ListChoices:
    return ListChoices(core.lazy(setup.facade), core.lazy(accounts.facade))


def sheets() -> ExcelSheets:
    """The Excel adapter of the import screen (reading files, writing templates)."""
    return ExcelSheets()
