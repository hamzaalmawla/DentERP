"""Adapter of the ``ThumbnailQueue`` port: sends the Celery task (run eagerly in tests)."""


class CeleryThumbnailQueue:
    def make_thumbnail(self, media_id: int) -> None:
        from apps.media.tasks import make_thumbnail  # the task module imports the container

        make_thumbnail.delay(media_id)
