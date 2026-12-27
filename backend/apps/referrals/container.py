"""Builds the referrals services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): workcards calls referrals and
referrals calls workcards, so no container builds another while it is being built.
Notifications go through the notifications facade, core's ``Notifier``.
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.diagnosis import container as diagnosis
from apps.notifications import container as notifications
from apps.patients import container as patients
from apps.setup import container as setup
from apps.workcards import container as workcards

from .application.facade import ReferralsFacade, ReferralsFacadeService
from .application.queries import DisplayNames, ReferralChoices, ReferralsQueries
from .application.services import (
    AcceptReferral,
    AssignReferral,
    CompleteReferral,
    CreateReferral,
    RejectReferral,
    StartTreatment,
)
from .infrastructure.repositories import OrmReferralRepository


def facade() -> ReferralsFacade:
    """What other modules' containers pass to their services as the referrals port."""
    return ReferralsFacadeService(
        referrals=OrmReferralRepository(),
        start=StartTreatment(OrmReferralRepository(), core.audit_logger(), core.unit_of_work()),
        complete=CompleteReferral(
            OrmReferralRepository(), core.clock(), core.audit_logger(), core.unit_of_work()
        ),
    )


def clock():
    """The clock the API reads a referral's age by."""
    return core.clock()


def queries() -> ReferralsQueries:
    return ReferralsQueries(
        OrmReferralRepository(),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        patients=core.lazy(patients.facade),
    )


def referral_choices() -> ReferralChoices:
    return ReferralChoices(
        core.lazy(diagnosis.facade), core.lazy(setup.facade), core.lazy(academics.facade)
    )


def create_referral() -> CreateReferral:
    return CreateReferral(
        OrmReferralRepository(),
        core.lazy(diagnosis.facade),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def accept_referral() -> AcceptReferral:
    return AcceptReferral(
        OrmReferralRepository(),
        core.lazy(academics.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def reject_referral() -> RejectReferral:
    return RejectReferral(
        OrmReferralRepository(),
        core.lazy(academics.facade),
        core.lazy(diagnosis.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def assign_referral() -> AssignReferral:
    return AssignReferral(
        OrmReferralRepository(),
        core.lazy(academics.facade),
        core.lazy(workcards.facade),
        core.lazy(patients.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def display_names() -> DisplayNames:
    """One per dashboard page: it remembers the names it read."""
    return DisplayNames(
        core.lazy(patients.facade), core.lazy(accounts.facade), core.lazy(setup.facade)
    )
