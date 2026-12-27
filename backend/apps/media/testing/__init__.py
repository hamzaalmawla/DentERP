"""In-memory fakes: the media facade for other modules' service tests, and the media module's
own ports for its service tests."""

from .fakes import InMemoryMediaFacade
from .images import jpeg_with_metadata, noisy_png, png_with_text
from .stores import (
    FakeThumbnailQueue,
    InMemoryMediaRepository,
    InMemorySensorImageRepository,
)

__all__ = [
    "FakeThumbnailQueue",
    "InMemoryMediaFacade",
    "InMemoryMediaRepository",
    "InMemorySensorImageRepository",
    "jpeg_with_metadata",
    "noisy_png",
    "png_with_text",
]
