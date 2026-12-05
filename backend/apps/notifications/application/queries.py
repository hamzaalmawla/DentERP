"""Notifications query services. A user reads only their own notifications (design section 8):
every read is filtered by the actor's user id."""

from apps.core.application.dtos import Actor

from .dtos import NotificationPage
from .ports import NotificationRepository

DEFAULT_PAGE_SIZE = 20
MAX_PAGE_SIZE = 100


class NotificationQueries:
    def __init__(self, notifications: NotificationRepository) -> None:
        self._notifications = notifications

    def page(
        self, actor: Actor, page: int = 1, page_size: int = DEFAULT_PAGE_SIZE
    ) -> NotificationPage:
        """ST-14, SV-14: the user's notifications, newest first, with the unread count."""
        page = max(page, 1)
        page_size = min(max(page_size, 1), MAX_PAGE_SIZE)
        user_id = actor.user_id
        items = self._notifications.of_user(user_id, offset=(page - 1) * page_size, limit=page_size)
        return NotificationPage(
            items=tuple(items),
            count=self._notifications.count_of(user_id),
            unread_count=self._notifications.unread_count(user_id),
            page=page,
            page_size=page_size,
        )

    def unread_count(self, user_id: int) -> int:
        """US-24: the badge on the home screen."""
        return self._notifications.unread_count(user_id)
