"""In-memory fakes of the media module's own ports, for its service tests."""

from collections.abc import Collection, Sequence
from dataclasses import asdict, replace
from datetime import UTC, datetime
from itertools import count

from apps.media.application.dtos import MediaOwner, OwnerKind
from apps.media.application.records import (
    MediaRecord,
    NewMedia,
    NewSensorImage,
    SensorImageRecord,
    TakenSensorImage,
)


class InMemoryMediaRepository:
    def __init__(self) -> None:
        self.rows: dict[int, MediaRecord] = {}
        self.inactive: set[int] = set()
        self._ids = count(1)

    def get(self, media_id: int) -> MediaRecord | None:
        return None if media_id in self.inactive else self.rows.get(media_id)

    def get_many(self, media_ids: Sequence[int], *, lock: bool = False) -> Sequence[MediaRecord]:
        return [r for pk in media_ids if (r := self.get(pk)) is not None]

    def by_idempotency_key(self, uploaded_by_id: int, key: str) -> MediaRecord | None:
        for row in self.rows.values():
            if (row.uploaded_by_id, row.idempotency_key) == (uploaded_by_id, key):
                return row
        return None

    def create(self, media: NewMedia) -> tuple[MediaRecord, bool]:
        earlier = self.by_idempotency_key(media.uploaded_by_id, media.idempotency_key)
        if earlier is not None:
            return earlier, False
        pk = next(self._ids)
        row = MediaRecord(
            id=pk,
            kind=media.kind,
            uploaded_by_id=media.uploaded_by_id,
            patient_id=media.patient_id,
            owner=None,
            taken_at=media.taken_at,
            file_name=media.file_name,
            content_type=media.content_type,
            size=media.size,
            width=media.width,
            height=media.height,
            idempotency_key=media.idempotency_key,
            created_at=datetime(2026, 12, 1, 9, 0, tzinfo=UTC),
        )
        self.rows[pk] = row
        return row, True

    def set_file_name(self, media_id: int, file_name: str) -> None:
        self.rows[media_id] = replace(self.rows[media_id], file_name=file_name)

    def of_owner(self, owner: MediaOwner) -> Sequence[MediaRecord]:
        key = (OwnerKind(owner.kind), owner.object_id)
        return [
            r
            for pk, r in sorted(self.rows.items())
            if pk not in self.inactive and r.owner and (r.owner.kind, r.owner.object_id) == key
        ]

    def attached_of_patient(self, patient_id: int) -> Sequence[MediaRecord]:
        return [
            r
            for pk, r in sorted(self.rows.items(), reverse=True)
            if pk not in self.inactive and r.owner and r.patient_id == patient_id
        ]

    def attach(self, media_ids: Sequence[int], owner: MediaOwner) -> None:
        for pk in media_ids:
            row = self.rows[pk]
            self.rows[pk] = replace(
                row, owner=MediaOwner(OwnerKind(owner.kind), owner.object_id, row.patient_id)
            )

    def set_thumbnail(self, media_id: int, thumbnail_name: str) -> None:
        self.rows[media_id] = replace(self.rows[media_id], thumbnail_name=thumbnail_name)

    # Test helpers ------------------------------------------------------------------------

    def put(self, record: MediaRecord) -> MediaRecord:
        self.rows[record.id] = record
        return record


class FakeThumbnailQueue:
    """Remembers the queued ids; ``run`` stands in for the Celery worker."""

    def __init__(self) -> None:
        self.queued: list[int] = []

    def make_thumbnail(self, media_id: int) -> None:
        self.queued.append(media_id)


class InMemorySensorImageRepository:
    def __init__(self) -> None:
        self.rows: dict[int, SensorImageRecord] = {}
        self.closed: set[int] = set()
        self.taken: dict[int, datetime] = {}  # image id -> when it was first taken
        self._ids = count(1)

    def by_export(self, clinic_id: int, export_id: str) -> int | None:
        for row in self.rows.values():
            if (row.clinic_id, row.export_id) == (clinic_id, export_id):
                return row.id
        return None

    def create(self, image: NewSensorImage) -> tuple[int, bool]:
        earlier = self.by_export(image.clinic_id, image.export_id)
        if earlier is not None:
            return earlier, False
        pk = next(self._ids)
        self.rows[pk] = SensorImageRecord(**asdict(image), id=pk)
        return pk, True

    def get(self, image_id: int) -> SensorImageRecord | None:
        return None if image_id in self.closed else self.rows.get(image_id)

    def waiting(
        self, clinic_ids: Collection[int], since: datetime, limit: int
    ) -> Sequence[SensorImageRecord]:
        found = [r for r in self._open() if r.clinic_id in clinic_ids and r.received_at > since]
        return sorted(found, key=lambda r: (r.received_at, r.id), reverse=True)[:limit]

    def received_before(self, when: datetime) -> Sequence[SensorImageRecord]:
        return [r for r in self._open() if r.received_at <= when]

    def close(self, image_id: int) -> None:
        self.closed.add(image_id)
        self.rows[image_id] = replace(
            self.rows[image_id], label="", file_name="", thumbnail_name=""
        )

    def mark_taken(self, image_id: int, at: datetime) -> None:
        self.taken.setdefault(image_id, at)

    def taken_since(
        self, clinic_id: int, since: datetime | None, limit: int
    ) -> Sequence[TakenSensorImage]:
        found = sorted(
            (at, pk)
            for pk, at in self.taken.items()
            if self.rows[pk].clinic_id == clinic_id and (since is None or at >= since)
        )
        return [TakenSensorImage(self.rows[pk].export_id, at) for at, pk in found[:limit]]

    def _open(self) -> list[SensorImageRecord]:
        return [r for pk, r in self.rows.items() if pk not in self.closed]
