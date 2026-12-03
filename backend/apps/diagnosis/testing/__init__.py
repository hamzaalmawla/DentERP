"""In-memory fakes of the diagnosis facade (other modules' tests) and of its repositories
(this module's service tests)."""

from .fakes import InMemoryDiagnosisFacade
from .stores import InMemoryDiagnosisStore

__all__ = ["InMemoryDiagnosisFacade", "InMemoryDiagnosisStore"]
