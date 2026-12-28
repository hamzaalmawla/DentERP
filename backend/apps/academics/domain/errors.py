"""Errors of the academics module. Each has a stable ``code`` the dashboard reacts to.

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
    """Another record (active or not) already holds these values, which must be unique."""


class ReferenceNotFoundError(InvalidValueError):
    """The record a value points to does not exist or is deactivated."""


class AcademicsAdminRequiredError(AccessDeniedError):
    def __init__(self) -> None:
        super().__init__(
            "permission_denied",
            _("Only the system administrator can change courses and enrollments."),
        )


class ImportRunningError(ConflictError):
    """One student import at a time, so two files never create the same student twice."""

    def __init__(self) -> None:
        super().__init__(
            "import_running", _("A student import is still running. Wait until it finishes.")
        )


class InvalidGradeError(DomainError):
    def __init__(self) -> None:
        super().__init__("invalid_grade", _("The grade does not fit the grading scheme."))
