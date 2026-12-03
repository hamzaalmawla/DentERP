"""The media module's public functions (P0.5 contract, docs/contracts.md).

Other modules call these, never media's models or repositories. Every function takes and
returns ids and DTOs. A missing file raises ``NotFoundError``.
"""

from collections.abc import Sequence
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.domain.audit import diff
from apps.core.domain.errors import NotFoundError
from apps.media.domain import rules

from .dtos import MediaDTO, MediaOwner, OwnerKind, SignedUrlDTO
from .links import sign
from .records import MediaRecord

if TYPE_CHECKING:  # the ports import other modules' facades
    from apps.core.application.ports import AuditLogger, Clock, FileStorage, UnitOfWork

    from .ports import MediaRepository

MEDIA_FILE = "media.MediaFile"


@runtime_checkable
class MediaFacade(Protocol):
    def get_media(self, media_ids: Sequence[int]) -> Sequence[MediaDTO]:
        """The files in the order of the ids (for example to check that a step has the photo
        or X-ray its template needs); ``NotFoundError`` if one is missing."""
        ...

    def attach(
        self, media_ids: Sequence[int], owner: MediaOwner, *, by_user_id: int | None = None
    ) -> Sequence[MediaDTO]:
        """Link uploaded files to their record. The files and the record belong to the same
        patient (``media_wrong_patient``). Attaching a file again to the same owner changes
        nothing; a file attached to another owner refuses with ``media_already_attached``
        (409), except that versions of a diagnosis share their X-rays: the file stays with the
        version it was first attached to. With ``by_user_id``, a file not attached yet must
        have been uploaded by that user, else ``NotFoundError`` (only they can see it)."""
        ...

    def media_of(self, owner: MediaOwner) -> Sequence[MediaDTO]:
        """The files attached to the owner, oldest first."""
        ...

    def signed_url(self, media_id: int) -> SignedUrlDTO:
        """Links to the file and its thumbnail that expire after 10 minutes. The caller has
        already checked that the user may see the owner."""
        ...


class MediaFacadeService:
    """The media facade the container hands out (P1.5). Ports come through the constructor."""

    def __init__(
        self,
        *,
        media: "MediaRepository",
        storage: "FileStorage",
        clock: "Clock",
        audit: "AuditLogger",
        uow: "UnitOfWork",
    ) -> None:
        self._media = media
        self._storage = storage
        self._clock = clock
        self._audit = audit
        self._uow = uow

    def get_media(self, media_ids: Sequence[int]) -> Sequence[MediaDTO]:
        return tuple(record.dto() for record in self._records(media_ids))

    def attach(
        self, media_ids: Sequence[int], owner: MediaOwner, *, by_user_id: int | None = None
    ) -> Sequence[MediaDTO]:
        owner = MediaOwner(OwnerKind(owner.kind), owner.object_id, owner.patient_id)
        with self._uow:
            records = self._records(media_ids, lock=True)
            to_link = []
            for record in records:
                if (
                    by_user_id is not None
                    and record.owner is None
                    and record.uploaded_by_id != by_user_id
                ):
                    raise NotFoundError()
                current = (record.owner.kind, record.owner.object_id) if record.owner else None
                if rules.check_attach(
                    media_patient_id=record.patient_id,
                    current_owner=current,
                    owner_kind=owner.kind,
                    owner_id=owner.object_id,
                    owner_patient_id=owner.patient_id,
                ):
                    to_link.append(record.id)
            if to_link:
                self._media.attach(to_link, owner)
                for media_id in to_link:
                    self._audit.log(
                        "attach",
                        model=MEDIA_FILE,
                        object_id=media_id,
                        changes=diff(
                            {}, {"owner_kind": owner.kind.value, "owner_id": owner.object_id}
                        ),
                        user_id=by_user_id,
                    )
        return self.get_media(media_ids)

    def media_of(self, owner: MediaOwner) -> Sequence[MediaDTO]:
        return tuple(record.dto() for record in self._media.of_owner(owner))

    def signed_url(self, media_id: int) -> SignedUrlDTO:
        return sign(self._records([media_id])[0], self._storage, self._clock)

    def _records(self, media_ids: Sequence[int], *, lock: bool = False) -> list[MediaRecord]:
        found = {r.id: r for r in self._media.get_many(list(dict.fromkeys(media_ids)), lock=lock)}
        try:
            return [found[pk] for pk in media_ids]
        except KeyError:
            raise NotFoundError() from None
