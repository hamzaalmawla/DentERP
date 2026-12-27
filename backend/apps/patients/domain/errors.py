"""Errors of the patients module. Each has a stable ``code`` the app and the dashboard react to.

An error about one value carries ``details["field"]``, the name of that value, so the dashboard
shows it on the right form field.
"""

from collections.abc import Sequence

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError
from apps.core.domain.i18n import _


class InvalidDetailError(DomainError):
    """A patient detail breaks a rule; ``field`` names it."""

    def __init__(self, code: str, message: str, field: str) -> None:
        super().__init__(code, message, {"field": field})


class DuplicateNationalIdError(ConflictError):
    """DB-08: another patient already has this national ID. Saving is blocked."""

    def __init__(self, file_no: str) -> None:
        super().__init__(
            "duplicate_national_id",
            _("A patient with this national ID is already registered (file %(file_no)s)."),
            {"field": "national_id", "file_no": file_no},
        )


class PossibleDuplicateError(ConflictError):
    """DB-08: patients with the same name and phone exist. The user looks at them and confirms
    (``confirm_duplicate``) to save anyway."""

    def __init__(self, file_nos: Sequence[str]) -> None:
        super().__init__(
            "possible_duplicate",
            _(
                "A patient with the same name and phone is already registered "
                "(file %(file_nos)s). Check that this is a different person, then confirm."
            ),
            {"file_nos": ", ".join(file_nos), "matches": list(file_nos)},
        )


class ReceptionRequiredError(AccessDeniedError):
    def __init__(self) -> None:
        super().__init__(
            "permission_denied",
            _("Only reception or the system administrator can register and edit patients."),
        )


class CancelWaitingRefusedError(AccessDeniedError):
    def __init__(self) -> None:
        super().__init__(
            "permission_denied",
            _("Only reception or a supervisor of the clinic can cancel a waiting patient."),
        )


class SupervisorRequiredError(AccessDeniedError):
    def __init__(self) -> None:
        super().__init__("permission_denied", _("Only a supervisor can do this."))
