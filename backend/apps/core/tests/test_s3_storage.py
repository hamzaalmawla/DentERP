"""The S3 adapter of ``FileStorage`` (django-storages + boto3).

CI has no Garage: these tests use moto's in-process S3. ``test_against_garage`` runs only when
``GARAGE_INTEGRATION=1`` is set, inside the Docker Compose stack:

    docker compose -f deploy/docker-compose.yml run --rm -e GARAGE_INTEGRATION=1 \\
        web pytest apps/core/tests/test_s3_storage.py
"""

import os
import urllib.error
import urllib.request
from urllib.parse import parse_qs, urlparse

import boto3
import pytest
from django.conf import settings as django_settings
from moto import mock_aws
from storages.backends.s3 import S3Storage

from apps.core.application.ports import FileStorage
from apps.core.infrastructure.storage import S3FileStorage, default_file_storage

BUCKET = "test-media"
PUBLIC = "http://localhost:3900"


def _storage(**values) -> S3Storage:
    return S3Storage(
        **{
            "bucket_name": BUCKET,
            "region_name": "us-east-1",
            "endpoint_url": None,
            "access_key": "test",
            "secret_key": "test",
            "addressing_style": "path",
            "signature_version": "s3v4",
            "querystring_auth": True,
            "file_overwrite": False,
            "default_acl": None,
            **values,
        }
    )


@pytest.fixture
def s3():
    with mock_aws():
        client = boto3.client("s3", region_name="us-east-1")
        client.create_bucket(Bucket=BUCKET)
        yield S3FileStorage(_storage(), _storage(endpoint_url=PUBLIC)), client


def test_it_fits_the_port(s3):
    storage, _ = s3
    assert isinstance(storage, FileStorage)


def test_save_open_and_exists(s3):
    storage, client = s3

    name = storage.save("media/abc.jpg", b"jpeg-bytes", "image/jpeg")

    assert name == "media/abc.jpg"
    assert storage.exists(name)
    assert not storage.exists("media/other.jpg")
    assert storage.open(name) == b"jpeg-bytes"
    stored = client.get_object(Bucket=BUCKET, Key=name)
    assert stored["ContentType"] == "image/jpeg"


def test_files_are_private(s3):
    storage, client = s3
    name = storage.save("media/abc.jpg", b"jpeg-bytes", "image/jpeg")

    grants = client.get_object_acl(Bucket=BUCKET, Key=name)["Grants"]

    assert not [g for g in grants if "AllUsers" in g["Grantee"].get("URI", "")]


def test_never_overwrites(s3):
    storage, _ = s3
    first = storage.save("media/a.jpg", b"one", "image/jpeg")

    second = storage.save("media/a.jpg", b"two", "image/jpeg")

    assert first != second
    assert storage.open(first) == b"one"


def test_links_are_signed_for_the_public_address_and_expire_after_10_minutes(s3):
    storage, _ = s3
    name = storage.save("media/abc.jpg", b"jpeg-bytes", "image/jpeg")

    url = urlparse(storage.signed_url(name, 600))

    query = parse_qs(url.query)
    assert f"{url.scheme}://{url.netloc}" == PUBLIC
    assert url.path == f"/{BUCKET}/media/abc.jpg"
    assert query["X-Amz-Expires"] == ["600"]
    assert query["X-Amz-Signature"]


def test_the_s3_settings_build_the_s3_adapter(settings):
    settings.STORAGES = {
        **django_settings.STORAGES,
        "default": {"BACKEND": "storages.backends.s3.S3Storage"},
    }
    settings.AWS_S3_ENDPOINT_URL = "http://storage:3900"
    settings.AWS_S3_PUBLIC_ENDPOINT_URL = PUBLIC

    storage = default_file_storage()

    assert isinstance(storage, S3FileStorage)
    assert storage.signed_url("media/a.jpg", 600).startswith(f"{PUBLIC}/")


def test_tests_use_in_memory_storage():
    assert not isinstance(default_file_storage(), S3FileStorage)


@pytest.mark.skipif(
    os.environ.get("GARAGE_INTEGRATION") != "1", reason="needs the Garage container"
)
def test_against_garage():
    """A file goes to the Garage bucket and comes back through a signed link; a changed
    signature is refused. Signed for the internal address, which this container reaches."""
    storage = S3FileStorage(
        _storage(
            bucket_name=django_settings.AWS_STORAGE_BUCKET_NAME,
            region_name=django_settings.AWS_S3_REGION_NAME,
            endpoint_url=django_settings.AWS_S3_ENDPOINT_URL,
            access_key=django_settings.AWS_ACCESS_KEY_ID,
            secret_key=django_settings.AWS_SECRET_ACCESS_KEY,
        )
    )
    name = storage.save("media/integration-test.jpg", b"garage-bytes", "image/jpeg")

    url = storage.signed_url(name, 600)
    with urllib.request.urlopen(url, timeout=10) as response:
        assert response.read() == b"garage-bytes"
        assert response.headers["Content-Type"] == "image/jpeg"
    with pytest.raises(urllib.error.HTTPError) as refused:
        urllib.request.urlopen(url.replace("X-Amz-Signature=", "X-Amz-Signature=0"), timeout=10)
    assert refused.value.code == 403
    unsigned = url.split("?")[0]
    with pytest.raises(urllib.error.HTTPError) as private:
        urllib.request.urlopen(unsigned, timeout=10)
    assert private.value.code == 403
