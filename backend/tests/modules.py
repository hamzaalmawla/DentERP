"""The modules of the system and their P0.5 contracts, shared by the project-level tests."""

from collections.abc import Callable
from dataclasses import dataclass
from importlib import import_module

# Every module of design section 5 except core and accounts (phase 0), in build order.
MODULES = (
    "setup",
    "academics",
    "patients",
    "diagnosis",
    "referrals",
    "workcards",
    "media",
    "scheduling",
    "maintenance",
    "notifications",
    "reports",
)

ALL_MODULES = ("core", "accounts", *MODULES)

# Modules with a facade other modules call: accounts (P1.2: users and the student import) and
# every module above.
FACADE_MODULES = ("accounts", *MODULES)

# Modules whose facade service is built (its functions no longer raise NotImplementedError).
# Each build prompt adds its module here.
BUILT_MODULES = (
    "accounts",
    "setup",
    "academics",
    "patients",
    "diagnosis",
    "media",
    "workcards",
    "scheduling",
    "referrals",
    "maintenance",
    "notifications",
    "reports",
)

# Functions of modules not built yet that already answer (they no longer raise
# NotImplementedError). P1.4's logging notify was replaced when P1.10 built notifications.
BUILT_FUNCTIONS: dict[str, frozenset[str]] = {}


@dataclass(frozen=True)
class Contract:
    module: str
    protocol: type
    service: type
    fake: type
    # The facade the module's container hands out (an instance of ``service``).
    build: Callable[[], object]


def _title(module: str) -> str:
    return module.capitalize()


def contract_of(module: str) -> Contract:
    """``SetupFacade``, ``SetupFacadeService`` and ``InMemorySetupFacade`` for ``"setup"``."""
    facade = import_module(f"apps.{module}.application.facade")
    fakes = import_module(f"apps.{module}.testing")
    container = import_module(f"apps.{module}.container")
    name = _title(module)
    return Contract(
        module=module,
        protocol=getattr(facade, f"{name}Facade"),
        service=getattr(facade, f"{name}FacadeService"),
        fake=getattr(fakes, f"InMemory{name}Facade"),
        build=container.facade,
    )
