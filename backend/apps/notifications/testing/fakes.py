"""In-memory fakes: the notifications facade (core's ``FakeNotifier`` plus the unread count),
for other modules' service tests, and the module's own ports, for its service tests.

Services that only send notifications take core's ``FakeNotifier`` directly.
"""

import itertools
from collections.abc import Mapping, Sequence
from dataclasses import replace
from datetime import UTC, datetime

from apps.core.testing import FakeNotifier
from apps.notifications.application.dtos import NotificationDTO
from apps.notifications.application.ports import PushFailed, PushResult
from apps.notifications.domain.notification import NewNotification


class InMemoryNotificationsFacade(FakeNotifier):
    def __init__(self) -> None:
        super().__init__()
        self.read: dict[int, int] = {}  # user id → notifications marked read

    def unread_count(self, user_id: int) -> int:
        received = sum(1 for sent in self.sent if user_id in sent.recipient_ids)
        return received - self.read.get(user_id, 0)


class InMemoryNotificationRepository:
    def __init__(self) -> None:
        self.rows: dict[int, NotificationDTO] = {}
        self._ids = itertools.count(1)
        self._created = datetime(2026, 12, 1, 9, 0, tzinfo=UTC)

    def create(self, rows: Sequence[NewNotification]) -> list[int]:
        ids = []
        for row in rows:
            pk = next(self._ids)
            self.rows[pk] = NotificationDTO(
                id=pk,
                recipient_id=row.recipient_id,
                type=row.type,
                title=row.title,
                body=row.body,
                created_at=self._created.replace(second=pk % 60),
                target=row.target,
            )
            ids.append(pk)
        return ids

    def get(self, notification_id: int) -> NotificationDTO | None:
        return self.rows.get(notification_id)

    def _of(self, user_id: int) -> list[NotificationDTO]:
        return sorted(
            (n for n in self.rows.values() if n.recipient_id == user_id),
            key=lambda n: (n.created_at, n.id),
            reverse=True,
        )

    def of_user(self, user_id: int, *, offset: int, limit: int) -> Sequence[NotificationDTO]:
        return self._of(user_id)[offset : offset + limit]

    def count_of(self, user_id: int) -> int:
        return len(self._of(user_id))

    def unread_count(self, user_id: int) -> int:
        return sum(1 for n in self._of(user_id) if n.read_at is None)

    def mark_read(self, user_id: int, ids: Sequence[int] | None, read_at: datetime) -> int:
        marked = 0
        for n in self._of(user_id):
            if n.read_at is None and (ids is None or n.id in ids):
                self.rows[n.id] = replace(n, read_at=read_at)
                marked += 1
        return marked


class FakeDeviceTokens:
    """Each user's phones (newest first) and the language of their phone."""

    def __init__(self) -> None:
        self.tokens: dict[int, list[str]] = {}
        self.languages: dict[int, str] = {}
        self.forgotten: list[str] = []

    def add(self, user_id: int, token: str, language: str = "ar") -> None:
        self.tokens.setdefault(user_id, []).insert(0, token)
        self.languages[user_id] = language

    def tokens_of(self, user_id: int) -> Sequence[str]:
        return list(self.tokens.get(user_id, []))

    def languages_of(self, user_ids: Sequence[int]) -> Mapping[int, str]:
        return {pk: self.languages[pk] for pk in user_ids if pk in self.languages}

    def execute(self, tokens: Sequence[str]) -> int:
        """``ForgetDeviceTokens``: the ``DeadTokenRemover`` port."""
        count = 0
        for user_tokens in self.tokens.values():
            for token in tokens:
                if token in user_tokens:
                    user_tokens.remove(token)
                    self.forgotten.append(token)
                    count += 1
        return count


class FakeTranslator:
    """Translates through a small table: ``{(message, language): text}``."""

    def __init__(self, table: Mapping[tuple[str, str], str] | None = None) -> None:
        self.table = dict(table or {})

    def translate(self, message: str, language: str) -> str:
        return self.table.get((message, language), message)


class FakePushQueue:
    def __init__(self) -> None:
        self.queued: list[int] = []

    def enqueue(self, notification_ids: Sequence[int]) -> None:
        self.queued.extend(notification_ids)


class FakePushSender:
    """Records each push. ``fail`` makes every send raise; ``dead`` are tokens Firebase
    reports as gone."""

    def __init__(self, *, enabled: bool = True) -> None:
        self.enabled = enabled
        self.fail = False
        self.dead: set[str] = set()
        self.sent: list[tuple[tuple[str, ...], str, str, dict[str, str]]] = []

    def send(
        self, tokens: Sequence[str], title: str, body: str, data: Mapping[str, str]
    ) -> PushResult:
        if self.fail:
            raise PushFailed("Firebase is not reachable")
        self.sent.append((tuple(tokens), title, body, dict(data)))
        dead = tuple(t for t in tokens if t in self.dead)
        return PushResult(sent=len(tokens) - len(dead), dead_tokens=dead)
