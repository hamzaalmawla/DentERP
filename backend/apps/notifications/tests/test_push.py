"""The Firebase adapter, with firebase-admin's send call replaced: which tokens are dead, and
when a push counts as failed."""

from types import SimpleNamespace

import pytest
from firebase_admin import exceptions, messaging

from apps.notifications.application.ports import PushFailed
from apps.notifications.infrastructure import push
from apps.notifications.infrastructure.push import FirebasePushSender


def _result(success: bool, error: Exception | None = None):
    return SimpleNamespace(success=success, exception=error)


@pytest.fixture
def firebase(monkeypatch):
    """Records each multicast and answers with ``firebase.results``."""
    state = SimpleNamespace(messages=[], results=[], raises=None)

    def send_each_for_multicast(message, app=None):
        state.messages.append(message)
        if state.raises:
            raise state.raises
        return SimpleNamespace(
            responses=state.results, success_count=sum(r.success for r in state.results)
        )

    monkeypatch.setattr(messaging, "send_each_for_multicast", send_each_for_multicast)
    monkeypatch.setattr(FirebasePushSender, "_app", lambda self: None)
    return state


def send(tokens=("a", "b")):
    return FirebasePushSender("creds.json").send(list(tokens), "Title", "Body", {"type": "x"})


def test_one_message_to_every_phone(firebase):
    firebase.results = [_result(True), _result(True)]

    result = send()

    assert (result.sent, result.dead_tokens) == (2, ())
    [message] = firebase.messages
    assert message.tokens == ["a", "b"]
    assert (message.notification.title, message.notification.body) == ("Title", "Body")
    assert message.data == {"type": "x"}


def test_what_android_and_a_browser_get(firebase):
    firebase.results = [_result(True)]

    send(tokens=("a",))

    encoded = messaging._MessagingService.encode_message(
        messaging.Message(
            token="a",
            notification=firebase.messages[0].notification,
            android=firebase.messages[0].android,
            webpush=firebase.messages[0].webpush,
        )
    )
    assert encoded["android"] == {"priority": "high"}
    assert encoded["webpush"] == {
        "headers": {"Urgency": "high"},
        "notification": {"icon": push.WEB_ICON},
    }


def test_unregistered_tokens_are_reported_dead(firebase):
    firebase.results = [
        _result(False, messaging.UnregisteredError("gone")),
        _result(True),
    ]

    result = send()

    assert (result.sent, result.dead_tokens) == (1, ("a",))


def test_only_dead_tokens_is_not_a_failure(firebase):
    firebase.results = [
        _result(False, messaging.UnregisteredError("gone")),
        _result(False, messaging.SenderIdMismatchError("other project")),
    ]

    assert send().dead_tokens == ("a", "b")


def test_no_phone_reached_for_another_reason_fails(firebase):
    firebase.results = [
        _result(False, exceptions.UnavailableError("FCM down")),
        _result(False, messaging.UnregisteredError("gone")),
    ]

    with pytest.raises(PushFailed, match="FCM down"):
        send()


def test_a_firebase_error_fails(firebase):
    firebase.raises = ValueError("bad credentials")

    with pytest.raises(PushFailed, match="bad credentials"):
        send()


def test_no_tokens_sends_nothing(firebase):
    assert send(tokens=()).sent == 0
    assert firebase.messages == []


def test_the_disabled_sender_sends_nothing():
    sender = push.DisabledPushSender()

    assert sender.enabled is False
    assert sender.send(["a"], "t", "b", {}).sent == 0
