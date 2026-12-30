"""The media module's own records: what its repository and image processor give its services.
They never leave the module; other modules get ``MediaDTO``."""

from dataclasses import dataclass
from datetime import datetime

from .dtos import MediaDTO, MediaKind, MediaOwner


@dataclass(frozen=True, slots=True)
class MediaRecord:
    """A stored file as the media module sees it, with its storage names. Never leaves the
    module: other modules get ``MediaDTO``."""

    id: int
    kind: MediaKind
    uploaded_by_id: int
    patient_id: int | None
    owner: MediaOwner | None
    taken_at: datetime | None
    file_name: str
    content_type: str
    size: int
    width: int
    height: int
    idempotency_key: str
    created_at: datetime
    thumbnail_name: str = ""

    def dto(self) -> MediaDTO:
        return MediaDTO(
            id=self.id,
            kind=self.kind,
            uploaded_by_id=self.uploaded_by_id,
            owner=self.owner,
            taken_at=self.taken_at,
            has_thumbnail=bool(self.thumbnail_name),
            patient_id=self.patient_id,
        )


@dataclass(frozen=True, slots=True)
class NewMedia:
    kind: MediaKind
    uploaded_by_id: int
    patient_id: int | None
    taken_at: datetime | None
    file_name: str
    content_type: str
    size: int
    width: int
    height: int
    idempotency_key: str


@dataclass(frozen=True, slots=True)
class CleanImage:
    """An upload re-encoded without its metadata (EXIF location and device, comments, XMP)."""

    data: bytes
    content_type: str  # image/jpeg or image/png
    extension: str  # jpg or png
    width: int
    height: int


@dataclass(frozen=True, slots=True)
class NewSensorImage:
    clinic_id: int
    export_id: str
    label: str
    exported_at: datetime
    received_at: datetime
    file_name: str
    thumbnail_name: str
    content_type: str
    size: int
    width: int
    height: int


@dataclass(frozen=True, slots=True)
class TakenSensorImage:
    """What the clinic's PC is told about an image that was attached in the app."""

    export_id: str
    taken_at: datetime


@dataclass(frozen=True, slots=True)
class SensorImageRecord(NewSensorImage):
    id: int
