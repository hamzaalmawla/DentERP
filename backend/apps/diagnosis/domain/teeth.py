"""FDI tooth numbers (two digits: quadrant, then tooth), as on F1.

Permanent teeth: quadrants 1 to 4, teeth 1 to 8 (11-48). Primary teeth: quadrants 5 to 8,
teeth 1 to 5 (51-85).
"""

from dataclasses import dataclass

from apps.core.domain.errors import DomainError
from apps.core.domain.i18n import _

PERMANENT_TEETH = frozenset(q * 10 + t for q in range(1, 5) for t in range(1, 9))
PRIMARY_TEETH = frozenset(q * 10 + t for q in range(5, 9) for t in range(1, 6))
VALID_TEETH = PERMANENT_TEETH | PRIMARY_TEETH


class InvalidToothError(DomainError):
    def __init__(self, tooth: object, field: str) -> None:
        super().__init__(
            "invalid_tooth",
            _("%(tooth)s is not an FDI tooth number."),
            {"tooth": tooth, "field": field},
        )


@dataclass(frozen=True, slots=True, order=True)
class FdiTooth:
    number: int

    def __post_init__(self) -> None:
        if isinstance(self.number, bool) or self.number not in VALID_TEETH:
            raise InvalidToothError(self.number, "tooth")

    @classmethod
    def parse(cls, value: object, *, field: str = "tooth") -> "FdiTooth":
        """The tooth for ``value``; ``invalid_tooth`` (naming ``field``) when it is not one."""
        if isinstance(value, bool) or not isinstance(value, int) or value not in VALID_TEETH:
            raise InvalidToothError(value, field)
        return cls(value)

    @property
    def quadrant(self) -> int:
        return self.number // 10

    @property
    def is_primary(self) -> bool:
        return self.number in PRIMARY_TEETH

    def __int__(self) -> int:
        return self.number
