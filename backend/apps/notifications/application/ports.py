"""Ports of the notifications module. Adapters: ``infrastructure/``; fakes: ``testing/``.

The push tokens and each user's language belong to accounts (``DeviceToken``); they are read
through accounts' ``DeviceTokens`` service and dead tokens are dropped through its
``ForgetDeviceTokens`` service, behind the ``DeviceTokenReader`` and ``DeadTokenRemover``
ports below (the container passes them in).
"""

from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from datetime import datetime
from typing import Protocol, runtime_checkable

from apps.core.application.ports import Clock, UnitOfWork
from apps.notifications.domain.notification import NewNotification

from .dtos import NotificationDTO

__all__ = [
    "Clock",
    "DeadTokenRemover",
    "DeviceTokenReader",
    "NotificationRepository",
    "PushFailed",
    "PushQueue",
    "PushResult",
    "PushSender",
    "Translator",
    "UnitOfWork",
]


@runtime_checkable
class NotificationRepository(Protocol):
    """The notification rows. Every read and write names the recipient, so one user never
    reaches another user's rows."""

    def create(self, rows: Sequence[NewNotification]) -> list[int]:
        """Store the rows; their ids, in order."""
        ...

    def get(self, notification_id: int) -> NotificationDTO | None: ...

    def of_user(self, user_id: int, *, offset: int, limit: int) -> Sequence[NotificationDTO]:
        """The user's notifications, newest first."""
        ...

    def count_of(self, user_id: int) -> int: ...

    def unread_count(self, user_id: int) -> int: ...

    def mark_read(self, user_id: int, ids: Sequence[int] | None, read_at: datetime) -> int:
        """Mark the user's unread notifications with these ids (all of them for ``None``) as
        read; ids of other users' rows are ignored. Returns how many changed."""
        ...


@runtime_checkable
class DeviceTokenReader(Protocol):
    def tokens_of(self, user_id: int) -> Sequence[str]: ...

    def languages_of(self, user_ids: Sequence[int]) -> Mapping[int, str]:
        """The app language of each user's phone; users without a phone are left out."""
        ...


@runtime_checkable
class DeadTokenRemover(Protocol):
    def execute(self, tokens: Sequence[str]) -> int: ...


@runtime_checkable
class Translator(Protocol):
    def translate(self, message: str, language: str) -> str:
        """The message in that language (``gettext``), unchanged when it has no translation."""
        ...


@runtime_checkable
class PushQueue(Protocol):
    def enqueue(self, notification_ids: Sequence[int]) -> None:
        """Send the push of each notification in the background (a Celery task)."""
        ...


class PushFailed(Exception):
    """The push could not be sent (Firebase refused or could not be reached)."""


@dataclass(frozen=True, slots=True)
class PushResult:
    sent: int
    dead_tokens: tuple[str, ...] = ()


@runtime_checkable
class PushSender(Protocol):
    @property
    def enabled(self) -> bool:
        """False when no Firebase credentials are set (development): push is skipped."""
        ...

    def send(
        self, tokens: Sequence[str], title: str, body: str, data: Mapping[str, str]
    ) -> PushResult:
        """Send one push message to the phones (Firebase Cloud Messaging). Raises
        ``PushFailed`` when no phone could be reached for a reason other than a dead token;
        the notification row stays (SYS-03)."""
        ...
