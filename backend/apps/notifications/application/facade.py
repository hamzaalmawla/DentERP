"""The notifications module's public functions (P0.5 contract, docs/contracts.md).

``notify`` is core's ``Notifier`` port: other modules' services receive the ``Notifier`` from
their container and never depend on this module directly. Those services call it after their
own transaction commits, so a failure here is logged and never undoes their work.
"""

import logging
from collections.abc import Mapping, Sequence
from typing import TYPE_CHECKING, Any, Protocol, runtime_checkable

from apps.core.application.dtos import NotificationTarget
from apps.core.application.ports import Notifier

if TYPE_CHECKING:
    from .queries import NotificationQueries
    from .services import SendNotification

logger = logging.getLogger(__name__)


@runtime_checkable
class NotificationsFacade(Notifier, Protocol):
    def unread_count(self, user_id: int) -> int:
        """The user's unread notifications (the badge in the app)."""
        ...


class NotificationsFacadeService:
    """The notifications facade the container hands out (P1.10): a row per recipient in their
    language, then a push through Celery."""

    def __init__(self, *, send: "SendNotification", queries: "NotificationQueries") -> None:
        self._send = send
        self._queries = queries

    def notify(
        self,
        recipient_ids: Sequence[int],
        type: str,
        title_key: str,
        body_key: str,
        params: Mapping[str, Any] | None = None,
        target: NotificationTarget | None = None,
    ) -> None:
        try:
            self._send.execute(recipient_ids, type, title_key, body_key, params, target)
        except Exception:
            # The caller's change is already committed (it notifies after the commit).
            logger.exception("Notification %s to %s was not stored.", type, list(recipient_ids))

    def unread_count(self, user_id: int) -> int:
        return self._queries.unread_count(user_id)
