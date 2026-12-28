"""Celery tasks of the media module (driving adapters: each calls one service)."""

from celery import shared_task

from apps.core.infrastructure.request_context import acting_as
from apps.media import container


@shared_task(
    name="media.make_thumbnail",
    autoretry_for=(OSError,),
    retry_backoff=True,
    max_retries=5,
)
def make_thumbnail(media_id: int) -> None:
    """A thumbnail of an uploaded photo or X-ray; storage errors are retried with back-off."""
    container.make_thumbnail().execute(media_id)


@shared_task(name="media.delete_old_sensor_images")
def delete_old_sensor_images() -> int:
    """Celery beat, every hour: delete the sensor images nobody took in time (BR-16)."""
    with acting_as(None):
        return container.delete_old_sensor_images().execute()
