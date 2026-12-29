"""Builds the media services with their real adapters (design section 5).

Other modules' facades are passed lazily (``core.lazy``): diagnosis needs media (attach
X-rays) and media needs diagnosis (who may read them), so no container builds the other while
it is being built. Files go through core's ``FileStorage`` (the S3 adapter on Garage).
"""

from apps.core import container as core
from apps.diagnosis import container as diagnosis
from apps.maintenance import container as maintenance
from apps.patients import container as patients
from apps.scheduling import container as scheduling
from apps.setup import container as setup
from apps.workcards import container as workcards

from .application.facade import MediaFacade, MediaFacadeService
from .application.queries import MediaQueries
from .application.sensor import (
    DeleteOldSensorImages,
    ReceiveSensorImage,
    RemoveSensorImage,
    SensorImageAccess,
    SensorImageQueries,
    TakenSensorImages,
    TakeSensorImage,
)
from .application.services import MakeThumbnail, UploadMedia
from .infrastructure.images import PillowImageProcessor
from .infrastructure.repositories import OrmMediaRepository
from .infrastructure.sensor_images import OrmSensorImageRepository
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


# --- X-ray sensor images (ST-16, SV-16) ------------------------------------------------------


def _sensor_access() -> SensorImageAccess:
    return SensorImageAccess(OrmSensorImageRepository(), core.lazy(scheduling.facade), core.clock())


def receive_sensor_image() -> ReceiveSensorImage:
    return ReceiveSensorImage(
        OrmSensorImageRepository(),
        PillowImageProcessor(),
        core.file_storage(),
        core.lazy(setup.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def sensor_image_queries() -> SensorImageQueries:
    return SensorImageQueries(_sensor_access(), core.file_storage(), core.clock())


def taken_sensor_images() -> TakenSensorImages:
    return TakenSensorImages(OrmSensorImageRepository(), core.lazy(setup.facade), core.clock())


def take_sensor_image() -> TakeSensorImage:
    return TakeSensorImage(
        _sensor_access(),
        OrmSensorImageRepository(),
        OrmMediaRepository(),
        core.file_storage(),
        core.lazy(patients.facade),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def remove_sensor_image() -> RemoveSensorImage:
    return RemoveSensorImage(
        _sensor_access(),
        OrmSensorImageRepository(),
        core.file_storage(),
        core.audit_logger(),
        core.unit_of_work(),
    )


def delete_old_sensor_images() -> DeleteOldSensorImages:
    return DeleteOldSensorImages(
        OrmSensorImageRepository(),
        core.file_storage(),
        core.clock(),
        core.audit_logger(),
        core.unit_of_work(),
    )
