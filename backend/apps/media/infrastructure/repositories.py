"""ORM adapter of the media repository port."""

from collections.abc import Sequence

from django.db import IntegrityError, transaction

from apps.media.application.dtos import MediaKind, MediaOwner, OwnerKind
from apps.media.application.records import MediaRecord, NewMedia
from apps.media.models import MediaFile


def media_record(row: MediaFile) -> MediaRecord:
    owner = None
    if row.owner_kind:
        owner = MediaOwner(OwnerKind(row.owner_kind), row.owner_id, row.patient_id)
    return MediaRecord(
        id=row.pk,
        kind=MediaKind(row.kind),
        uploaded_by_id=row.uploaded_by_id,
        patient_id=row.patient_id,
        owner=owner,
        taken_at=row.taken_at,
        file_name=row.file,
        content_type=row.content_type,
        size=row.size,
        width=row.width,
        height=row.height,
        idempotency_key=row.idempotency_key,
        created_at=row.created_at,
        thumbnail_name=row.thumbnail,
    )


class OrmMediaRepository:
    def get(self, media_id: int) -> MediaRecord | None:
        row = MediaFile.objects.filter(pk=media_id).first()
        return media_record(row) if row else None

    def get_many(self, media_ids: Sequence[int], *, lock: bool = False) -> Sequence[MediaRecord]:
        rows = MediaFile.objects.filter(pk__in=list(media_ids))
        if lock:
            rows = rows.select_for_update().order_by("pk")
        return [media_record(row) for row in rows]

    def by_idempotency_key(self, uploaded_by_id: int, key: str) -> MediaRecord | None:
        # Deactivated files count too: a key is never used twice.
        row = MediaFile.all_objects.filter(uploaded_by_id=uploaded_by_id, idempotency_key=key)
        row = row.first()
        return media_record(row) if row else None

    def create(self, media: NewMedia) -> tuple[MediaRecord, bool]:
        try:
            with transaction.atomic():  # a savepoint: the outer transaction survives a clash
                row = MediaFile.objects.create(
                    kind=media.kind.value,
                    uploaded_by_id=media.uploaded_by_id,
                    patient_id=media.patient_id,
                    taken_at=media.taken_at,
                    file=media.file_name,
                    content_type=media.content_type,
                    size=media.size,
                    width=media.width,
                    height=media.height,
                    idempotency_key=media.idempotency_key,
                )
        except IntegrityError:
            existing = self.by_idempotency_key(media.uploaded_by_id, media.idempotency_key)
            if existing is None:
                raise
            return existing, False
        return media_record(row), True

    def set_file_name(self, media_id: int, file_name: str) -> None:
        row = MediaFile.objects.get(pk=media_id)
        row.file = file_name
        row.save(update_fields=["file"])

    def of_owner(self, owner: MediaOwner) -> Sequence[MediaRecord]:
        rows = MediaFile.objects.filter(
            owner_kind=OwnerKind(owner.kind).value, owner_id=owner.object_id
        )
        return [media_record(row) for row in rows.order_by("created_at", "pk")]

    def attached_of_patient(self, patient_id: int) -> Sequence[MediaRecord]:
        rows = MediaFile.objects.filter(patient_id=patient_id).exclude(owner_kind="")
        return [media_record(row) for row in rows.order_by("-created_at", "-pk")]

    def attach(self, media_ids: Sequence[int], owner: MediaOwner) -> None:
        for row in MediaFile.objects.filter(pk__in=list(media_ids)):
            row.owner_kind = OwnerKind(owner.kind).value
            row.owner_id = owner.object_id
            row.save(update_fields=["owner_kind", "owner_id"])

    def set_thumbnail(self, media_id: int, thumbnail_name: str) -> None:
        row = MediaFile.objects.get(pk=media_id)
        row.thumbnail = thumbnail_name
        row.save(update_fields=["thumbnail"])
