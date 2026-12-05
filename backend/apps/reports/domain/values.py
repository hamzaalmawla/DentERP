"""Values of the reports module. Plain Python: no Django."""

from dataclasses import dataclass
from enum import StrEnum


@dataclass(frozen=True, slots=True)
class Text:
    """A name kept in both languages; the page or the export picks one."""

    ar: str
    en: str = ""

    def pick(self, arabic: bool) -> str:
        return self.ar if arabic or not self.en else self.en


class CheckResult(StrEnum):
    """A chair in one round (F6/F18): not checked, every item fine, or a fault found."""

    NOT_CHECKED = "not_checked"
    OK = "ok"
    FAULT = "fault"
