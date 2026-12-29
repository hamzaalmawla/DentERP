"""Ports of the media module.

Files are stored through core's ``FileStorage`` port (the S3 adapter on Garage). Scope checks
ask the module that owns the record (patients, diagnosis, workcards, maintenance) through its
facade.

Media is called by diagnosis, workcards and maintenance, and asks them about scope; to keep
the facades free of import cycles, ``ports.py`` imports facades, and facades import only their
own DTOs and core.
"""

from collections.abc import Collection, Sequence
from datetime import datetime
from typing import Protocol, runtime_checkable

from apps.core.application.ports import AuditLogger, Clock, FileStorage, UnitOfWork
from apps.diagnosis.application.facade import DiagnosisFacade
from apps.maintenance.application.facade import MaintenanceFacade
from apps.patients.application.facade import PatientsFacade
from apps.scheduling.application.facade import SchedulingFacade
from apps.setup.application.facade import SetupFacade
from apps.workcards.application.facade import WorkcardsFacade

from .dtos import MediaOwner
from .records import (
    CleanImage,
    MediaRecord,
    NewMedia,
    NewSensorImage,
    SensorImageRecord,
    TakenSensorImage,
)

__all__ = [
    "AuditLogger",
    "CleanImage",
    "Clock",
    "DiagnosisFacade",  # may the user see this diagnosis
    "FileStorage",
    "ImageProcessor",
    "MaintenanceFacade",  # may the user see this ticket
    "MediaRecord",
    "MediaRepository",
    "NewMedia",
    "NewSensorImage",
    "PatientsFacade",  # may the user see this patient
    "SchedulingFacade",  # whose sensor images the user may see (BR-16)
    "SensorImageRecord",
    "SensorImageRepository",
    "SetupFacade",  # upload size limit (SystemSetting photo_max_mb); the clinic of a PC's key
    "TakenSensorImage",
    "ThumbnailQueue",
    "UnitOfWork",
    "WorkcardsFacade",  # may the user see this case or step
]


@runtime_checkable
class MediaRepository(Protocol):
    def get(self, media_id: int) -> MediaRecord | None:
        """An active file, or ``None``."""
        ...

    def get_many(self, media_ids: Sequence[int], *, lock: bool = False) -> Sequence[MediaRecord]:
        """The active files among the ids, in any order; ``lock`` locks their rows."""
        ...

    def by_idempotency_key(self, uploaded_by_id: int, key: str) -> MediaRecord | None: ...

    def create(self, media: NewMedia) -> tuple[MediaRecord, bool]:
        """Insert the row; ``(row, True)``. When the same user's key is already there (two
        retries at once), the row saved first and ``False``."""
        ...

    def set_file_name(self, media_id: int, file_name: str) -> None: ...

    def of_owner(self, owner: MediaOwner) -> Sequence[MediaRecord]:
        """The owner's files, oldest first."""
        ...

    def attached_of_patient(self, patient_id: int) -> Sequence[MediaRecord]:
        """P1.14: the patient's files that are attached to a record, newest first."""
        ...

    def attach(self, media_ids: Sequence[int], owner: MediaOwner) -> None: ...

    def set_thumbnail(self, media_id: int, thumbnail_name: str) -> None: ...


@runtime_checkable
class ImageProcessor(Protocol):
    def clean(self, content: bytes) -> CleanImage | None:
        """The image read by its content (not by the name or the declared type), turned the
        right way up and re-encoded without metadata; ``None`` if it is not a JPEG or PNG
        image."""
        ...

    def thumbnail(self, content: bytes, max_side: int) -> bytes:
        """A JPEG no larger than ``max_side`` on its longest side, without metadata."""
        ...


@runtime_checkable
class ThumbnailQueue(Protocol):
    def make_thumbnail(self, media_id: int) -> None:
        """Queue the thumbnail (a Celery task). Services call it after the upload commits."""
        ...


@runtime_checkable
class SensorImageRepository(Protocol):
    def by_export(self, clinic_id: int, export_id: str) -> int | None:
        """The id of the image of this export, removed ones too."""
        ...

    def create(self, image: NewSensorImage) -> tuple[int, bool]:
        """Insert the row; ``(id, True)``. The id saved first and ``False`` when the same
        export is already there."""
        ...

    def get(self, image_id: int) -> SensorImageRecord | None:
        """A waiting image, or ``None``."""
        ...

    def waiting(
        self, clinic_ids: Collection[int], since: datetime, limit: int
    ) -> Sequence[SensorImageRecord]:
        """The clinics' images received after ``since``, newest first."""
        ...

    def received_before(self, when: datetime) -> Sequence[SensorImageRecord]:
        """Waiting images received at ``when`` or earlier."""
        ...

    def close(self, image_id: int) -> None:
        """Deactivate the row and forget its label and file names."""
        ...

    def mark_taken(self, image_id: int, at: datetime) -> None:
        """Keep when the image was first taken; a later time changes nothing."""
        ...

    def taken_since(
        self, clinic_id: int, since: datetime | None, limit: int
    ) -> Sequence[TakenSensorImage]:
        """The clinic's images first taken at ``since`` or later (all when ``None``), closed
        ones too, oldest first."""
        ...
