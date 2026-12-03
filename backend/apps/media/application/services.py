"""Media use cases: one class per use case, built in ``container.py`` (design section 5)."""

from dataclasses import dataclass
from datetime import datetime

from apps.core.application.dtos import Actor
from apps.core.domain.audit import AuditAction, diff
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.media.domain import roles, rules

from .dtos import MediaDTO, MediaKind
from .ports import (
    AuditLogger,
    Clock,
    FileStorage,
    ImageProcessor,
    MediaRecord,
    MediaRepository,
    NewMedia,
    PatientsFacade,
    SetupFacade,
    ThumbnailQueue,
    UnitOfWork,
)

MEDIA_FILE = "media.MediaFile"
PHOTO_MAX_MB_KEY = "photo_max_mb"


@dataclass(frozen=True, slots=True)
class UploadCommand:
    kind: MediaKind
    content: bytes
    patient_id: int | None = None
    taken_at: datetime | None = None
    idempotency_key: str | None = None


@dataclass(frozen=True, slots=True)
class UploadResult:
    media: MediaDTO
    created: bool  # False: a retry with the same Idempotency-Key


class UploadMedia:
    """ST-11 (server side): store a photo or X-ray, not attached to any record yet.

    The owner's module attaches it later (diagnosis on save, workcards on step submit,
    maintenance on tickets); until then only the uploader may read it. A retry with the same
    Idempotency-Key returns the same file and stores nothing again. Only JPEG and PNG, checked
    by their content, up to the size in the SystemSetting ``photo_max_mb`` (2 MB by default).
    The stored image is re-encoded without its metadata (location, device) under a random
    name; the thumbnail is made by a Celery task after the commit.
    """

    def __init__(
        self,
        media: MediaRepository,
        images: ImageProcessor,
        storage: FileStorage,
        setup: SetupFacade,
        patients: PatientsFacade,
        thumbnails: ThumbnailQueue,
        clock: Clock,
        audit: AuditLogger,
        uow: UnitOfWork,
    ) -> None:
        self._media = media
        self._images = images
        self._storage = storage
        self._setup = setup
        self._patients = patients
        self._thumbnails = thumbnails
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def execute(self, actor: Actor, command: UploadCommand) -> UploadResult:
        if actor.role not in roles.UPLOADERS:
            raise AccessDeniedError()
        kind = MediaKind(command.kind)
        key = rules.clean_idempotency_key(command.idempotency_key)
        if key is not None:
            earlier = self._media.by_idempotency_key(actor.user_id, key)
            if earlier is not None:
                return UploadResult(self._same_upload(earlier, kind, command), created=False)
        if command.patient_id is not None and not self._patients.can_read_patient(
            actor, command.patient_id
        ):
            raise NotFoundError()  # outside scope looks the same as missing (section 8)
        rules.check_size(len(command.content), self._max_mb())
        rules.check_taken_at(command.taken_at, self._clock.now())
        image = self._images.clean(command.content)
        if image is None:
            raise rules.unsupported_type()
        name = rules.storage_name(image.extension)
        with self._uow:
            record, created = self._media.create(
                NewMedia(
                    kind=kind,
                    uploaded_by_id=actor.user_id,
                    patient_id=command.patient_id,
                    taken_at=command.taken_at,
                    file_name=name,
                    content_type=image.content_type,
                    size=len(image.data),
                    width=image.width,
                    height=image.height,
                    idempotency_key=key or rules.new_key(),
                )
            )
            if not created:  # the same retry arrived twice at once: the first one won
                return UploadResult(self._same_upload(record, kind, command), created=False)
            stored = self._storage.save(name, image.data, image.content_type)
            if stored != name:
                self._media.set_file_name(record.id, stored)
            self._audit.log(
                AuditAction.CREATE,
                model=MEDIA_FILE,
                object_id=record.id,
                changes=diff({}, {"kind": kind.value, "patient_id": command.patient_id}),
                user_id=actor.user_id,
            )
            media_id = record.id
            self._uow.on_commit(lambda: self._thumbnails.make_thumbnail(media_id))
        return UploadResult(record.dto(), created=True)

    def _same_upload(self, record: MediaRecord, kind: MediaKind, command: UploadCommand):
        rules.check_same_upload(record.kind == kind, record.patient_id == command.patient_id)
        return record.dto()

    def _max_mb(self) -> int:
        value = self._setup.get_setting(PHOTO_MAX_MB_KEY, rules.DEFAULT_MAX_MB)
        try:
            return int(value) if value else rules.DEFAULT_MAX_MB
        except (TypeError, ValueError):
            return rules.DEFAULT_MAX_MB


class MakeThumbnail:
    """The Celery task's work: a small JPEG of the stored image, under its own random name.
    Safe to run twice: a file that has its thumbnail is left alone."""

    def __init__(
        self, media: MediaRepository, images: ImageProcessor, storage: FileStorage
    ) -> None:
        self._media = media
        self._images = images
        self._storage = storage

    def execute(self, media_id: int) -> MediaDTO | None:
        record = self._media.get(media_id)
        if record is None:
            return None
        if record.thumbnail_name:
            return record.dto()
        data = self._images.thumbnail(
            self._storage.open(record.file_name), rules.THUMBNAIL_MAX_SIDE
        )
        name = rules.storage_name("jpg", thumbnail=True)
        stored = self._storage.save(name, data, "image/jpeg")
        self._media.set_thumbnail(record.id, stored)
        return self._media.get(media_id).dto()
