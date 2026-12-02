"""In-memory fakes: the academics facade, for service tests in any module, and the academics
repositories, for this module's own service tests."""

from .fakes import InMemoryAcademicsFacade
from .stores import InMemoryAcademicsStore, StaticSeedSource

__all__ = ["InMemoryAcademicsFacade", "InMemoryAcademicsStore", "StaticSeedSource"]
