"""Builds the diagnosis services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): patients needs diagnosis (medical
alerts) and diagnosis needs patients (assignment, queue entry), so no container builds the other
while it is being built. Notifications go through the notifications facade, core's
``Notifier`` (P1.10).
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.media import container as media
from apps.notifications import container as notifications
from apps.patients import container as patients
from apps.setup import container as setup

from .application.facade import DiagnosisFacade, DiagnosisFacadeService
from .application.queries import (
    DiagnosesToReferQueries,
    DiagnosisQueries,
    DiagnosisReviewerQueries,
    DisplayNames,
)
from .application.services import (
    AddDiagnosisXrays,
    ApproveDiagnosis,
    CreateDiagnosis,
    ReturnDiagnosis,
    SubmitDiagnosis,
    UpdateDraft,
)
from .infrastructure.repositories import OrmDiagnosisRepository, OrmPlanItemRepository


def diagnosis_queries() -> DiagnosisQueries:
    return DiagnosisQueries(
        OrmDiagnosisRepository(), core.lazy(patients.facade), core.lazy(academics.facade)
    )


def reviewer_queries() -> DiagnosisReviewerQueries:
    return DiagnosisReviewerQueries(
        OrmDiagnosisRepository(), core.lazy(accounts.facade), core.lazy(academics.facade)
    )


def to_refer_queries() -> DiagnosesToReferQueries:
    return DiagnosesToReferQueries(
        OrmDiagnosisRepository(),
        core.lazy(patients.facade),
        core.lazy(academics.facade),
        core.lazy(setup.facade),
    )


def facade() -> DiagnosisFacade:
    """What other modules' containers pass to their services as the diagnosis port."""
    return DiagnosisFacadeService(
        diagnoses=OrmDiagnosisRepository(),
        plan_items=OrmPlanItemRepository(),
        queries=diagnosis_queries(),
        setup=core.lazy(setup.facade),
        audit=core.audit_logger(),
        uow=core.unit_of_work(),
    )


def create_diagnosis() -> CreateDiagnosis:
    return CreateDiagnosis(
        OrmDiagnosisRepository(),
        OrmPlanItemRepository(),
        core.lazy(patients.facade),
        core.lazy(setup.facade),
        core.audit_logger(),
        core.unit_of_work(),
    )


def update_draft() -> UpdateDraft:
    return UpdateDraft(
        OrmDiagnosisRepository(),
        OrmPlanItemRepository(),
        core.lazy(setup.facade),
        core.lazy(media.facade),
        core.audit_logger(),
        core.unit_of_work(),
    )


def submit_diagnosis() -> SubmitDiagnosis:
    return SubmitDiagnosis(
        OrmDiagnosisRepository(),
        core.lazy(setup.facade),
        core.lazy(patients.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def approve_diagnosis() -> ApproveDiagnosis:
    return ApproveDiagnosis(
        OrmDiagnosisRepository(),
        OrmPlanItemRepository(),
        core.lazy(patients.facade),
        core.lazy(academics.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def return_diagnosis() -> ReturnDiagnosis:
    return ReturnDiagnosis(
        OrmDiagnosisRepository(),
        core.lazy(academics.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def add_diagnosis_xrays() -> AddDiagnosisXrays:
    return AddDiagnosisXrays(
        OrmDiagnosisRepository(),
        core.lazy(academics.facade),
        core.lazy(media.facade),
        core.audit_logger(),
        core.unit_of_work(),
    )


def display_names() -> DisplayNames:
    """One per dashboard page: it remembers the names it read."""
    return DisplayNames(
        core.lazy(patients.facade), core.lazy(accounts.facade), core.lazy(setup.facade)
    )
