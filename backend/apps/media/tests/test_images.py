"""The Pillow adapter of the ``ImageProcessor`` port."""

import io

import pytest
from PIL import Image

from apps.media.application.ports import ImageProcessor
from apps.media.infrastructure.images import PillowImageProcessor
from apps.media.testing import jpeg_with_metadata, png_with_text

ORIENTATION_ROTATE_90 = 6


def _open(data: bytes) -> Image.Image:
    return Image.open(io.BytesIO(data))


@pytest.fixture
def images():
    return PillowImageProcessor()


def test_it_fits_the_port(images):
    assert isinstance(images, ImageProcessor)


def test_a_jpeg_comes_back_without_exif_or_comment(images):
    clean = images.clean(jpeg_with_metadata())

    image = _open(clean.data)
    assert (clean.content_type, clean.extension, image.format) == ("image/jpeg", "jpg", "JPEG")
    assert not image.getexif()
    assert "comment" not in image.info
    assert "exif" not in image.info


def test_the_image_is_turned_the_right_way_up(images):
    clean = images.clean(jpeg_with_metadata(64, 32, orientation=ORIENTATION_ROTATE_90))

    assert (clean.width, clean.height) == (32, 64)
    assert _open(clean.data).size == (32, 64)


def test_a_png_keeps_its_transparency_and_loses_its_text(images):
    clean = images.clean(png_with_text())

    image = _open(clean.data)
    assert (image.format, image.mode) == ("PNG", "RGBA")
    assert "Author" not in image.info


def test_the_name_or_declared_type_do_not_matter_only_the_content(images):
    assert images.clean(b"<html>not an image</html>") is None
    gif = io.BytesIO()
    Image.new("RGB", (4, 4)).save(gif, "GIF")
    assert images.clean(gif.getvalue()) is None


def test_a_truncated_jpeg_is_refused(images):
    data = jpeg_with_metadata(200, 200)

    assert images.clean(data[: len(data) // 3]) is None


def test_a_decompression_bomb_is_refused(images):
    huge = io.BytesIO()
    Image.new("1", (10_000, 10_000)).save(huge, "PNG")  # 100 MP, a few kB

    assert images.clean(huge.getvalue()) is None


def test_a_16_bit_xray_gets_an_8_bit_thumbnail(images):
    raw = io.BytesIO()
    Image.new("I;16", (600, 400), 40_000).save(raw, "PNG")
    clean = images.clean(raw.getvalue())

    thumb = _open(images.thumbnail(clean.data, 320))

    assert (thumb.format, thumb.mode, thumb.size) == ("JPEG", "L", (320, 213))
    assert thumb.getpixel((0, 0)) == 40_000 // 256


def test_a_thumbnail_is_never_made_larger(images):
    thumb = _open(images.thumbnail(images.clean(jpeg_with_metadata(100, 50)).data, 320))

    assert thumb.size == (100, 50)
