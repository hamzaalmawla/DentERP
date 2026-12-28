"""Builds the scheduling services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``), so no container builds another
while it is being built.
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.maintenance import container as maintenance
from apps.notifications import container as notifications
from apps.setup import container as setup

from .application.facade import SchedulingFacade, SchedulingFacadeService
from .application.queries import (
    ChairBoardQuery,
    ChairsNowQuery,
    ClinicDayQuery,
    DistributionQuery,
    ScheduleQuery,
    SeatableStudentsQuery,
    SensorBridgeQuery,
)
from .application.services import (
    EndFinishedOccupancies,
    FreeChair,
    GrantBoardAccess,
    MarkAttendance,
    MoveStudent,
    RevokeBoardAccess,
    SaveDistribution,
    SeatStudent,
    SuggestDistribution,
    TellChairOut,
)
from .domain.roles import BOARD_GRANTABLE
from .infrastructure.repositories import (
    OrmBoardAccessRepository,
    OrmChairAssignmentRepository,
    OrmOccupancyRepository,
)


def facade() -> SchedulingFacade:
    """What other modules' containers pass to their services as the scheduling port."""
    return SchedulingFacadeService(
        occupancies=OrmOccupancyRepository(),
        access=OrmBoardAccessRepository(),
        accounts=core.lazy(accounts.facade),
        assignments=OrmChairAssignmentRepository(),
        sensors=sensor_bridge_query(),
        tell_chair_out=TellChairOut(
            OrmOccupancyRepository(),
            OrmChairAssignmentRepository(),
            core.lazy(setup.facade),
            core.lazy(academics.facade),
            core.lazy(accounts.facade),
            core.lazy(notifications.facade),
            core.clock(),
        ),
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
        OrmChairAssignmentRepository(),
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
        OrmChairAssignmentRepository(),
        core.lazy(maintenance.facade),
    )


def chairs_now_query() -> ChairsNowQuery:
    return ChairsNowQuery(
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        OrmOccupancyRepository(),
        core.lazy(accounts.facade),
        core.clock(),
        OrmChairAssignmentRepository(),
        core.lazy(maintenance.facade),
    )


def seatable_students_query() -> SeatableStudentsQuery:
    return SeatableStudentsQuery(
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        OrmOccupancyRepository(),
        OrmChairAssignmentRepository(),
        core.clock(),
    )


# --- Distribution and attendance (P1.8) -----------------------------------------------------


def suggest_distribution() -> SuggestDistribution:
    return SuggestDistribution(
        OrmChairAssignmentRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.clock(),
    )


def save_distribution() -> SaveDistribution:
    return SaveDistribution(
        OrmChairAssignmentRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def move_student() -> MoveStudent:
    return MoveStudent(
        OrmChairAssignmentRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def mark_attendance() -> MarkAttendance:
    return MarkAttendance(
        OrmChairAssignmentRepository(),
        core.lazy(academics.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def distribution_query() -> DistributionQuery:
    return DistributionQuery(
        OrmChairAssignmentRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
        core.clock(),
    )


def clinic_day_query() -> ClinicDayQuery:
    return ClinicDayQuery(
        OrmChairAssignmentRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.lazy(accounts.facade),
    )


def clinic_today():
    """Today in the clinic's time zone (Asia/Damascus)."""
    return core.clock().today()


def schedule_query() -> ScheduleQuery:
    return ScheduleQuery(
        OrmChairAssignmentRepository(),
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        core.clock(),
    )


def sensor_bridge_query() -> SensorBridgeQuery:
    return SensorBridgeQuery(
        core.lazy(setup.facade),
        core.lazy(academics.facade),
        OrmOccupancyRepository(),
        core.clock(),
    )


def grantable_users():
    """Active super admin and management users, the dean's choices on Board access."""
    found = {}
    for role in sorted(BOARD_GRANTABLE):
        for user in accounts.facade().users_with_role(role):
            found[user.id] = user
    return list(found.values())
