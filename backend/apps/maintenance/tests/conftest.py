"""Fixtures of the maintenance tests: in-memory fakes of every port for the service tests, and
real rows for the repository, API and dashboard tests."""

from dataclasses import dataclass, field
from datetime import UTC, datetime

import pytest

from apps.academics.application.dtos import SupervisorScopeDTO
from apps.academics.testing import InMemoryAcademicsFacade
from apps.accounts.application.dtos import UserSummaryDTO
from apps.accounts.testing import InMemoryAccountsFacade
from apps.core.application.dtos import Actor
from apps.core.testing import FakeNotifier, FakeUnitOfWork, FixedClock, InMemoryAuditLogger
from apps.maintenance.application.dtos import RoundKind
from apps.maintenance.application.facade import MaintenanceFacadeService
from apps.maintenance.application.queries import MaintenanceQueries
from apps.maintenance.application.services import (
    AmendRoundCheck,
    FailedCheck,
    MarkExternal,
    OpenTicket,
    OpenTicketCommand,
    ResolveTicket,
    SetChairStatus,
    StartTicket,
    SubmitRound,
    SubmitRoundCommand,
    TicketOpener,
)
from apps.maintenance.testing import InMemoryRoundStore, InMemoryTicketStore
from apps.media.application.dtos import MediaDTO, MediaKind
from apps.media.testing import InMemoryMediaFacade
from apps.setup.application.dtos import (
    ChairDTO,
    ChairStatus,
    ChecklistItemDTO,
    ClinicDTO,
    ClinicType,
    FaultCategoryDTO,
)
from apps.setup.testing import InMemorySetupFacade

NOW = datetime(2026, 12, 1, 7, 0, tzinfo=UTC)  # 09:00 in Damascus
PASSWORD = "Strong-Pass-2026"

ENDO, OTHER = 2, 9  # clinics
CHAIR_A, CHAIR_B, OTHER_CHAIR = 10, 11, 90
CLEAN, LIGHT = 1, 2  # checklist items
BROKEN, SCRATCH = 5, 6  # fault categories: BROKEN blocks the chair, SCRATCH does not
TECH_ID, OTHER_TECH_ID, SUPERVISOR_ID, OUTSIDE_SUPERVISOR_ID = 50, 51, 60, 61
PHOTO = 300

TECH = Actor(TECH_ID, "technician")
OTHER_TECH = Actor(OTHER_TECH_ID, "technician")
SUPERVISOR = Actor(SUPERVISOR_ID, "supervisor")
OUTSIDE_SUPERVISOR = Actor(OUTSIDE_SUPERVISOR_ID, "supervisor")
ADMIN = Actor(1, "super_admin")
MANAGEMENT = Actor(2, "management")
STUDENT = Actor(70, "student")


def _setup() -> InMemorySetupFacade:
    s = InMemorySetupFacade()
    s.add_clinic(ClinicDTO(ENDO, "2", "اللبية", "Endo", ClinicType.TREATMENT, None))
    s.add_clinic(ClinicDTO(OTHER, "9", "أخرى", "Other", ClinicType.TREATMENT, None))
    s.add_chair(ChairDTO(CHAIR_A, ENDO, 1, ChairStatus.IN_SERVICE, label="A1"))
    s.add_chair(ChairDTO(CHAIR_B, ENDO, 2, ChairStatus.IN_SERVICE))
    s.add_chair(ChairDTO(OTHER_CHAIR, OTHER, 1, ChairStatus.IN_SERVICE))
    s.checklist = [
        ChecklistItemDTO(CLEAN, "نظافة", "Clean", 1),
        ChecklistItemDTO(LIGHT, "الإضاءة", "Light", 2),
    ]
    s.add_fault_category(FaultCategoryDTO(BROKEN, "عطل", "Broken", True))
    s.add_fault_category(FaultCategoryDTO(SCRATCH, "خدش", "Scratch", False))
    return s


def _accounts() -> InMemoryAccountsFacade:
    a = InMemoryAccountsFacade()
    for pk in (TECH_ID, OTHER_TECH_ID):
        a.add_user(UserSummaryDTO(pk, f"t{pk}", "فني", "Tech", None, frozenset({"technician"})))
    for pk in (SUPERVISOR_ID, OUTSIDE_SUPERVISOR_ID):
        a.add_user(UserSummaryDTO(pk, f"s{pk}", "د.", "Dr", None, frozenset({"supervisor"})))
    return a


def _academics() -> InMemoryAcademicsFacade:
    a = InMemoryAcademicsFacade(current_term_id=1)
    a.set_scope(SupervisorScopeDTO(SUPERVISOR_ID, clinic_ids=frozenset({ENDO})))
    a.set_scope(SupervisorScopeDTO(OUTSIDE_SUPERVISOR_ID, clinic_ids=frozenset({OTHER})))
    return a


def _media() -> InMemoryMediaFacade:
    m = InMemoryMediaFacade()
    m.add_media(MediaDTO(PHOTO, MediaKind.PHOTO, TECH_ID))
    return m


