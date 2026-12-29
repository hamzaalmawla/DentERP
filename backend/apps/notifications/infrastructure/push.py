"""Adapters of the ``PushSender`` port: Firebase Cloud Messaging (firebase-admin), and the one
used when no Firebase credentials are set (development), which sends nothing."""

import logging
import threading
from collections.abc import Mapping, Sequence

from apps.notifications.application.ports import PushFailed, PushResult

logger = logging.getLogger(__name__)

APP_NAME = "spu-dental"
# On the address of the web app, which is on the API's own domain.
WEB_ICON = "/app/icons/icon-192.png"
_app_lock = threading.Lock()


class DisabledPushSender:
    """No ``FIREBASE_CREDENTIALS_FILE``: notifications are stored, push is skipped."""

    enabled = False

    def send(
        self, tokens: Sequence[str], title: str, body: str, data: Mapping[str, str]
    ) -> PushResult:
        return PushResult(sent=0)


def _is_dead(error: Exception | None) -> bool:
    """Firebase says the token will never work again (the app was removed, or it belongs to
    another Firebase project)."""
    from firebase_admin import messaging

    return isinstance(error, messaging.UnregisteredError | messaging.SenderIdMismatchError)


class FirebasePushSender:
    """Sends through firebase-admin to every phone of the recipient in one multicast call."""

    enabled = True

    def __init__(self, credentials_file: str) -> None:
        self._credentials_file = credentials_file

    def _app(self):
        import firebase_admin
        from firebase_admin import credentials

        with _app_lock:
            try:
                return firebase_admin.get_app(APP_NAME)
            except ValueError:
                return firebase_admin.initialize_app(
                    credentials.Certificate(self._credentials_file), name=APP_NAME
                )

    def send(
        self, tokens: Sequence[str], title: str, body: str, data: Mapping[str, str]
    ) -> PushResult:
        from firebase_admin import messaging

        tokens = list(tokens)
        if not tokens:
            return PushResult(sent=0)
        message = messaging.MulticastMessage(
            tokens=tokens,
            notification=messaging.Notification(title=title, body=body),
            data=dict(data),
            android=messaging.AndroidConfig(priority="high"),
            # Read for the tokens of browsers only: delivered at once also to a sleeping phone,
            # with the app's icon. The title and body are the ones above.
            webpush=messaging.WebpushConfig(
                headers={"Urgency": "high"},
                notification=messaging.WebpushNotification(icon=WEB_ICON),
            ),
        )
        try:
            response = messaging.send_each_for_multicast(message, app=self._app())
        except Exception as error:  # credentials, network, Firebase errors
            raise PushFailed(str(error) or type(error).__name__) from error
        dead = tuple(
            token
            for token, result in zip(tokens, response.responses, strict=True)
            if not result.success and _is_dead(result.exception)
        )
        failed = [
            result.exception
            for result in response.responses
            if not result.success and not _is_dead(result.exception)
        ]
        if response.success_count == 0 and failed:
            raise PushFailed(str(failed[0]) or type(failed[0]).__name__)
        for error in failed:
            logger.warning("Push to one phone failed: %s", error)
        return PushResult(sent=response.success_count, dead_tokens=dead)
