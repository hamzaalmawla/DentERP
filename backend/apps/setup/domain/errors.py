"""Errors of the setup module. Each has a stable ``code`` the app and the dashboard react to.

An error about one value carries ``details["field"]``, the name of that value, so the dashboard
shows it on the right form field.
"""

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError
from apps.core.domain.i18n import _


class InvalidValueError(DomainError):
    """A value breaks a rule; ``field`` names it."""

    def __init__(self, code: str, message: str, field: str, **details: object) -> None:
        super().__init__(code, message, {"field": field, **details})


class RecordTakenError(InvalidValueError):
    """Another record (active or not) already uses this value, which must be unique."""


class ReferenceNotFoundError(InvalidValueError):
    """The record a value points to does not exist or is deactivated."""


class SessionOverlapError(InvalidValueError):
    """Another active session of the same clinic, or of the same clinic type, shares some of
    these hours."""

    def __init__(
        self, session_id: int, *, name_ar: str, name_en: str, start_time, end_time, wanted
    ) -> None:
        wanted_start, wanted_end = wanted
        super().__init__(
            "session_overlap",
            # The Arabic text shows name_ar in the place of name_en, so the check that both
            # texts use the same placeholders is turned off for this message.
            _(
                # xgettext:no-python-format
                "The hours %(wanted_start)s to %(wanted_end)s overlap the session "
                "“%(name_en)s”, from %(start_time)s to %(end_time)s."
            ),
            "start_time",
            session_id=session_id,
            name_ar=name_ar,
            name_en=name_en,
            start_time=start_time.strftime("%H:%M"),
            end_time=end_time.strftime("%H:%M"),
            wanted_start=wanted_start.strftime("%H:%M"),
            wanted_end=wanted_end.strftime("%H:%M"),
        )


class SetupAdminRequiredError(AccessDeniedError):
    def __init__(self) -> None:
        super().__init__(
            "permission_denied", _("Only the system administrator can change the setup.")
        )


class ReasonRequiredError(DomainError):
    def __init__(self) -> None:
        super().__init__("reason_required", _("A reason is required."), {"field": "reason"})


class CurrentTermError(ConflictError):
    def __init__(self) -> None:
        super().__init__(
            "term_is_current",
            _("The current term cannot be deactivated. Make another term current first."),
        )


class ClinicHasWaitingPatientsError(ConflictError):
    def __init__(self, count: int) -> None:
        super().__init__(
            "clinic_has_waiting_patients",
            _(
                "The clinic cannot be deleted. Patients waiting in its diagnosis queue: "
                "%(count)d. Give them to a student or cancel them in the queue first."
            ),
            {"count": count},
        )


class ClinicHasSeatedStudentsError(ConflictError):
    def __init__(self, count: int) -> None:
        super().__init__(
            "clinic_has_seated_students",
            _(
                "The clinic cannot be deleted. Students seated in it now: %(count)d. Free "
                "their chairs first."
            ),
            {"count": count},
        )


class ChairCountError(InvalidValueError):
    def __init__(self, field: str = "chairs_to_add") -> None:
        super().__init__(
            "chair_count_invalid",
            _("The number of chairs to add must be between 1 and 100."),
            field,
        )


# --- Floor plan (P1.5b, DB-23) ------------------------------------------------------------


class LayoutTooSmallError(InvalidValueError):
    def __init__(self, cells: int, chairs: int) -> None:
        super().__init__(
            "layout_too_small",
            _("The floor plan needs at least one cell for each active chair of the clinic."),
            "layout_rows",
            cells=cells,
            chairs=chairs,
        )


class CellOutsideLayoutError(InvalidValueError):
    def __init__(self, chair_id: int) -> None:
        super().__init__(
            "cell_outside_layout",
            _("A chair is placed outside the floor plan."),
            "placements",
            chair_id=chair_id,
        )


class CellTakenError(InvalidValueError):
    def __init__(self, chair_id: int, other_chair_id: int) -> None:
        super().__init__(
            "cell_taken",
            _("Two chairs are placed in the same cell."),
            "placements",
            chair_id=chair_id,
            other_chair_id=other_chair_id,
        )


class LabelTakenError(InvalidValueError):
    def __init__(self, chair_id: int, label: str) -> None:
        super().__init__(
            "label_taken",
            _("Another chair of this clinic already has this label (it may be deactivated)."),
            "placements",
            chair_id=chair_id,
            label=label,
        )


class LabelTooLongError(InvalidValueError):
    def __init__(self, chair_id: int) -> None:
        super().__init__(
            "label_too_long",
            _("A chair label can have at most 20 characters."),
            "placements",
            chair_id=chair_id,
        )
