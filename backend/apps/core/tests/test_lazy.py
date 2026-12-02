"""``core.container.lazy``: containers that need each other's facades (P1.2)."""

from apps.core import container


class Port:
    built = 0

    def __init__(self, name: str = "port") -> None:
        Port.built += 1
        self.name = name

    def greet(self, who: str) -> str:
        return f"{self.name} greets {who}"


def setup_function():
    Port.built = 0


def test_the_port_is_not_built_until_it_is_used():
    port = container.lazy(Port)

    assert Port.built == 0
    assert "not built yet" in repr(port)


def test_the_first_call_builds_the_port_and_forwards_it():
    port = container.lazy(Port)

    assert port.greet("academics") == "port greets academics"
    assert Port.built == 1
    assert "built" in repr(port)


def test_the_port_is_built_once():
    port = container.lazy(Port)

    port.greet("a")
    port.greet("b")
    assert port.name == "port"
    assert Port.built == 1


def test_two_containers_can_depend_on_each_other():
    """academics ↔ workcards: each container builds its facade with the other one lazily."""

    class Facade:
        def __init__(self, name, other):
            self.name, self.other = name, other

        def other_name(self):
            return self.other.name

    def academics():
        return Facade("academics", container.lazy(workcards))

    def workcards():
        return Facade("workcards", container.lazy(academics))

    assert academics().other_name() == "workcards"
    assert workcards().other.other_name() == "workcards"


def test_resolve_gives_the_real_port():
    port = container.lazy(lambda: Port("real"))

    assert isinstance(port.resolve(), Port)
    assert port.resolve() is port.resolve()
