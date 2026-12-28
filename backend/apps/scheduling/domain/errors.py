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


# --- Distribution and attendance (P1.8) -----------------------------------------------------


class DateRangeError(DomainError):
    def __init__(self, max_days: int) -> None:
        super().__init__(
            "date_range_invalid",
            _("Choose a start date on or before the end date, at most %(max_days)s days."),
            {"field": "start", "max_days": max_days},
        )


class DayInPastError(DomainError):
    def __init__(self, day) -> None:
        super().__init__(
            "day_in_past",
            _("The distribution of a past day cannot be changed."),
            {"day": day.isoformat()},
        )


class CourseNotInClinicError(DomainError):
    def __init__(self) -> None:
        super().__init__(
            "course_not_in_clinic",
            _("This course does not run in this clinic."),
            {"field": "course_id"},
        )


class SessionNotInClinicError(DomainError):
    def __init__(self, session_id: int) -> None:
        super().__init__(
            "session_not_in_clinic",
            _("This session is not a session of the clinic."),
            {"field": "session_id", "session_id": session_id},
        )


class ChairNotInClinicError(DomainError):
    def __init__(self, chair_id: int) -> None:
        super().__init__(
            "chair_not_in_clinic",
            _("This chair is not a chair of the clinic."),
            {"field": "chair_id", "chair_id": chair_id},
        )


class ChairNotPlannableError(ConflictError):
    """BR-12 in the distribution: an out-of-service chair is never planned."""

    def __init__(self, chair_id: int) -> None:
        super().__init__(
            "chair_out_of_service",
            _("This chair is out of service and cannot be planned (BR-12)."),
            {"chair_id": chair_id},
        )


class ChairTakenError(ConflictError):
    def __init__(self, chair_id: int, day, session_id: int) -> None:
        super().__init__(
            "chair_taken",
            _("Another course already has this chair in this session."),
            {"chair_id": chair_id, "day": day.isoformat(), "session_id": session_id},
        )


class ChairFullError(DomainError):
    def __init__(self, chair_id: int, students_per_chair: int) -> None:
        super().__init__(
            "chair_full",
            _("A chair of this course takes at most %(students_per_chair)s students."),
            {"chair_id": chair_id, "students_per_chair": students_per_chair},
        )


class NotEnrolledError(DomainError):
    def __init__(self, student_id: int) -> None:
        super().__init__(
            "not_enrolled",
            _("Only students enrolled in the course can be planned."),
            {"field": "student_id", "student_id": student_id},
        )


class StudentTwiceError(ConflictError):
    def __init__(self, student_id: int, day, session_id: int) -> None:
        super().__init__(
            "student_twice",
            _("A student can be planned only once in a session of a day."),
            {"student_id": student_id, "day": day.isoformat(), "session_id": session_id},
        )


class StudentElsewhereError(ConflictError):
    """The same rule as ``StudentTwiceError`` across clinics and courses, so the same code; the
    message says where the student already is."""

    def __init__(
        self,
        student_id: int,
        day,
        session_id: int,
        *,
        university_id: str,
        clinic_number: str,
        start_time,
        end_time,
    ) -> None:
        super().__init__(
            "student_twice",
            _(
                "Student %(university_id)s is already planned on %(day)s in clinic "
                "%(clinic_number)s from %(start_time)s to %(end_time)s."
            ),
            {
                "student_id": student_id,
                "day": day.isoformat(),
                "session_id": session_id,
                "university_id": university_id,
                "clinic_number": clinic_number,
                "start_time": start_time.strftime("%H:%M"),
                "end_time": end_time.strftime("%H:%M"),
            },
        )


class AttendanceInFutureError(DomainError):
    def __init__(self) -> None:
        super().__init__(
            "attendance_in_future",
            _("Attendance can be marked only on the day of the session or after it."),
        )
