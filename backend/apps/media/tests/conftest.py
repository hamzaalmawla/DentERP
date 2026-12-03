from dataclasses import dataclass, field
from datetime import UTC, datetime

import pytest

from apps.core.application.dtos import Actor
from apps.core.testing import (
    FakeUnitOfWork,
    FixedClock,
    InMemoryAuditLogger,
    InMemoryFileStorage,
)
from apps.diagnosis.application.dtos import DiagnosisStatus, DiagnosisSummaryDTO
from apps.diagnosis.testing import InMemoryDiagnosisFacade

# The diagnosis module's database fixtures: users, a clinic, a patient given to a student.
from apps.diagnosis.tests.conftest import api_as, make_user, world  # noqa: F401
from apps.maintenance.application.dtos import TicketDTO, TicketStatus
from apps.maintenance.testing import InMemoryMaintenanceFacade
from apps.media.application.dtos import MediaKind
from apps.media.application.facade import MediaFacadeService
from apps.media.application.queries import MediaQueries
from apps.media.application.services import MakeThumbnail, UploadCommand, UploadMedia
from apps.media.infrastructure.images import PillowImageProcessor
from apps.media.testing import (
    FakeThumbnailQueue,
    InMemoryMediaRepository,
    jpeg_with_metadata,
)
from apps.patients.application.dtos import AssignmentPurpose, PatientSummaryDTO, Sex
from apps.patients.testing import InMemoryPatientsFacade
from apps.setup.testing import InMemorySetupFacade
from apps.workcards.application.dtos import CaseDTO, CaseStatus, StepDTO, StepStatus
from apps.workcards.testing import InMemoryWorkcardsFacade

STUDENT, OTHER_STUDENT, SUPERVISOR_ID, TECHNICIAN_ID = 40, 41, 50, 70
PATIENT, OTHER_PATIENT = 3, 4
CLINIC = 20
DIAGNOSIS, OTHER_DIAGNOSIS = 11, 12
CASE, STEP, TICKET = 31, 32, 33

STUDENT_ACTOR = Actor(STUDENT, "student")
OTHER_STUDENT_ACTOR = Actor(OTHER_STUDENT, "student")
SUPERVISOR = Actor(SUPERVISOR_ID, "supervisor")
TECHNICIAN = Actor(TECHNICIAN_ID, "technician")
RECEPTION = Actor(60, "reception")
NOW = datetime(2026, 12, 1, 9, 0, tzinfo=UTC)


def _patients() -> InMemoryPatientsFacade:
    patients = InMemoryPatientsFacade()
    for patient_id in (PATIENT, OTHER_PATIENT):
        patients.add_patient(
            PatientSummaryDTO(patient_id, f"2026-00000{patient_id}", "م", Sex.MALE)
        )
    patients.ensure_assignment(PATIENT, STUDENT, AssignmentPurpose.DIAGNOSIS)
    patients.ensure_assignment(OTHER_PATIENT, OTHER_STUDENT, AssignmentPurpose.DIAGNOSIS)
    patients.readable.add((SUPERVISOR_ID, PATIENT))
    return patients


def _diagnosis() -> InMemoryDiagnosisFacade:
    diagnosis = InMemoryDiagnosisFacade()
    diagnosis.add_diagnosis(
        DiagnosisSummaryDTO(DIAGNOSIS, PATIENT, STUDENT, CLINIC, DiagnosisStatus.DRAFT, 1)
    )
    diagnosis.add_diagnosis(
        DiagnosisSummaryDTO(
            OTHER_DIAGNOSIS, OTHER_PATIENT, OTHER_STUDENT, CLINIC, DiagnosisStatus.DRAFT, 1
        )
    )
    diagnosis.scope[SUPERVISOR_ID] = {CLINIC}
    return diagnosis


def _workcards() -> InMemoryWorkcardsFacade:
    workcards = InMemoryWorkcardsFacade()
    workcards.cases[CASE] = CaseDTO(CASE, 1, STUDENT, PATIENT, 1, CLINIC, CaseStatus.OPEN)
    workcards.steps[STEP] = StepDTO(STEP, CASE, 1, 1, StepStatus.PENDING)
    return workcards


def _maintenance() -> InMemoryMaintenanceFacade:
    maintenance = InMemoryMaintenanceFacade()
    maintenance.add_ticket(
        TicketDTO(TICKET, CLINIC, 5, 1, TicketStatus.OPEN, False, NOW, opened_by_id=SUPERVISOR_ID)
    )
    return maintenance


@dataclass
class Fakes:
    media: InMemoryMediaRepository = field(default_factory=InMemoryMediaRepository)
    storage: InMemoryFileStorage = field(default_factory=InMemoryFileStorage)
    images: PillowImageProcessor = field(default_factory=PillowImageProcessor)
    setup: InMemorySetupFacade = field(default_factory=InMemorySetupFacade)
    patients: InMemoryPatientsFacade = field(default_factory=_patients)
    diagnosis: InMemoryDiagnosisFacade = field(default_factory=_diagnosis)
    workcards: InMemoryWorkcardsFacade = field(default_factory=_workcards)
    maintenance: InMemoryMaintenanceFacade = field(default_factory=_maintenance)
    thumbnails: FakeThumbnailQueue = field(default_factory=FakeThumbnailQueue)
    clock: FixedClock = field(default_factory=lambda: FixedClock(NOW))
    audit: InMemoryAuditLogger = field(default_factory=InMemoryAuditLogger)
    uow: FakeUnitOfWork = field(default_factory=FakeUnitOfWork)

    def upload_service(self) -> UploadMedia:
        return UploadMedia(
            self.media,
            self.images,
            self.storage,
            self.setup,
            self.patients,
            self.thumbnails,
            self.clock,
            self.audit,
            self.uow,
        )

    def thumbnail_service(self) -> MakeThumbnail:
        return MakeThumbnail(self.media, self.images, self.storage)

    def queries(self) -> MediaQueries:
        return MediaQueries(
            self.media,
            self.storage,
            self.clock,
            self.patients,
            self.diagnosis,
            self.workcards,
            self.maintenance,
        )

    def facade(self) -> MediaFacadeService:
        return MediaFacadeService(
            media=self.media,
            storage=self.storage,
            clock=self.clock,
            audit=self.audit,
            uow=self.uow,
        )

    # Shortcuts ---------------------------------------------------------------------------

    def upload(
        self,
        actor=STUDENT_ACTOR,
        content: bytes | None = None,
        kind=MediaKind.XRAY,
        patient_id: int | None = PATIENT,
        key: str | None = None,
        taken_at=None,
    ):
        return self.upload_service().execute(
            actor,
            UploadCommand(
                kind=kind,
                content=jpeg_with_metadata() if content is None else content,
                patient_id=patient_id,
                taken_at=taken_at,
                idempotency_key=key,
            ),
        )


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()