@dataclass
class Fakes:
    tickets: InMemoryTicketStore = field(default_factory=InMemoryTicketStore)
    rounds: InMemoryRoundStore = None
    setup: InMemorySetupFacade = field(default_factory=_setup)
    accounts: InMemoryAccountsFacade = field(default_factory=_accounts)
    academics: InMemoryAcademicsFacade = field(default_factory=_academics)
    media: InMemoryMediaFacade = field(default_factory=_media)
    notifier: FakeNotifier = field(default_factory=FakeNotifier)
    clock: FixedClock = field(default_factory=lambda: FixedClock(NOW))
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)

    def __post_init__(self) -> None:
        if self.rounds is None:
            self.rounds = InMemoryRoundStore(self.tickets)

    def opener(self) -> TicketOpener:
        return TicketOpener(
            self.tickets,
            self.setup,
            self.accounts,
            self.media,
            self.notifier,
            self.audit,
            self.uow,
        )

    def submit_service(self) -> SubmitRound:
        return SubmitRound(self.rounds, self.opener(), self.setup, self.clock, self.audit, self.uow)

    def amend_service(self) -> AmendRoundCheck:
        return AmendRoundCheck(
            self.rounds, self.opener(), self.setup, self.clock, self.audit, self.uow
        )

    def open_service(self) -> OpenTicket:
        return OpenTicket(self.opener(), self.setup, self.academics, self.clock, self.uow)

    def start_service(self) -> StartTicket:
        return StartTicket(self.tickets, self.clock, self.audit, self.uow)

    def external_service(self) -> MarkExternal:
        return MarkExternal(self.tickets, self.clock, self.audit, self.uow)

    def resolve_service(self) -> ResolveTicket:
        return ResolveTicket(
            self.tickets, self.setup, self.media, self.notifier, self.clock, self.audit, self.uow
        )

    def status_service(self) -> SetChairStatus:
        return SetChairStatus(self.tickets, self.setup, self.uow)

    def queries(self) -> MaintenanceQueries:
        return MaintenanceQueries(self.rounds, self.tickets, self.setup, self.academics)

    def facade(self) -> MaintenanceFacadeService:
        return MaintenanceFacadeService(
            rounds=self.rounds, tickets=self.tickets, queries=self.queries()
        )

    # Shortcuts ---------------------------------------------------------------------------

    def submit(self, failed=(), kind=RoundKind.MORNING, clinic=ENDO, actor=TECH):
        return self.submit_service().execute(actor, SubmitRoundCommand(clinic, kind, tuple(failed)))

    def open(self, chair=CHAIR_A, category=BROKEN, text="المقعد لا يتحرك", actor=TECH, media=()):
        return self.open_service().execute(
            actor, OpenTicketCommand(chair, category, text, tuple(media))
        )


def failed(chair=CHAIR_A, item=CLEAN, note="متسخ", category=SCRATCH, media=()):
    return FailedCheck(chair, item, note, category, tuple(media))


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()


# --- Database, API and dashboard tests -----------------------------------------------------


@pytest.fixture
def make_user(db):
    from apps.accounts.models import Role, User, UserRole

    def make(username: str, *roles: str, **values):
        values.setdefault("full_name_ar", f"مستخدم {username}")
        user = User.objects.create_user(username, PASSWORD, **values)
        for code in roles:
            UserRole.objects.create(user=user, role=Role.objects.get(code=code))
        return user

    return make


@pytest.fixture
def api_as():
    from apps.accounts.testing.api import bearer, login

    def make(user, language: str = "en"):
        response = login(user.username, PASSWORD)
        assert response.status_code == 200, response.json()
        return bearer(response.json()["access"], language=language)

    return make


@pytest.fixture
def dashboard_as():
    from django.conf import settings
    from django.test import Client

    def make(user, language: str = "en"):
        client = Client()
        client.cookies[settings.LANGUAGE_COOKIE_NAME] = language
        client.force_login(user)
        return client

    return make


@dataclass
class World:
    """Real rows: two clinics (two chairs in the first, one in the other), a checklist of two
    items, a blocking and a non-blocking fault category, two technicians, a supervisor of the
    first clinic, a supervisor of the other, the super admin and management."""

    clinic: object
    other_clinic: object
    chair_a: object
    chair_b: object
    other_chair: object
    clean: object
    light: object
    broken: object
    scratch: object
    tech: object
    other_tech: object
    supervisor: object
    outside_supervisor: object
    admin: object
    management: object


@pytest.fixture
def world(make_user) -> World:
    from apps.academics.models import SupervisorScope
    from apps.setup.models import Chair, ChecklistItem, Clinic, FaultCategory

    clinic = Clinic.objects.create(number="2", name_ar="اللبية", name_en="Endo", type="treatment")
    other = Clinic.objects.create(number="9", name_ar="أخرى", name_en="Other", type="treatment")
    supervisor = make_user("dr.sami", "supervisor", full_name_en="Dr Sami")
    outside = make_user("dr.rana", "supervisor")
    SupervisorScope.objects.create(supervisor=supervisor, clinic=clinic)
    SupervisorScope.objects.create(supervisor=outside, clinic=other)
    return World(
        clinic=clinic,
        other_clinic=other,
        chair_a=Chair.objects.create(clinic=clinic, number=1, label="A1"),
        chair_b=Chair.objects.create(clinic=clinic, number=2),
        other_chair=Chair.objects.create(clinic=other, number=1),
        clean=ChecklistItem.objects.create(name_ar="نظافة", name_en="Clean", order=1),
        light=ChecklistItem.objects.create(name_ar="الإضاءة", name_en="Light", order=2),
        broken=FaultCategory.objects.create(
            name_ar="عطل", name_en="Broken", blocks_chair=True, order=1
        ),
        scratch=FaultCategory.objects.create(
            name_ar="خدش", name_en="Scratch", blocks_chair=False, order=2
        ),
        tech=make_user("tech1", "technician", full_name_en="Tech One"),
        other_tech=make_user("tech2", "technician"),
        supervisor=supervisor,
        outside_supervisor=outside,
        admin=make_user("admin", "super_admin"),
        management=make_user("management", "management"),
    )
