"""Rules for the user records the system administrator keeps (DB-02)."""

import re

from .errors import FullNameRequiredError, InvalidUsernameError, StudyYearInvalidError

MAX_USERNAME_LENGTH = 150
_USERNAME = re.compile(r"^[\w.@+-]+$")


def validate_username(username: str) -> str:
    """A normalised username: letters, digits and ``. @ + - _``, at most 150 characters."""
    if not username or len(username) > MAX_USERNAME_LENGTH or not _USERNAME.match(username):
        raise InvalidUsernameError()
    return username


def validate_full_name(full_name_ar: str) -> str:
    name = full_name_ar.strip()
    if not name:
        raise FullNameRequiredError()
    return name


# The years of study a student can be in (the student import, SRS section 9).
FIRST_STUDY_YEAR = 1
LAST_STUDY_YEAR = 6


def validate_study_year(study_year: object) -> int | None:
    """``None`` when not given; otherwise a whole number in the study years."""
    if study_year is None or study_year == "":
        return None
    if isinstance(study_year, bool) or not isinstance(study_year, int):
        raise StudyYearInvalidError(FIRST_STUDY_YEAR, LAST_STUDY_YEAR)
    if not FIRST_STUDY_YEAR <= study_year <= LAST_STUDY_YEAR:
        raise StudyYearInvalidError(FIRST_STUDY_YEAR, LAST_STUDY_YEAR)
    return study_year
