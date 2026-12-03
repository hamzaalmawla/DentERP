"""Until P1.10 the notifications facade only logs what it would send (P1.4), so the services
that notify (diagnosis submit, approve, return) work; the unread count is not built yet."""

import logging

import pytest

from apps.core.application.dtos import NotificationTarget
from apps.notifications.container import facade


def test_notify_logs_and_sends_nothing(caplog):
    with caplog.at_level(logging.INFO, logger="apps.notifications.application.facade"):
        result = facade().notify(
            [5], "diagnosis_submitted", "t", "b", {"x": 1}, NotificationTarget("diagnosis", 3)
        )

    assert result is None
    assert "diagnosis_submitted" in caplog.text
    assert "P1.10" in caplog.text


def test_the_unread_count_is_not_built_yet():
    with pytest.raises(NotImplementedError):
        facade().unread_count(5)
