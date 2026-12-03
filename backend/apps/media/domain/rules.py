"""The rules of photos and X-rays (ST-11, SYS-06, design section 8 "Data protection").

Plain Python: the services call these with values they read through their ports.
"""

from datetime import datetime, timedelta
from secrets import token_hex

from apps.core.domain.errors import ConflictError, DomainError
from apps.core.domain.i18n import _

from .values import OwnerKind

# The largest upload when the SystemSetting ``photo_max_mb`` is not set (design: 2 MB).
DEFAULT_MAX_MB = 2
# Signed links to a file expire after 10 minutes (design section 8).
SIGNED_URL_LIFETIME = timedelta(minutes=10)
# The longest side of a thumbnail, in pixels.
THUMBNAIL_MAX_SIDE = 320
# A taken_at a little ahead of the server's clock is a phone whose clock is fast.
CLOCK_SKEW = timedelta(minutes=5)
IDEMPOTENCY_KEY_MAX = 100


def check_size(size: int, max_mb: int) -> None:
    if size <= 0:
        raise DomainError("file_empty", _("The file is empty."))
    if size > max_mb * 1024 * 1024:
        raise DomainError(
            "file_too_large",
            _("The file is larger than %(max_mb)s MB."),
            {"max_mb": max_mb},
        )


def unsupported_type() -> DomainError:
    return DomainError("unsupported_file_type", _("Only JPEG and PNG images can be uploaded."))


def check_taken_at(taken_at: datetime | None, now: datetime) -> None:
    if taken_at is not None and taken_at > now + CLOCK_SKEW:
        raise DomainError("taken_at_in_future", _("The photo cannot be taken in the future."))


def clean_idempotency_key(key: str | None) -> str | None:
    """The key the app sends with each upload, or ``None`` when it sent none."""
    key = (key or "").strip()
    if not key:
        return None
    if len(key) > IDEMPOTENCY_KEY_MAX or not key.isprintable():
        raise DomainError(
            "idempotency_key_invalid",
            _("The Idempotency-Key header must be at most %(max)s printable characters."),
            {"max": IDEMPOTENCY_KEY_MAX},
        )
    return key


def check_same_upload(same_kind: bool, same_patient: bool) -> None:
    """A retry with the same Idempotency-Key must be the same upload."""
    if not (same_kind and same_patient):
        raise ConflictError(
            "idempotency_key_reused",
            _("This Idempotency-Key was already used for another upload."),
        )


def new_key() -> str:
    """The key of an upload sent without an Idempotency-Key."""
    return token_hex(16)


def storage_name(extension: str, *, thumbnail: bool = False) -> str:
    """A random name: nothing about the patient, the student or the photo is in the key."""
    folder = "media/thumbnails" if thumbnail else "media"
    return f"{folder}/{token_hex(16)}.{extension}"


def check_attach(
    *,
    media_patient_id: int | None,
    current_owner: tuple[OwnerKind, int] | None,
    owner_kind: OwnerKind,
    owner_id: int,
    owner_patient_id: int | None,
) -> bool:
    """Whether the file must be linked to the owner (``False``: it already is, or it is shared).

    - The file and the record belong to the same patient (or both to none, for tickets).
    - A file attached to another record refuses, except between diagnoses of the same
      patient: versions of a diagnosis share their X-rays (P1.4 #9), and the file stays with
      the version it was first attached to.
    """
    if media_patient_id != owner_patient_id:
        raise DomainError("media_wrong_patient", _("The photo belongs to another patient."))
    if current_owner is None:
        return True
    if current_owner == (owner_kind, owner_id):
        return False
    if current_owner[0] == owner_kind == OwnerKind.DIAGNOSIS:
        return False
    raise ConflictError(
        "media_already_attached", _("A photo is already attached to another record.")
    )
