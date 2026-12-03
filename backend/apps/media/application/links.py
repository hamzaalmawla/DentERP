"""Signed links to a stored file (design section 8: private bucket, links valid 10 minutes)."""

from apps.core.application.ports import Clock, FileStorage
from apps.media.domain import rules

from .dtos import SignedUrlDTO
from .records import MediaRecord


def sign(record: MediaRecord, storage: FileStorage, clock: Clock) -> SignedUrlDTO:
    """Links to the file and its thumbnail that expire after 10 minutes."""
    seconds = int(rules.SIGNED_URL_LIFETIME.total_seconds())
    return SignedUrlDTO(
        media_id=record.id,
        url=storage.signed_url(record.file_name, seconds),
        expires_at=clock.now() + rules.SIGNED_URL_LIFETIME,
        thumbnail_url=(
            storage.signed_url(record.thumbnail_name, seconds) if record.thumbnail_name else None
        ),
    )
