"""What the notifications module gives other modules (P0.5 contract). Frozen dataclasses only."""

from dataclasses import dataclass
from datetime import datetime
from enum import StrEnum

from apps.core.application.dtos import NotificationTarget

__all__ = ["NotificationDTO", "NotificationPage", "NotificationTarget", "PushOutcome"]


@dataclass(frozen=True, slots=True)
class NotificationDTO:
    """One notification of one recipient, with the text in the recipient's language."""

    id: int
    recipient_id: int
    type: str
    title: str
    body: str
    created_at: datetime
    target: NotificationTarget | None = None
    read_at: datetime | None = None


@dataclass(frozen=True, slots=True)
class NotificationPage:
    """``GET /notifications/``: one page of the user's notifications, newest first."""

    items: tuple[NotificationDTO, ...]
    count: int
    unread_count: int
    page: int
    page_size: int


class PushOutcome(StrEnum):
    SENT = "sent"
    SKIPPED = "skipped"  # no Firebase credentials (development)
    NO_DEVICE = "no_device"
    NOT_FOUND = "not_found"
    FAILED = "failed"  # logged; the notification row stays
