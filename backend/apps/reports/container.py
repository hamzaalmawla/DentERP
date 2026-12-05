"""Builds the reports query services with the other modules' facades (design section 5).

Every facade is passed lazily (``core.lazy``): building reports never builds the modules it
reads in a loop (accounts' dashboard home page builds reports).
"""

from apps.academics import container as academics
from apps.accounts import container as accounts
from apps.core import container as core
from apps.diagnosis import container as diagnosis
from apps.maintenance import container as maintenance
from apps.patients import container as patients
from apps.referrals import container as referrals
from apps.scheduling import container as scheduling
from apps.setup import container as setup
from apps.workcards import container as workcards

from .application.facade import ReportsFacade, ReportsFacadeService
from .application.queries import (
    ChairStatusReport,
    DailyClinicReport,
    HomeFigures,
    ReferralStatistics,
    ReportScope,
)
from .infrastructure.excel import ExcelReport


def facade() -> ReportsFacade:
    """What the dashboard home page uses for its figures (P1.11)."""
    return ReportsFacadeService(figures=home_figures())


def scope() -> ReportScope:
    return ReportScope(core.lazy(setup.facade), core.lazy(academics.facade))


def home_figures() -> HomeFigures:
    return HomeFigures(
        scope(),
        core.lazy(setup.facade),
        core.lazy(patients.facade),
        core.lazy(referrals.facade),
        core.lazy(diagnosis.facade),
        core.lazy(workcards.facade),
        core.clock(),
    )


def daily_clinic_report() -> DailyClinicReport:
    return DailyClinicReport(
        scope(),
        core.lazy(setup.facade),
        core.lazy(scheduling.facade),
        core.lazy(workcards.facade),
        core.lazy(accounts.facade),
        core.lazy(academics.facade),
    )


def chair_status_report() -> ChairStatusReport:
    return ChairStatusReport(
        scope(),
        core.lazy(setup.facade),
        core.lazy(maintenance.facade),
        core.lazy(accounts.facade),
    )


def referral_statistics() -> ReferralStatistics:
    return ReferralStatistics(
        scope(), core.lazy(setup.facade), core.lazy(referrals.facade), core.clock()
    )


def clock():
    """The clock the report pages read today by."""
    return core.clock()


def excel() -> ExcelReport:
    return ExcelReport()
