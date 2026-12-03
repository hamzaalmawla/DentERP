"""In-memory fake of the media facade, for other modules' service tests.

media = InMemoryMediaFacade()
photo = media.add_media(MediaDTO(21, MediaKind.PHOTO, uploaded_by_id=40, patient_id=3))
service = SubmitStep(..., media=media)

It follows the same attach rules as the real facade (``apps.media.domain.rules``).
"""

from collections.abc import Sequence
from dataclasses import replace
from datetime import UTC, datetime

from apps.core.domain.errors import NotFoundError
from apps.media.application.dtos import MediaDTO, MediaOwner, OwnerKind, SignedUrlDTO
from apps.media.domain import rules


class InMemoryMediaFacade:
    def __init__(self, now: datetime | None = None) -> None:
        self.now = now or datetime(2026, 12, 1, 9, 0, tzinfo=UTC)
        self.files: dict[int, MediaDTO] = {}

    def add_media(self, media: MediaDTO) -> MediaDTO:
        self.files[media.id] = media
        return media

    # --- MediaFacade --------------------------------------------------------------------

    def get_media(self, media_ids: Sequence[int]) -> Sequence[MediaDTO]:
        try:
            return tuple(self.files[pk] for pk in media_ids)
        except KeyError:
            raise NotFoundError() from None

    def attach(
        self, media_ids: Sequence[int], owner: MediaOwner, *, by_user_id: int | None = None
    ) -> Sequence[MediaDTO]:
        owner = MediaOwner(OwnerKind(owner.kind), owner.object_id, owner.patient_id)
        to_link = []
        for media in self.get_media(media_ids):
            if (
                by_user_id is not None
                and media.owner is None
                and media.uploaded_by_id != by_user_id
            ):
                raise NotFoundError()
            current = (media.owner.kind, media.owner.object_id) if media.owner else None
            if rules.check_attach(
                media_patient_id=media.patient_id,
                current_owner=current,
                owner_kind=owner.kind,
                owner_id=owner.object_id,
                owner_patient_id=owner.patient_id,
            ):
                to_link.append(media.id)
        for media_id in to_link:
            self.files[media_id] = replace(self.files[media_id], owner=owner)
        return self.get_media(media_ids)

    def media_of(self, owner: MediaOwner) -> Sequence[MediaDTO]:
        return tuple(
            media
            for media in self.files.values()
            if media.owner is not None
            and (media.owner.kind, media.owner.object_id) == (owner.kind, owner.object_id)
        )

    def signed_url(self, media_id: int) -> SignedUrlDTO:
        media = self.get_media([media_id])[0]
        return SignedUrlDTO(
            media_id=media.id,
            url=f"memory://media/{media.id}",
            expires_at=self.now + rules.SIGNED_URL_LIFETIME,
            thumbnail_url=f"memory://media/{media.id}/thumbnail" if media.has_thumbnail else None,
        )
