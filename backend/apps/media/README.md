# media

Photos and X-rays (ST-11 server side, SYS-06). Design: sections 5, 6 (MediaFile), 7 (Media),
8 (Data protection); decisions: [P1.5](../../../docs/decisions.md).

- `POST /api/v1/media/` (multipart `file`, `kind`, `patient_id`, `taken_at`; header
  `Idempotency-Key`) → `UploadMedia`: JPEG/PNG by content, size from `photo_max_mb`, metadata
  removed, random name in the private bucket, thumbnail queued (`tasks.make_thumbnail`).
- `GET /api/v1/media/{id}/` → `MediaQueries.links`: signed links valid 10 minutes, in scope.
- Other modules call `MediaFacade` (`attach`, `get_media`, `media_of`, `signed_url`).

Ports: `MediaRepository` (ORM), `ImageProcessor` (Pillow), `ThumbnailQueue` (Celery), core's
`FileStorage` (S3 on Garage). Service tests use `testing/stores.py` and core's
`InMemoryFileStorage`; `testing/images.py` makes images with the metadata to remove.
