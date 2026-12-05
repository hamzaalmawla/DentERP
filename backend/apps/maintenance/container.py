"""Builds the maintenance services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): media asks maintenance about ticket
scope and maintenance attaches photos through media, so no container builds another while it
is being built. Notifications go through the notifications facade, core's ``Notifier``.
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.media import container as media
from apps.notifications import container as notifications
from apps.setup import container as setup

from .application.facade import MaintenanceFacade, MaintenanceFacadeService
from .application.queries import DisplayNames, MaintenanceQueries
from .application.services import (
    AmendRoundCheck,
    MarkExternal,
    OpenTicket,
    ResolveTicket,
    SetChairStatus,
    StartTicket,
    SubmitRound,
    TicketOpener,
)
from .infrastructure.repositories import OrmRoundRepository, OrmTicketRepository


def facade() -> MaintenanceFacade:
    """What other modules' containers pass to their services as the maintenance port."""
    return MaintenanceFacadeService(
        rounds=OrmRoundRepository(), tickets=OrmTicketRepository(), queries=queries()
    )


def clock():
    """The clock the API and the dashboard read a ticket's age by."""
    return core.clock()


def queries() -> MaintenanceQueries:
    return MaintenanceQueries(
        OrmRoundRepository(),
        OrmTicketRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
    )


def _opener(uow) -> TicketOpener:
    return TicketOpener(
        OrmTicketRepository(),
        core.lazy(setup.facade),
        core.lazy(accounts.facade),
        core.lazy(media.facade),
        core.lazy(notifications.facade),
        core.audit_logger(),
        uow,
    )


def submit_round() -> SubmitRound:
    uow = core.unit_of_work()
    return SubmitRound(
        OrmRoundRepository(),
        _opener(uow),
        core.lazy(setup.facade),
        core.clock(),
        core.audit_logger(),
        uow,
    )


def amend_round_check() -> AmendRoundCheck:
    uow = core.unit_of_work()
    return AmendRoundCheck(
        OrmRoundRepository(),
        _opener(uow),
        core.lazy(setup.facade),
        core.clock(),
        core.audit_logger(),
        uow,
    )


def open_ticket() -> OpenTicket:
    uow = core.unit_of_work()
    return OpenTicket(
        _opener(uow), core.lazy(setup.facade), core.lazy(academics.facade), core.clock(), uow
    )


def start_ticket() -> StartTicket:
    return StartTicket(
        OrmTicketRepository(), core.clock(), core.audit_logger(), core.unit_of_work()
    )


def mark_external() -> MarkExternal:
    return MarkExternal(
        OrmTicketRepository(), core.clock(), core.audit_logger(), core.unit_of_work()
    )


def resolve_ticket() -> ResolveTicket:
    return ResolveTicket(
        OrmTicketRepository(),
        core.lazy(setup.facade),
        core.lazy(media.facade),
        core.lazy(notifications.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def set_chair_status() -> SetChairStatus:
    return SetChairStatus(OrmTicketRepository(), core.lazy(setup.facade), core.unit_of_work())


def display_names() -> DisplayNames:
    """One per dashboard page: it remembers the names it read."""
    return DisplayNames(core.lazy(setup.facade), core.lazy(accounts.facade))
