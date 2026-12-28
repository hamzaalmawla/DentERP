"""Notifications use cases: one class per use case, built in ``container.py`` (design section 5).

- ``SendNotification`` (SYS-03): one row per recipient, in the recipient's language; the push
  goes out in the background after the rows are committed.
- ``SendPush``: the Celery task's use case. Push failures are logged and the row stays; tokens
  Firebase reports dead are dropped. Without Firebase credentials push is skipped.
- ``MarkRead`` (ST-14, SV-14): the user marks their own notifications read, by ids or all.
"""

import logging
from collections.abc import Mapping, Sequence
from dataclasses import dataclass
from typing import Any

from apps.core.application.dtos import Actor, NotificationTarget
from apps.notifications.domain.events import texts_for
from apps.notifications.domain.notification import (
    MAX_BODY_LENGTH,
    MAX_TITLE_LENGTH,
    NewNotification,
    clip,
    encode_target,
    fill,
    isolate_file_numbers,
    localize,
)

from .dtos import PushOutcome
from .ports import (
    Clock,
    DeadTokenRemover,
    DeviceTokenReader,
    NotificationRepository,
    PushFailed,
    PushQueue,
    PushSender,
    Translator,
    UnitOfWork,
)

logger = logging.getLogger(__name__)

# The language of a user without a registered phone: the system's first language.
DEFAULT_LANGUAGE = "ar"


class SendNotification:
    """SYS-03: store the event for each recipient, then queue its push after the commit."""

    def __init__(
        self,
        notifications: NotificationRepository,
        devices: DeviceTokenReader,
        translator: Translator,
        push: PushQueue,
        uow: UnitOfWork,
    ) -> None:
        self._notifications = notifications
        self._devices = devices
        self._translator = translator
        self._push = push
        self._uow = uow

    def execute(
        self,
        recipient_ids: Sequence[int],
        type: str,
        title_key: str,
        body_key: str,
        params: Mapping[str, Any] | None = None,
        target: NotificationTarget | None = None,
    ) -> list[int]:
        """The ``Notifier`` port's call, with the same arguments; the new rows' ids."""
        recipients = sorted({int(pk) for pk in recipient_ids})
        if not recipients:
            return []
        texts = texts_for(type, title_key, body_key)
        if texts is None:
            logger.warning(
                "Notification type %s has no texts (keys %s, %s); its type is shown instead.",
                type,
                title_key,
                body_key,
            )
        languages = self._devices.languages_of(recipients)
        rows = []
        for recipient_id in recipients:
            language = languages.get(recipient_id, DEFAULT_LANGUAGE)
            values = localize(params, language)
            title = self._translator.translate(texts.title, language) if texts else type
            body = self._translator.translate(texts.body, language) if texts else ""
            rows.append(
                NewNotification(
                    recipient_id=recipient_id,
                    type=type,
                    title=clip(fill(title, values), MAX_TITLE_LENGTH),
                    body=clip(fill(body, values), MAX_BODY_LENGTH),
                    target=target,
                )
            )
        with self._uow:
            ids = self._notifications.create(rows)
            self._uow.on_commit(lambda: self._push.enqueue(ids))
        return ids


class SendPush:
    """Push one stored notification to its recipient's phones (run by a Celery task)."""

    def __init__(
        self,
        notifications: NotificationRepository,
        devices: DeviceTokenReader,
        dead_tokens: DeadTokenRemover,
        sender: PushSender,
    ) -> None:
        self._notifications = notifications
        self._devices = devices
        self._dead_tokens = dead_tokens
        self._sender = sender

    def execute(self, notification_id: int) -> PushOutcome:
        if not self._sender.enabled:
            logger.debug(
                "Push of notification %s skipped: no Firebase credentials.", notification_id
            )
            return PushOutcome.SKIPPED
        notification = self._notifications.get(notification_id)
        if notification is None:
            return PushOutcome.NOT_FOUND
        tokens = list(self._devices.tokens_of(notification.recipient_id))
        if not tokens:
            return PushOutcome.NO_DEVICE
        data = {
            "notification_id": str(notification.id),
            "type": notification.type,
            "target": encode_target(notification.target),
        }
        try:
            result = self._sender.send(
                tokens, notification.title, isolate_file_numbers(notification.body), data
            )
        except PushFailed as error:
            logger.warning("Push of notification %s failed: %s", notification_id, error)
            return PushOutcome.FAILED
        if result.dead_tokens:
            self._dead_tokens.execute(result.dead_tokens)
        return PushOutcome.SENT if result.sent else PushOutcome.NO_DEVICE


@dataclass(frozen=True, slots=True)
class MarkReadCommand:
    ids: tuple[int, ...] | None = None  # None: all of the user's notifications


class MarkRead:
    """ST-14, SV-14: the user marks their own notifications as read. Ids of other users'
    notifications change nothing."""

    def __init__(self, notifications: NotificationRepository, clock: Clock, uow: UnitOfWork):
        self._notifications = notifications
        self._clock = clock
        self._uow = uow

    def execute(self, actor: Actor, command: MarkReadCommand) -> int:
        ids = None if command.ids is None else sorted(set(command.ids))
        if ids == []:
            return 0
        with self._uow:
            return self._notifications.mark_read(actor.user_id, ids, self._clock.now())
