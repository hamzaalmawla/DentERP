"""A notification row before it is stored, and how its target and text are written."""

import re
from collections.abc import Mapping
from dataclasses import dataclass
from typing import Any

from apps.core.application.dtos import NotificationTarget

MAX_TITLE_LENGTH = 200
MAX_BODY_LENGTH = 1000

# A patient's file number (``2026-000013``) that is not part of a longer number.
_FILE_NUMBER = re.compile(r"(?<![0-9])[0-9]{4}-[0-9]{6,}(?![0-9])")


@dataclass(frozen=True, slots=True)
class NewNotification:
    """One recipient's copy of an event, already in their language."""

    recipient_id: int
    type: str
    title: str
    body: str
    target: NotificationTarget | None = None


def encode_target(target: NotificationTarget | None) -> str:
    """``NotificationTarget("case", 123)`` → ``"case:123"`` (design section 9); empty for none."""
    return "" if target is None else f"{target.kind}:{target.object_id}"


def decode_target(value: str) -> NotificationTarget | None:
    kind, sep, object_id = value.partition(":")
    if not sep or not kind or not object_id:
        return None
    return NotificationTarget(kind, int(object_id) if object_id.isdigit() else object_id)


class _Params(dict):
    """Placeholders the service did not send are left empty instead of failing."""

    def __missing__(self, key: str) -> str:
        return ""


def localize(params: Mapping[str, Any] | None, language: str) -> dict[str, Any]:
    """The params with each ``<name>_ar`` / ``<name>_en`` pair also given as ``<name>`` in the
    recipient's language (for example ``step_name``), the other language when it is empty."""
    values = dict(params or {})
    for key in list(values):
        stem, sep, suffix = key.rpartition("_")
        if sep and suffix == language and stem not in values:
            other = values.get(f"{stem}_{'en' if language == 'ar' else 'ar'}", "")
            values[stem] = values[key] or other
    return values


def fill(template: str, params: Mapping[str, Any] | None) -> str:
    """Fill a translated text's ``%(name)s`` placeholders; a broken template is shown as is."""
    try:
        return template % _Params(params or {})
    except (TypeError, ValueError):
        return template


def clip(text: str, limit: int) -> str:
    text = " ".join(text.split())
    return text if len(text) <= limit else text[: limit - 1] + "…"


def isolate_file_numbers(text: str) -> str:
    """The text with each patient file number given its own direction (Unicode FSI and PDI).

    A phone draws a push itself, and in an Arabic sentence it would draw ``2026-000013`` as
    ``000013-2026``. Only for showing: the stored text keeps the plain number.
    """
    return _FILE_NUMBER.sub("\u2068\\g<0>\u2069", text)
