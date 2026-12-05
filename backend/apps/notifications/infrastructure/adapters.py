"""Adapters of the ``Translator`` and ``PushQueue`` ports."""

from collections.abc import Sequence

from django.utils import translation


class DjangoTranslator:
    """Translates with the project's gettext catalogues (``locale/ar``)."""

    def translate(self, message: str, language: str) -> str:
        with translation.override(language):
            return translation.gettext(message)


class CeleryPushQueue:
    """One Celery task per notification, so one failed push never holds up the others."""

    def enqueue(self, notification_ids: Sequence[int]) -> None:
        from apps.notifications.tasks import send_push

        for notification_id in notification_ids:
            send_push.delay(notification_id)
