"""Builds core's adapters. Other modules' containers call these to get the shared ports.

``lazy`` lets two modules' containers depend on each other (academics ↔ workcards, referrals ↔
workcards, patients ↔ diagnosis): a container passes ``lazy(other.facade)`` instead of
``other.facade()``, so the other facade is built only when a service first uses it, and
building one container never builds the other in a loop.
"""

from collections.abc import Callable
from typing import Any, cast

from .application.ports import AuditLogger, Clock, FileStorage, UnitOfWork
from .infrastructure.audit import OrmAuditLogger
from .infrastructure.clock import SystemClock
from .infrastructure.storage import default_file_storage
from .infrastructure.unit_of_work import DjangoUnitOfWork


def clock() -> Clock:
    return SystemClock()


def audit_logger() -> AuditLogger:
    return OrmAuditLogger()


def file_storage() -> FileStorage:
    """The private bucket (S3 on Garage); in-memory storage under the test settings."""
    return default_file_storage()


def unit_of_work() -> UnitOfWork:
    """A new unit of work for each service call; it is not reusable across threads."""
    return DjangoUnitOfWork()


class LazyPort:
    """Stands in for the port ``factory`` builds; builds it on first use, once."""

    __slots__ = ("_factory", "_target")

    def __init__(self, factory: Callable[[], object]) -> None:
        self._factory = factory
        self._target: object | None = None

    def resolve(self) -> object:
        """The real port, built now if it was not yet."""
        if self._target is None:
            self._target = self._factory()
        return self._target

    def __getattr__(self, name: str) -> Any:
        # Only called for names not on the proxy itself: every port function.
        return getattr(self.resolve(), name)

    def __repr__(self) -> str:
        state = "built" if self._target is not None else "not built yet"
        return f"<lazy {getattr(self._factory, '__qualname__', self._factory)} ({state})>"


def lazy[T](factory: Callable[[], T]) -> T:
    """A port built by ``factory`` the first time a service calls it.

    ``academics.container`` passes ``workcards=core.lazy(workcards.facade)`` and
    ``workcards.container`` can pass ``academics=core.lazy(academics.facade)``: neither
    facade is built while the other is being built.
    """
    return cast(T, LazyPort(factory))
