"""Push notification devices (SYS-03): what a registered device must look like."""

from enum import StrEnum

from .errors import InvalidDeviceError

MAX_TOKEN_LENGTH = 512

# The languages the app runs in; notifications are written in the language of the user's phone
# (P1.10). Arabic first: it is the default for a phone that sends none of them.
DEVICE_LANGUAGES = ("ar", "en")
DEFAULT_DEVICE_LANGUAGE = "ar"


class DevicePlatform(StrEnum):
    ANDROID = "android"
    IOS = "ios"
    WEB = "web"  # the iPhone web app (T-BKT4MY9M0X4J0)


def validate_device(platform: str, token: str) -> tuple[DevicePlatform, str]:
    token = token.strip()
    if platform not in DevicePlatform or not token:
        raise InvalidDeviceError()
    if len(token) > MAX_TOKEN_LENGTH:
        raise InvalidDeviceError()
    return DevicePlatform(platform), token


def device_language(language: str | None) -> str:
    """The app language a phone asked for (``Accept-Language``, e.g. ``"en-US"`` → ``"en"``);
    Arabic when it is missing or not one of the app's languages."""
    primary = (language or "").strip().lower().replace("_", "-").split("-")[0]
    return primary if primary in DEVICE_LANGUAGES else DEFAULT_DEVICE_LANGUAGE
