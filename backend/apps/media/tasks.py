"""Celery tasks of the media module (driving adapters: each calls one service)."""

from celery import shared_task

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
