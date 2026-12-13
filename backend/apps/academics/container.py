"""Builds the academics services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): workcards needs academics and
academics needs workcards, so neither container builds the other while it is being built.
"""

from apps.accounts import container as accounts
from apps.core import container as core
from apps.setup import container as setup
from apps.workcards import container as workcards

from .application.facade import AcademicsFacade, AcademicsFacadeService
from .application.queries import ListChoices
from .application.services import (
    ImportEnrollments,
    ImportStudents,
    SaveRecord,
    SeedAcademics,
    SetRecordActive,
)
from .infrastructure.excel import ExcelSheets
from .infrastructure.repositories import (
    OrmCourseRepository,
    OrmEnrollmentRepository,
    OrmGradingSchemeRepository,
    OrmRecordRepository,
    OrmSupervisorScopeRepository,
)
from .infrastructure.seed import JsonSeedSource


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
