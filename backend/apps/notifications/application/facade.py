"""The notifications module's public functions (P0.5 contract, docs/contracts.md).

``notify`` is core's ``Notifier`` port: other modules' services receive the ``Notifier`` from
their container and never depend on this module directly. P1.10 makes the container's
``notifier()`` return the real adapter (a row per recipient, then a push through Celery).
"""

import logging
from collections.abc import Mapping, Sequence
from typing import Any, Protocol, runtime_checkable

from apps.core.application.dtos import NotificationTarget
from apps.core.application.ports import Notifier

logger = logging.getLogger(__name__)


@runtime_checkable
class NotificationsFacade(Notifier, Protocol):
    def unread_count(self, user_id: int) -> int:
        """The user's unread notifications (the badge in the app)."""
        ...


class NotificationsFacadeService:
    """The notifications facade the container hands out. Built in P1.10.

    Until then ``notify`` only logs the notification (P1.4), so the services that send one
    (diagnosis submit, approve, return) work; ``unread_count`` is not built yet.
    """

    def notify(
        self,
        recipient_ids: Sequence[int],
        type: str,
        title_key: str,
        body_key: str,
        params: Mapping[str, Any] | None = None,
        target: NotificationTarget | None = None,
    ) -> None:
        logger.info(
            "Notification %s to %s not sent: notifications are built in P1.10 (target %s).",
            type,
            list(recipient_ids),
            target,
        )

    def unread_count(self, user_id: int) -> int:
        raise NotImplementedError
