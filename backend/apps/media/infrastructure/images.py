"""Adapter of the ``ImageProcessor`` port on Pillow.

An upload is recognised by its content, never by its name or declared type. It is turned the
right way up (EXIF orientation) and saved again with no metadata: no EXIF (GPS location,
camera and phone model, time), no XMP, no comments or PNG text chunks. Only the colour profile
is kept, so the colours stay right.
"""

import io
import warnings

from PIL import Image, ImageOps, UnidentifiedImageError

from apps.media.application.records import CleanImage

FORMATS = {"JPEG": ("image/jpeg", "jpg"), "PNG": ("image/png", "png")}
# Refuse images that would take too much memory to decode (a "decompression bomb").
MAX_PIXELS = 60_000_000
JPEG_QUALITY = 95
THUMBNAIL_QUALITY = 80


class PillowImageProcessor:
    def clean(self, content: bytes) -> CleanImage | None:
        image = self._open(content)
        if image is None or image.format not in FORMATS:
            return None
        content_type, extension = FORMATS[image.format]
        try:
            upright = ImageOps.exif_transpose(image)
            data = self._encode(upright, image.format, image.info.get("icc_profile"))
        except (OSError, ValueError, SyntaxError):  # a truncated or broken file
            return None
        return CleanImage(data, content_type, extension, upright.width, upright.height)

    def thumbnail(self, content: bytes, max_side: int) -> bytes:
        image = Image.open(io.BytesIO(content))
        image = ImageOps.exif_transpose(image)
        image.thumbnail((max_side, max_side))
        return self._encode(_for_jpeg(image), "JPEG", None, quality=THUMBNAIL_QUALITY)

    def _open(self, content: bytes) -> Image.Image | None:
        try:
            with warnings.catch_warnings():
                warnings.simplefilter("error", Image.DecompressionBombWarning)
                image = Image.open(io.BytesIO(content))
                if image.width * image.height > MAX_PIXELS:
                    return None
                image.load()
        except (
            UnidentifiedImageError,
            Image.DecompressionBombError,
            Image.DecompressionBombWarning,
            OSError,
            ValueError,
            SyntaxError,
        ):
            return None
        return image

    @staticmethod
    def _encode(
        image: Image.Image, format: str, icc_profile: bytes | None, quality: int = JPEG_QUALITY
    ) -> bytes:
        clean = image.copy()
        clean.info = {}  # drop EXIF, XMP, comments and text chunks carried by the image
        options: dict = {}
        if icc_profile:
            options["icc_profile"] = icc_profile
        if format == "JPEG":
            clean = _for_jpeg(clean)
            options.update(quality=quality, optimize=True)
        else:
            options.update(optimize=True)
        out = io.BytesIO()
        clean.save(out, format=format, **options)
        return out.getvalue()


def _for_jpeg(image: Image.Image) -> Image.Image:
    """JPEG takes L, RGB and CMYK; 16-bit X-rays are scaled to 8 bits, alpha is dropped."""
    if image.mode in ("L", "RGB", "CMYK"):
        return image
    if image.mode.startswith("I"):  # 16-bit greyscale
        return image.point(lambda value: value / 256).convert("L")
    return image.convert("RGB")
