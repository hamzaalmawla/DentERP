"""ORM adapter of the ``NotificationRepository`` port."""

from collections.abc import Sequence
from datetime import datetime

from django.utils import timezone

from apps.notifications.application.dtos import NotificationDTO
from apps.notifications.domain.notification import NewNotification, decode_target, encode_target
from apps.notifications.models import Notification


def _dto(row: Notification) -> NotificationDTO:
    return NotificationDTO(
        id=row.pk,
        recipient_id=row.recipient_id,
        type=row.type,
        title=row.title,
        body=row.body,
        created_at=row.created_at,
        target=decode_target(row.target),
        read_at=row.read_at,
    )


class OrmNotificationRepository:
    def create(self, rows: Sequence[NewNotification]) -> list[int]:
        created = Notification.objects.bulk_create(
            Notification(
                recipient_id=row.recipient_id,
                type=row.type,
                title=row.title,
                body=row.body,
                target=encode_target(row.target),
            )
            for row in rows
        )
        return [row.pk for row in created]

    def get(self, notification_id: int) -> NotificationDTO | None:
        row = Notification.objects.filter(pk=notification_id).first()
        return None if row is None else _dto(row)

    def of_user(self, user_id: int, *, offset: int, limit: int) -> Sequence[NotificationDTO]:
        rows = Notification.objects.filter(recipient_id=user_id).order_by("-created_at", "-pk")
        return [_dto(row) for row in rows[offset : offset + limit]]

    def count_of(self, user_id: int) -> int:
        return Notification.objects.filter(recipient_id=user_id).count()

    def unread_count(self, user_id: int) -> int:
        return Notification.objects.filter(recipient_id=user_id, read_at__isnull=True).count()

    def mark_read(self, user_id: int, ids: Sequence[int] | None, read_at: datetime) -> int:
        rows = Notification.objects.filter(recipient_id=user_id, read_at__isnull=True)
        if ids is not None:
            rows = rows.filter(pk__in=ids)
        # QuerySet.update skips save(): set updated_at here (core.BaseModel).
        return rows.update(read_at=read_at, updated_at=timezone.now())
