"""What a supervisor is warned about before seating students (BR-15). Nothing here refuses:
``SeatStudent`` does."""

from collections.abc import Iterable


def limit_passed(per_chair: Iterable[int | None]) -> int | None:
    """``per_chair`` has, for each chosen student, how many students their course allows at one
    chair (``None`` without a course in the clinic). The smallest number when more students are
    chosen than it, else ``None``."""
    numbers = tuple(per_chair)
    limits = [number for number in numbers if number is not None]
    if not limits or len(numbers) <= min(limits):
        return None
    return min(limits)
