"""X-ray sensor images on the server (ST-16, SV-16, BR-16, US-27).

A clinic's PC uploads each exported image with the clinic's key. The students seated in the
clinic and its supervisors see the list from any network. A student takes an image: it is
copied to an X-ray of their patient, as if they had uploaded it, and the diagnosis or the step
attaches that like any other.
"""

from collections.abc import Sequence
from dataclasses import dataclass
from datetime import datetime, timedelta

from apps.core.application.dtos import Actor
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.core.domain.i18n import _
from apps.media.domain import roles, rules, sensor_rules

from .dtos import MediaDTO, MediaKind
from .ports import (
    AuditLogger,
    Clock,
    FileStorage,
    ImageProcessor,
    MediaRepository,
    NewMedia,
    NewSensorImage,
    PatientsFacade,
    SchedulingFacade,
    SensorImageRecord,
    SensorImageRepository,
    SetupFacade,
    TakenSensorImage,
    UnitOfWork,
)
from .services import MEDIA_FILE

SENSOR_IMAGE = "media.SensorImage"

# The PC is told to ask again from this long before now. An attach keeps its time before it is
# saved, so one that is still being saved would be missed otherwise. Longer than a request may
# take (30 seconds); the PC gets the images of this time twice, which changes nothing there.
TAKEN_OVERLAP = timedelta(minutes=1)
TAKEN_MAX = 500  # in one answer; the PC asks for the rest from the time it is given


@dataclass(frozen=True, slots=True)
class SensorUploadCommand:
    key: str
    content: bytes
    export_id: object = None
    label: object = ""
    exported_at: object = None


@dataclass(frozen=True, slots=True)
class SensorUploadResult:
    id: int
    created: bool  # False: the PC sent the same export again


@dataclass(frozen=True, slots=True)
class SensorImageDTO:
    id: int
    clinic_id: int
    label: str
    exported_at: datetime
    received_at: datetime
    url: str
    thumbnail_url: str
    expires_at: datetime


@dataclass(frozen=True, slots=True)
class TakenSensorImagesDTO:
    taken: Sequence[TakenSensorImage]
    next_since: datetime  # what the PC sends as ``since`` the next time


def _clinic_of_key(setup: SetupFacade, key: str) -> int:
    clinic_id = setup.clinic_of_sensor_key(key)
    if clinic_id is None:
        raise AccessDeniedError("sensor_key_invalid", _("The sensor upload key is not valid."))
    return clinic_id


class SensorImageAccess:
    """Who sees which image (BR-16). Outside the scope, or after its time, it is not found."""

    def __init__(
        self, images: SensorImageRepository, scheduling: SchedulingFacade, clock: Clock
    ) -> None:
        self._images = images
        self._scheduling = scheduling
        self._clock = clock

    def visible(self, actor: Actor) -> Sequence[SensorImageRecord]:
        clinic_ids = self._scheduling.sensor_clinic_ids(actor)
        if not clinic_ids:
            return ()
        return self._images.waiting(clinic_ids, self._oldest(), sensor_rules.LIST_MAX)

    def get(self, actor: Actor, image_id: int) -> SensorImageRecord:
        image = self._images.get(image_id)
        if (
            image is None
            or image.received_at <= self._oldest()
            or image.clinic_id not in self._scheduling.sensor_clinic_ids(actor)
        ):
            raise NotFoundError()
        return image

    def _oldest(self) -> datetime:
        return self._clock.now() - sensor_rules.KEEP_FOR


class ReceiveSensorImage:
    """The clinic's PC sends an image. The key says which clinic it is; what the PC says about
    its clinic is not used."""

    def __init__(
        self,
        images: SensorImageRepository,
        processor: ImageProcessor,
        storage: FileStorage,
        setup: SetupFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._images = images
        self._processor = processor
        self._storage = storage
        self._setup = setup
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, command: SensorUploadCommand) -> SensorUploadResult:
        clinic_id = _clinic_of_key(self._setup, command.key)
        export_id = sensor_rules.clean_export_id(command.export_id)
        earlier = self._images.by_export(clinic_id, export_id)
        if earlier is not None:
            return SensorUploadResult(earlier, created=False)
        rules.check_size(len(command.content), sensor_rules.MAX_MB)
        image = self._processor.clean(command.content)
        if image is None:
            raise rules.unsupported_type()
        now = self._clock.now()
        thumbnail = self._processor.thumbnail(image.data, rules.THUMBNAIL_MAX_SIDE)
        file_name = self._storage.save(
            rules.storage_name(image.extension), image.data, image.content_type
        )
        thumbnail_name = self._storage.save(
            rules.storage_name("jpg", thumbnail=True), thumbnail, "image/jpeg"
        )
        with self._uow:
            image_id, created = self._images.create(
                NewSensorImage(
                    clinic_id=clinic_id,
                    export_id=export_id,
                    label=sensor_rules.clean_label(command.label),
                    exported_at=sensor_rules.exported_at(command.exported_at, now),
                    received_at=now,
                    file_name=file_name,
                    thumbnail_name=thumbnail_name,
                    content_type=image.content_type,
                    size=len(image.data),
                    width=image.width,
                    height=image.height,
                )
            )
            if created:
                self._audit.log(
                    AuditAction.CREATE,
                    model=SENSOR_IMAGE,
                    object_id=image_id,
                    changes=diff({}, {"clinic_id": clinic_id}),
                )
        if not created:  # the same export arrived twice at once: the first one won
            self._storage.delete(file_name)
            self._storage.delete(thumbnail_name)
        return SensorUploadResult(image_id, created)


