"""ORM adapter of the sensor image repository port."""

from collections.abc import Collection, Sequence
from dataclasses import fields
from datetime import datetime

from django.db import IntegrityError, transaction

from apps.media.application.records import (
    NewSensorImage,
    SensorImageRecord,
    TakenSensorImage,
)
from apps.media.models import SensorImage

# The record's names of the two file columns.
COLUMNS = {"file_name": "file", "thumbnail_name": "thumbnail"}


def _record(row: SensorImage) -> SensorImageRecord:
    return SensorImageRecord(
        **{f.name: getattr(row, COLUMNS.get(f.name, f.name)) for f in fields(SensorImageRecord)}
    )


class OrmSensorImageRepository:
    def by_export(self, clinic_id: int, export_id: str) -> int | None:
        rows = SensorImage.all_objects.filter(clinic_id=clinic_id, export_id=export_id)
        return rows.values_list("pk", flat=True).first()

    def create(self, image: NewSensorImage) -> tuple[int, bool]:
        values = {
            COLUMNS.get(f.name, f.name): getattr(image, f.name) for f in fields(NewSensorImage)
        }
        try:
            with transaction.atomic():  # a savepoint: the outer transaction survives a clash
                return SensorImage.objects.create(**values).pk, True
        except IntegrityError:
            existing = self.by_export(image.clinic_id, image.export_id)
            if existing is None:
                raise
            return existing, False

    def get(self, image_id: int) -> SensorImageRecord | None:
        row = SensorImage.objects.filter(pk=image_id).first()
        return _record(row) if row else None

    def waiting(
        self, clinic_ids: Collection[int], since: datetime, limit: int
    ) -> Sequence[SensorImageRecord]:
        rows = SensorImage.objects.filter(clinic_id__in=clinic_ids, received_at__gt=since)
        return [_record(row) for row in rows.order_by("-received_at", "-pk")[:limit]]

    def received_before(self, when: datetime) -> Sequence[SensorImageRecord]:
        rows = SensorImage.objects.filter(received_at__lte=when).order_by("pk")
        return [_record(row) for row in rows]

    def close(self, image_id: int) -> None:
        row = SensorImage.objects.filter(pk=image_id).first()
        if row is None:
            return
        row.label = row.file = row.thumbnail = ""
        row.is_active = False
        row.save(update_fields=["label", "file", "thumbnail", "is_active"])

    def mark_taken(self, image_id: int, at: datetime) -> None:
        with transaction.atomic():
            rows = SensorImage.all_objects.select_for_update()
            row = rows.filter(pk=image_id, taken_at__isnull=True).first()
            if row is not None:
                row.taken_at = at
                row.save(update_fields=["taken_at"])

    def taken_since(
        self, clinic_id: int, since: datetime | None, limit: int
    ) -> Sequence[TakenSensorImage]:
        rows = SensorImage.all_objects.filter(clinic_id=clinic_id, taken_at__isnull=False)
        if since is not None:
            rows = rows.filter(taken_at__gte=since)
        rows = rows.order_by("taken_at", "pk").values_list("export_id", "taken_at")
        return [TakenSensorImage(*row) for row in rows[:limit]]
