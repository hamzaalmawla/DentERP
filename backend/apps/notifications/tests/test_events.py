"""SYS-03: every Release 1 event is sent by a service, has its texts, and reads in Arabic.

The events come from SYS-03; each maps to the notification type its service sends
(``domain.events.RELEASE_1_EVENTS``). "Wired" means a module's application services pass that
type to the ``Notifier``; each module's own service tests check who receives it.
"""

import re
from pathlib import Path

import pytest
from django.utils import translation

from apps.core.application.dtos import NotificationTarget
from apps.notifications.domain.events import EVENT_TEXTS, RELEASE_1_EVENTS, texts_for
from apps.notifications.domain.notification import decode_target, encode_target, fill, localize

APPS = Path(__file__).resolve().parents[2]

# SYS-03, word for word: the events Release 1 must notify.
SYS_03 = [
    "diagnosis submitted",
    "diagnosis approved",
    "diagnosis returned",
    "step submitted",
    "step approved",
    "step returned",
    "referral received",
    "referral accepted",
    "referral rejected",
    "referral completed",
    "patient assigned",
    "patient transferred",
    pytest.param(
        "ticket opened", marks=pytest.mark.skip(reason="P1.9 maintenance is not merged yet")
    ),
    pytest.param(
        "ticket resolved", marks=pytest.mark.skip(reason="P1.9 maintenance is not merged yet")
    ),
]


def _sent_types() -> set[str]:
    """The notification types the modules' services send: the event name passed next to a
    ``notifier`` (or to their ``_notify…`` helper) in ``application/services.py``."""
    found = set()
    for path in APPS.glob("*/application/services.py"):
        source = path.read_text(encoding="utf-8")
        if "notif" not in source:
            continue
        found.update(re.findall(r'^\s+"([a-z]+_[a-z_]+)",\s*$', source, re.MULTILINE))
        found.update(re.findall(r'_notify\w*\([^)]*?"([a-z]+_[a-z_]+)"', source, re.DOTALL))
    return found


@pytest.mark.parametrize("event", SYS_03)
def test_every_release_1_event_is_wired(event):
    types = RELEASE_1_EVENTS[event]
    sent = _sent_types()

    for type in types:
        assert type in sent, f"{event}: no service sends {type!r}"
        assert type in EVENT_TEXTS, f"{event}: {type!r} has no title and body"


def test_the_list_has_every_sys03_event_and_nothing_else():
    listed = {p if isinstance(p, str) else p.values[0] for p in SYS_03}
    assert set(RELEASE_1_EVENTS) <= listed
    pending = {"ticket opened", "ticket resolved"}  # P1.9
    assert listed - set(RELEASE_1_EVENTS) <= pending


@pytest.mark.parametrize("type", sorted(EVENT_TEXTS))
def test_each_text_is_translated_into_arabic(type):
    texts = EVENT_TEXTS[type]
    with translation.override("ar"):
        title, body = translation.gettext(texts.title), translation.gettext(texts.body)

    assert title != texts.title
    assert body != texts.body
    # The Arabic text keeps the same placeholders as the English one.
    assert set(re.findall(r"%\((\w+)\)s", body)) == set(re.findall(r"%\((\w+)\)s", texts.body))


def test_texts_only_for_the_keys_their_services_send():
    assert texts_for(
        "step_approved", "notifications.step_approved.title", "notifications.step_approved.body"
    )
    assert texts_for("step_approved", "other.title", "notifications.step_approved.body") is None
    assert texts_for("unknown", "notifications.unknown.title", "notifications.unknown.body") is None


class TestTarget:
    def test_round_trip(self):
        assert encode_target(NotificationTarget("case", 123)) == "case:123"
        assert decode_target("case:123") == NotificationTarget("case", 123)
        assert encode_target(None) == ""
        assert decode_target("") is None
        assert decode_target("broken") is None


class TestFill:
    def test_missing_placeholders_are_empty_and_a_broken_template_is_kept(self):
        assert fill("%(a)s-%(b)s", {"a": 1}) == "1-"
        assert fill("100%", {}) == "100%"

    def test_localize_picks_the_recipients_language(self):
        params = {"step_name_ar": "الحفر", "step_name_en": ""}

        assert localize(params, "ar")["step_name"] == "الحفر"
        assert localize(params, "en")["step_name"] == "الحفر"  # no English name: the Arabic one
        assert localize({"step_name": "x", "step_name_ar": "y"}, "ar")["step_name"] == "x"
