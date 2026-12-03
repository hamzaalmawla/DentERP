"""Builds the media services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): diagnosis needs media (attach
X-rays) and media needs diagnosis (who may read them), so no container builds the other while
it is being built. Files go through core's ``FileStorage`` (the S3 adapter on Garage).
"""

from apps.core import container as core
from apps.diagnosis import container as diagnosis
from apps.maintenance import container as maintenance
from apps.patients import container as patients
from apps.setup import container as setup
from apps.workcards import container as workcards

from .application.facade import MediaFacade, MediaFacadeService
from .application.queries import MediaQueries
from .application.services import MakeThumbnail, UploadMedia
from .infrastructure.images import PillowImageProcessor
from .infrastructure.repositories import OrmMediaRepository
from .infrastructure.thumbnails import CeleryThumbnailQueue


def facade() -> MediaFacade:
    """What other modules' containers pass to their services as the media port."""
    return MediaFacadeService(
        media=OrmMediaRepository(),
        storage=core.file_storage(),
        clock=core.clock(),
        audit=core.audit_logger(),
        uow=core.unit_of_work(),
    )


def media_queries() -> MediaQueries:
    return MediaQueries(
        OrmMediaRepository(),
        core.file_storage(),
        core.clock(),
        core.lazy(patients.facade),
        core.lazy(diagnosis.facade),
        core.lazy(workcards.facade),
        core.lazy(maintenance.facade),
    )


def upload_media() -> UploadMedia:
    return UploadMedia(
        OrmMediaRepository(),
        PillowImageProcessor(),
        core.file_storage(),
        core.lazy(setup.facade),
        core.lazy(patients.facade),
        CeleryThumbnailQueue(),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def make_thumbnail() -> MakeThumbnail:
    return MakeThumbnail(OrmMediaRepository(), PillowImageProcessor(), core.file_storage())
