"""In-memory fakes: the academics facade, for service tests in any module, and the academics
repositories, for this module's own service tests."""

from .fakes import InMemoryAcademicsFacade
from .stores import (
    FakeStudentImportQueue,
    InMemoryAcademicsStore,
    InMemoryStudentImportRepository,
    StaticSeedSource,
)

__all__ = [
    "FakeStudentImportQueue",
    "InMemoryAcademicsFacade",
    "InMemoryAcademicsStore",
    "InMemoryStudentImportRepository",
    "StaticSeedSource",
]
