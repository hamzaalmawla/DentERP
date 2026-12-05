"""Builds the notifications services with their real adapters (design section 5)."""

from django.conf import settings

from apps.accounts import container as accounts
from apps.core import container as core

from .application.facade import NotificationsFacade, NotificationsFacadeService
from .application.ports import PushSender
from .application.queries import NotificationQueries
from .application.services import MarkRead, SendNotification, SendPush
from .infrastructure.adapters import CeleryPushQueue, DjangoTranslator
from .infrastructure.push import DisabledPushSender, FirebasePushSender
from .infrastructure.repositories import OrmNotificationRepository


def facade() -> NotificationsFacade:
    """The ``Notifier`` other modules' containers pass to their services."""
    return NotificationsFacadeService(send=send_notification(), queries=queries())


def push_sender() -> PushSender:
    """Firebase when ``FIREBASE_CREDENTIALS_FILE`` is set; otherwise push is skipped
    (development)."""
    credentials_file = settings.FIREBASE_CREDENTIALS_FILE
    if not credentials_file:
        return DisabledPushSender()
    return FirebasePushSender(credentials_file)


def send_notification() -> SendNotification:
    return SendNotification(
        OrmNotificationRepository(),
        accounts.device_tokens(),
        DjangoTranslator(),
        CeleryPushQueue(),
        core.unit_of_work(),
    )


def send_push() -> SendPush:
    return SendPush(
        OrmNotificationRepository(),
        accounts.device_tokens(),
        accounts.forget_device_tokens(),
        push_sender(),
    )


def mark_read() -> MarkRead:
    return MarkRead(OrmNotificationRepository(), core.clock(), core.unit_of_work())


def queries() -> NotificationQueries:
    return NotificationQueries(OrmNotificationRepository())
