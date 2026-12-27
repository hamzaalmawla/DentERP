"""Adapters of the ``FileStorage`` port.

- ``S3FileStorage``: the private bucket on Garage (or any S3) through django-storages and boto3,
  used in every environment except tests.
- ``DjangoFileStorage``: any Django storage; tests use it over in-memory storage.

``default_file_storage()`` picks the one that fits ``STORAGES["default"]``.
"""

from typing import BinaryIO

from django.conf import settings
from django.core.files.base import ContentFile, File
from django.core.files.storage import Storage, default_storage


class DjangoFileStorage:
    def __init__(self, storage: Storage | None = None) -> None:
        self._storage = storage or default_storage

    def save(self, name: str, content: BinaryIO | bytes, content_type: str) -> str:
        file = ContentFile(content, name=name) if isinstance(content, bytes) else File(content)
        file.content_type = content_type
        return self._storage.save(name, file)

    def open(self, name: str) -> bytes:
        with self._storage.open(name, "rb") as file:
            return file.read()

    def exists(self, name: str) -> bool:
        return self._storage.exists(name)

    def delete(self, name: str) -> None:
        self._storage.delete(name)

    def signed_url(self, name: str, expires_in_seconds: int) -> str:
        try:
            return self._storage.url(name, expire=expires_in_seconds)
        except TypeError:  # storages without signed links (local tests) take no expiry
            return self._storage.url(name)


class S3FileStorage(DjangoFileStorage):
    """The private bucket. Files are written and read through ``S3_ENDPOINT_URL`` (inside
    Docker: http://storage:3900) and links are signed for ``S3_PUBLIC_ENDPOINT_URL``, the
    address a phone or a browser reaches. A signed link names its host, so it must be signed
    for the host the client will call. Signing needs no network call."""

    def __init__(self, storage: Storage, signing_storage: Storage | None = None) -> None:
        super().__init__(storage)
        self._signing = signing_storage or storage

    @classmethod
    def from_settings(cls) -> "S3FileStorage":
        from storages.backends.s3 import S3Storage

        public = settings.AWS_S3_PUBLIC_ENDPOINT_URL
        signing = None
        if public and public != settings.AWS_S3_ENDPOINT_URL:
            signing = S3Storage(endpoint_url=public)
        return cls(default_storage, signing)

    def signed_url(self, name: str, expires_in_seconds: int) -> str:
        return self._signing.url(name, expire=expires_in_seconds)


def default_file_storage() -> DjangoFileStorage:
    if settings.STORAGES["default"]["BACKEND"] == "storages.backends.s3.S3Storage":
        return S3FileStorage.from_settings()
    return DjangoFileStorage()
