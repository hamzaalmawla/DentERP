"""Values of the scheduling module that other modules read through its DTOs."""

from enum import StrEnum


class ChairState(StrEnum):
    """A chair's state on the live chair board (P1.5b, decisions.md 3 Dec 2026), in the
    order the first match wins: out of service, busy, reserved, available."""

    OUT_OF_SERVICE = "out_of_service"
    BUSY = "busy"
    RESERVED = "reserved"  # planned in the distribution for the session now (P1.8)
    AVAILABLE = "available"


class OccupancyEndReason(StrEnum):
    """Why an occupancy ended: the supervisor freed the chair, or the session ended."""

    FREED = "freed"
    SESSION_END = "session_end"
