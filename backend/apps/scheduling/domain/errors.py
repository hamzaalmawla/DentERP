"""Errors of the scheduling module. Each has a stable ``code`` the app and the dashboard react
to (docs/contracts.md, scheduling)."""

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError
from apps.core.domain.i18n import _


class NoSessionNowError(DomainError):
    def __init__(self) -> None:
        super().__init__(
            "no_session_now",
            _("No session is running in this clinic now. Chairs are given during a session."),
        )


class ChairOutOfServiceError(ConflictError):
    def __init__(self) -> None:
        super().__init__(
            "chair_out_of_service", _("This chair is out of service and cannot be given (BR-12).")
        )


class ChairBusyError(ConflictError):
    def __init__(self) -> None:
        super().__init__("chair_busy", _("This chair is already busy. Free it first."))


class ChairNotBusyError(ConflictError):
    def __init__(self) -> None:
        super().__init__("chair_not_busy", _("Nobody is seated at this chair."))


class StudentsCountError(DomainError):
    def __init__(self) -> None:
        super().__init__(
            "students_count",
            _("Choose one to three students for the chair."),
            {"field": "student_ids"},
        )


class NotAStudentError(DomainError):
    def __init__(self, user_id: int) -> None:
        super().__init__(
            "not_a_student",
            _("Only active students can be seated at a chair."),
            {"field": "student_ids", "user_id": user_id},
        )


class StudentAlreadySeatedError(ConflictError):
    def __init__(self, student_id: int, chair_id: int) -> None:
        super().__init__(
            "student_already_seated",
            _("This student is already seated at another chair."),
            {"student_id": student_id, "chair_id": chair_id},
        )


class NotAnAdminError(DomainError):
    def __init__(self) -> None:
        super().__init__(
            "not_an_admin",
            _("Board access can only be given to a system administrator or a management user."),
            {"field": "user_id"},
        )


class DeanOnlyError(AccessDeniedError):
    def __init__(self) -> None:
        super().__init__(
            "permission_denied",
            _("Only the dean can give or remove access to the live chair board."),
        )