class SensorImageQueries:
    def __init__(self, access: SensorImageAccess, storage: FileStorage, clock: Clock) -> None:
        self._access = access
        self._storage = storage
        self._clock = clock

    def waiting(self, actor: Actor) -> Sequence[SensorImageDTO]:
        """The images of the user's clinics that wait to be taken, newest first."""
        seconds = int(rules.SIGNED_URL_LIFETIME.total_seconds())
        expires_at = self._clock.now() + rules.SIGNED_URL_LIFETIME
        return tuple(
            SensorImageDTO(
                id=image.id,
                clinic_id=image.clinic_id,
                label=image.label,
                exported_at=image.exported_at,
                received_at=image.received_at,
                url=self._storage.signed_url(image.file_name, seconds),
                thumbnail_url=self._storage.signed_url(image.thumbnail_name, seconds),
                expires_at=expires_at,
            )
            for image in self._access.visible(actor)
        )


class TakenSensorImages:
    """Tells a clinic's PC which of its images were attached in the app, so it can file them
    (DB-25). Only export ids and times: the PC learns nothing about users or patients."""

    def __init__(self, images: SensorImageRepository, setup: SetupFacade, clock: Clock) -> None:
        self._images = images
        self._setup = setup
        self._clock = clock

    def execute(self, key: str, since: datetime | None = None) -> TakenSensorImagesDTO:
        clinic_id = _clinic_of_key(self._setup, key)
        next_since = self._clock.now() - TAKEN_OVERLAP
        taken = tuple(self._images.taken_since(clinic_id, since, TAKEN_MAX))
        if len(taken) == TAKEN_MAX:  # there may be more
            next_since = min(next_since, taken[-1].taken_at)
        return TakenSensorImagesDTO(taken, next_since)


class TakeSensorImage:
    """A student takes an image for their patient (ST-16), or a supervisor of the clinic for a
    patient in their scope (SV-16). The X-ray is a copy, so it stays when the waiting image is
    deleted. Taking the same image for the same patient again gives the same
    X-ray. The first time is kept for the clinic's PC (``TakenSensorImages``)."""

    def __init__(
        self,
        access: SensorImageAccess,
        images: SensorImageRepository,
        media: MediaRepository,
        storage: FileStorage,
        patients: PatientsFacade,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._access = access
        self._images = images
        self._clock = clock
        self._media = media
        self._storage = storage
        self._patients = patients
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, image_id: int, patient_id: int) -> MediaDTO:
        if actor.role not in (roles.STUDENT, roles.SUPERVISOR):
            raise AccessDeniedError()
        image = self._access.get(actor, image_id)
        if not self._patients.can_read_patient(actor, patient_id):
            raise NotFoundError()
        key = f"sensor-image-{image.id}-{patient_id}"
        earlier = self._media.by_idempotency_key(actor.user_id, key)
        if earlier is not None:
            return earlier.dto()
        content = self._storage.open(image.file_name)
        thumbnail = self._storage.open(image.thumbnail_name)
        extension = image.file_name.rpartition(".")[2]
        with self._uow:
            record, created = self._media.create(
                NewMedia(
                    kind=MediaKind.XRAY,
                    uploaded_by_id=actor.user_id,
                    patient_id=patient_id,
                    taken_at=image.exported_at,
                    file_name=rules.storage_name(extension),
                    content_type=image.content_type,
                    size=image.size,
                    width=image.width,
                    height=image.height,
                    idempotency_key=key,
                )
            )
            if not created:
                return record.dto()
            stored = self._storage.save(record.file_name, content, image.content_type)
            if stored != record.file_name:
                self._media.set_file_name(record.id, stored)
            self._media.set_thumbnail(
                record.id,
                self._storage.save(
                    rules.storage_name("jpg", thumbnail=True), thumbnail, "image/jpeg"
                ),
            )
            self._images.mark_taken(image.id, self._clock.now())
            self._audit.log(
                AuditAction.CREATE,
                model=MEDIA_FILE,
                object_id=record.id,
                changes=diff(
                    {},
                    {
                        "kind": MediaKind.XRAY.value,
                        "patient_id": patient_id,
                        "sensor_image_id": image.id,
                    },
                ),
                user_id=actor.user_id,
            )
        return self._media.get(record.id).dto()


class _Closer:
    """Deletes an image's files, then closes its row. In this order a failure leaves the row,
    and the hourly job tries again; the other way round the files would be forgotten."""

    def __init__(
        self,
        images: SensorImageRepository,
        storage: FileStorage,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._images = images
        self._storage = storage
        self._audit = audit
        self._uow = uow

    def close(self, image: SensorImageRecord, user_id: int | None = None) -> None:
        for name in (image.file_name, image.thumbnail_name):
            self._storage.delete(name)
        with self._uow:
            self._images.close(image.id)
            self._audit.log("remove", model=SENSOR_IMAGE, object_id=image.id, user_id=user_id)


class RemoveSensorImage:
    """SV-16: a supervisor of the clinic removes a wrong image. X-rays already taken stay."""

    def __init__(
        self,
        access: SensorImageAccess,
        images: SensorImageRepository,
        storage: FileStorage,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._access = access
        self._closer = _Closer(images, storage, audit, uow)

    def execute(self, actor: Actor, image_id: int) -> None:
        if actor.role != roles.SUPERVISOR:
            raise AccessDeniedError()
        self._closer.close(self._access.get(actor, image_id), actor.user_id)


class DeleteOldSensorImages:
    """The hourly job: images nobody may see any more."""

    def __init__(
        self,
        images: SensorImageRepository,
        storage: FileStorage,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._images = images
        self._clock = clock
        self._closer = _Closer(images, storage, audit, uow)

    def execute(self) -> int:
        old = self._images.received_before(self._clock.now() - sensor_rules.KEEP_FOR)
        for image in old:
            self._closer.close(image)
        return len(old)
