"""Media query services: reads that depend on the user apply the scope (design section 8).

Who may read a file:

- a file not attached yet: only the user who uploaded it;
- a file of a patient: users who may read the patient (``PatientsFacade.can_read_patient``)
  and its record (``can_read_diagnosis``, ``can_read_case``, ``can_read_step``);
- a fault photo: users who may read the ticket (``MaintenanceFacade.can_read_ticket``);
- a technician: fault photos only, never a patient's.

A file outside the scope is reported as not found (404), like a missing one.
"""

from collections.abc import Sequence
from dataclasses import dataclass

from apps.core.application.dtos import Actor
from apps.core.application.scope import ScopedQueryService
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.media.domain import roles

from .dtos import MediaDTO, OwnerKind, SignedUrlDTO
from .links import sign
from .ports import (
    Clock,
    DiagnosisFacade,
    FileStorage,
    MaintenanceFacade,
    MediaRecord,
    MediaRepository,
    PatientsFacade,
    WorkcardsFacade,
)


@dataclass(frozen=True, slots=True)
class MediaLinksDTO:
    """A file with its signed links (``GET /media/{id}/``)."""

    media: MediaDTO
    links: SignedUrlDTO


class MediaQueries(ScopedQueryService[MediaRecord]):
    def __init__(
        self,
        media: MediaRepository,
        storage: FileStorage,
        clock: Clock,
        patients: PatientsFacade,
        diagnosis: DiagnosisFacade,
        workcards: WorkcardsFacade,
        maintenance: MaintenanceFacade,
    ) -> None:
        self._media = media
        self._storage = storage
        self._clock = clock
        self._patients = patients
        self._diagnosis = diagnosis
        self._workcards = workcards
        self._maintenance = maintenance

    def links(self, actor: Actor, media_id: int) -> MediaLinksDTO:
        record = self.get(actor, media_id)
        return MediaLinksDTO(record.dto(), sign(record, self._storage, self._clock))

    def can_read(self, actor: Actor, record: MediaRecord) -> bool:
        if actor.role not in roles.UPLOADERS:
            return False
        if record.owner is None:
            return record.uploaded_by_id == actor.user_id
        kind = record.owner.kind
        if actor.role == roles.TECHNICIAN and kind != OwnerKind.TICKET:
            return False
        if record.patient_id is not None and not self._patients.can_read_patient(
            actor, record.patient_id
        ):
            return False
        object_id = record.owner.object_id
        match kind:
            case OwnerKind.DIAGNOSIS:
                return self._diagnosis.can_read_diagnosis(actor, object_id)
            case OwnerKind.CASE:
                return self._workcards.can_read_case(actor, object_id)
            case OwnerKind.STEP:
                return self._workcards.can_read_step(actor, object_id)
            case OwnerKind.TICKET:
                return self._maintenance.can_read_ticket(actor, object_id)
        return False

    def of_patient(self, actor: Actor, patient_id: int) -> Sequence[MediaDTO]:
        """ST-04: the photos and X-rays in the student's record of a patient assigned to them
        (BR-03), newest first: exactly the attached files ``can_read`` lets them open. The
        owners' modules are asked once each, not once per file."""
        if actor.role != roles.STUDENT:
            raise AccessDeniedError()
        if not self._patients.can_read_patient(actor, patient_id):
            raise NotFoundError()
        records = self._media.attached_of_patient(patient_id)
        readable = {
            kind: ask(actor, sorted({r.owner.object_id for r in records if r.owner.kind == kind}))
            for kind, ask in (
                (OwnerKind.DIAGNOSIS, self._diagnosis.readable_diagnoses),
                (OwnerKind.CASE, self._workcards.readable_cases),
                (OwnerKind.STEP, self._workcards.readable_steps),
            )
        }
        return tuple(
            r.dto() for r in records if r.owner.object_id in readable.get(r.owner.kind, ())
        )

    def _get_in_scope(self, actor: Actor, pk: int) -> MediaRecord | None:
        record = self._media.get(pk)
        if record is None or not self.can_read(actor, record):
            return None
        return record
