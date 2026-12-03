"""Small test images with the metadata the upload must remove."""

import io
import os

from PIL import Image
from PIL.PngImagePlugin import PngInfo

GPS_IFD = 0x8825
ORIENTATION = 0x0112
MAKE, MODEL = 0x010F, 0x0110


def jpeg_with_metadata(width: int = 64, height: int = 32, *, orientation: int = 1) -> bytes:
    """A JPEG with GPS location, phone make and model, a comment and an orientation tag."""
    image = Image.new("RGB", (width, height), (200, 30, 30))
    exif = Image.Exif()
    exif[MAKE] = "PhoneMaker"
    exif[MODEL] = "Phone 15"
    exif[ORIENTATION] = orientation
    exif[GPS_IFD] = {1: "N", 2: (33.0, 30.0, 0.0), 3: "E", 4: (36.0, 17.0, 0.0)}
    out = io.BytesIO()
    image.save(out, "JPEG", exif=exif, comment=b"Patient Ahmad")
    return out.getvalue()


def png_with_text(width: int = 40, height: int = 40, mode: str = "RGBA") -> bytes:
    image = Image.new(mode, (width, height))
    info = PngInfo()
    info.add_text("Author", "Patient Ahmad")
    out = io.BytesIO()
    image.save(out, "PNG", pnginfo=info)
    return out.getvalue()


def noisy_png(side: int) -> bytes:
    """A PNG that does not compress: about ``3 * side * side`` bytes (size limit tests)."""
    image = Image.frombytes("RGB", (side, side), os.urandom(3 * side * side))
    out = io.BytesIO()
    image.save(out, "PNG")
    return out.getvalue()
