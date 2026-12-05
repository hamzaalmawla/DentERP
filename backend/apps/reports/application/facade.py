"""The reports module's public functions (P0.5 contract, docs/contracts.md).

Reports has no tables: it reads the other modules through their facades and applies the
actor's scope. The dashboard home page (accounts' dashboard shell) shows ``home_figures``.
"""

from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.application.dtos import Actor

from .dtos import HomeFiguresDTO

if TYPE_CHECKING:  # the queries import other modules' facades
    from .queries import HomeFigures


@runtime_checkable
class ReportsFacade(Protocol):
    def home_figures(self, actor: Actor) -> HomeFiguresDTO:
        """The key figures for the actor's role and scope (DB-16)."""
        ...


class ReportsFacadeService:
    """The reports facade the container hands out (P1.11)."""

    def __init__(self, *, figures: "HomeFigures") -> None:
        self._figures = figures

    def home_figures(self, actor: Actor) -> HomeFiguresDTO:
        return self._figures.figures(actor)
