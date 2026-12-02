"""In-memory fakes of the patients facade (for other modules) and of its repository ports
(for this module's service tests)."""

from .fakes import InMemoryPatientsFacade
from .stores import InMemoryPatientsStore

__all__ = ["InMemoryPatientsFacade", "InMemoryPatientsStore"]
