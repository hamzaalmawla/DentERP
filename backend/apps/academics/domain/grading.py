"""Grading schemes (SRS section 4): a numeric score in a range, a list of codes, or pass / fail.

``check_grade`` is the one rule every step approval uses (``validate_grade``, P1.6).
"""

from collections.abc import Sequence
from decimal import Decimal, InvalidOperation

from .errors import InvalidGradeError
from .values import GradingType

PASS = "pass"
FAIL = "fail"
PASS_FAIL_CODES = (PASS, FAIL)


def as_decimal(value: object) -> Decimal | None:
    """``value`` as a ``Decimal``, or ``None`` when it is not a number."""
    if value is None or isinstance(value, bool) or value == "":
        return None
    try:
        number = Decimal(str(value))
    except InvalidOperation:
        return None
    return number if number.is_finite() else None


def check_grade(
    type: GradingType,
    *,
    min_value: Decimal | None,
    max_value: Decimal | None,
    codes: Sequence[str],
    value: object = None,
    code: str | None = None,
) -> None:
    """Raise ``invalid_grade`` unless the grade fits the scheme:

    - numeric: ``value`` is a number from ``min_value`` to ``max_value`` (both included);
    - code: ``code`` is one of ``codes`` (letters compared without case);
    - pass / fail: ``code`` is ``"pass"`` or ``"fail"``.
    """
    match GradingType(type):
        case GradingType.NUMERIC:
            number = as_decimal(value)
            valid = (
                number is not None
                and (min_value is None or number >= min_value)
                and (max_value is None or number <= max_value)
            )
        case GradingType.CODE:
            given = (code or "").strip().casefold()
            valid = bool(given) and given in {c.casefold() for c in codes}
        case GradingType.PASS_FAIL:
            valid = (code or "").strip().casefold() in PASS_FAIL_CODES
    if not valid:
        raise InvalidGradeError()
