"""Builds the scheduling services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``), so no container builds another
while it is being built.
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.setup import container as setup

from .application.facade import SchedulingFacade, SchedulingFacadeService
from .application.queries import ChairBoardQuery, ChairsNowQuery, SeatableStudentsQuery
from .application.services import (
    EndFinishedOccupancies,
    FreeChair,
    GrantBoardAccess,
    RevokeBoardAccess,
    SeatStudent,
)
from .domain.roles import BOARD_GRANTABLE
from .infrastructure.repositories import OrmBoardAccessRepository, OrmOccupancyRepository


def facade() -> SchedulingFacade:
    """What other modules' containers pass to their services as the scheduling port."""
    return SchedulingFacadeService(
        occupancies=OrmOccupancyRepository(),
        access=OrmBoardAccessRepository(),
        accounts=core.lazy(accounts.facade),
    )


def seat_student() -> SeatStudent:
    return SeatStudent(
        OrmOccupancyRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def free_chair() -> FreeChair:
    return FreeChair(
        OrmOccupancyRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def end_finished_occupancies() -> EndFinishedOccupancies:
    return EndFinishedOccupancies(
        OrmOccupancyRepository(), core.clock(), core.audit_logger(), core.unit_of_work()
    )


def grant_board_access() -> GrantBoardAccess:
    return GrantBoardAccess(
        OrmBoardAccessRepository(),
        core.lazy(accounts.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def revoke_board_access() -> RevokeBoardAccess:
    return RevokeBoardAccess(OrmBoardAccessRepository(), core.audit_logger(), core.unit_of_work())


def chair_board_query() -> ChairBoardQuery:
    return ChairBoardQuery(
        core.lazy(setup.facade),
        OrmOccupancyRepository(),
        OrmBoardAccessRepository(),
        core.lazy(accounts.facade),
        core.clock(),
    )


def chairs_now_query() -> ChairsNowQuery:
    return ChairsNowQuery(
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        OrmOccupancyRepository(),
        core.lazy(accounts.facade),
        core.clock(),
    )


def seatable_students_query() -> SeatableStudentsQuery:
    return SeatableStudentsQuery(
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        OrmOccupancyRepository(),
    )


def grantable_users():
    """Active super admin and management users, the dean's choices on Board access."""
    found = {}
    for role in sorted(BOARD_GRANTABLE):
        for user in accounts.facade().users_with_role(role):
            found[user.id] = user
    return list(found.values())
