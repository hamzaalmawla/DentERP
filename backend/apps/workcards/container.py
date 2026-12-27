"""Builds the workcards services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): academics, patients, referrals and
media call workcards and workcards calls them, so no container builds another while it is being
built. Notifications go through the notifications facade, core's ``Notifier``.
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.diagnosis import container as diagnosis
from apps.media import container as media
from apps.notifications import container as notifications
from apps.patients import container as patients
from apps.referrals import container as referrals
from apps.setup import container as setup

from .application.facade import WorkcardsFacade, WorkcardsFacadeService
from .application.queries import DisplayNames, WorkcardsQueries
from .application.services import (
    AddStepXrays,
    ApproveStep,
    CompleteCase,
    CreateCaseFromReferral,
    CreateWorkCard,
    ReturnStep,
    SubmitStep,
    TransferOpenCases,
)
from .infrastructure.repositories import (
    OrmCaseRepository,
    OrmStepRepository,
    OrmWorkCardRepository,
)


def queries() -> WorkcardsQueries:
    return WorkcardsQueries(
        OrmWorkCardRepository(),
        OrmCaseRepository(),
        OrmStepRepository(),
        core.lazy(academics.facade),
        core.lazy(diagnosis.facade),
        core.lazy(media.facade),
        core.lazy(setup.facade),
        patients=core.lazy(patients.facade),
        accounts=core.lazy(accounts.facade),
    )


def create_work_card() -> CreateWorkCard:
    return CreateWorkCard(
        OrmWorkCardRepository(),
        core.lazy(academics.facade),
        core.audit_logger(),
        core.unit_of_work(),
    )


def create_case_from_referral() -> CreateCaseFromReferral:
    return CreateCaseFromReferral(
        OrmWorkCardRepository(),
        OrmCaseRepository(),
        OrmStepRepository(),
        core.lazy(referrals.facade),
        core.lazy(diagnosis.facade),
        core.lazy(academics.facade),
        core.lazy(setup.facade),
        create_work_card(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def transfer_open_cases() -> TransferOpenCases:
    return TransferOpenCases(
        OrmWorkCardRepository(),
        OrmCaseRepository(),
        core.lazy(academics.facade),
        create_work_card(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def facade() -> WorkcardsFacade:
    """What other modules' containers pass to their services as the workcards port."""
    return WorkcardsFacadeService(
        cases=OrmCaseRepository(),
        create_card=create_work_card(),
        create_case=create_case_from_referral(),
        transfer=transfer_open_cases(),
        queries=queries(),
    )


def submit_step() -> SubmitStep:
    return SubmitStep(
        OrmCaseRepository(),
        OrmStepRepository(),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.lazy(media.facade),
        core.lazy(referrals.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def approve_step() -> ApproveStep:
    return ApproveStep(
        OrmCaseRepository(),
        OrmStepRepository(),
        core.lazy(academics.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def return_step() -> ReturnStep:
    return ReturnStep(
        OrmCaseRepository(),
        OrmStepRepository(),
        core.lazy(academics.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def add_step_xrays() -> AddStepXrays:
    return AddStepXrays(
        OrmCaseRepository(),
        OrmStepRepository(),
        core.lazy(academics.facade),
        core.lazy(media.facade),
        core.audit_logger(),
        core.unit_of_work(),
    )


def complete_case() -> CompleteCase:
    return CompleteCase(
        OrmCaseRepository(),
        OrmStepRepository(),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.lazy(referrals.facade),
        core.lazy(diagnosis.facade),
        core.lazy(patients.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def display_names() -> DisplayNames:
    """One per dashboard page: it remembers the names it read."""
    return DisplayNames(
        core.lazy(patients.facade),
        core.lazy(accounts.facade),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
    )
