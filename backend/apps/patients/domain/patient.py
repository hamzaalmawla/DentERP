# ruff: noqa: RUF001, RUF002, RUF003 -- Arabic letters and digits are the subject here
"""Patient details: how they are checked, normalized for search and duplicate checks, and how
file numbers look (DB-08, DB-10). Plain Python.

Names are compared in a normalized form, so "أحمد" typed with or without hamza, a final "ة"
typed as "ه", or stray diacritics never hide a duplicate or a search hit. Phones and national
IDs keep only their digits, with Arabic-Indic digits turned into 0-9.
"""

import re
from dataclasses import dataclass, replace
from datetime import date

from apps.core.domain.i18n import _

from .errors import InvalidDetailError
from .values import Sex

FULL_NAME_MAX = 150
NATIONAL_ID_MAX = 20
PHONE_MAX = 30
JOB_MAX = 100
ADDRESS_MAX = 255
PHONE_MIN_DIGITS = 6
EARLIEST_BIRTH = date(1900, 1, 1)

# Arabic diacritics (tashkeel), the superscript alef and the tatweel.
_TASHKEEL = re.compile("[ً-ْٰـ]")
_LETTERS = str.maketrans({"أ": "ا", "إ": "ا", "آ": "ا", "ٱ": "ا", "ى": "ي", "ة": "ه"})
# Arabic-Indic (٠-٩) and Extended Arabic-Indic (۰-۹) digits.
_DIGITS = str.maketrans(
    {**{chr(0x0660 + i): str(i) for i in range(10)}, **{chr(0x06F0 + i): str(i) for i in range(10)}}
)
_SPACES = re.compile(r"\s+")
_FILE_NO = re.compile(r"^(\d{4})-(\d{6,})$")


def single_spaces(text: str) -> str:
    return _SPACES.sub(" ", text or "").strip()


def normalize_name(name: str) -> str:
    """The form names are matched in: Arabic alef forms → ا, ى → ي, ة → ه, no diacritics, lower
    case, single spaces."""
    text = _TASHKEEL.sub("", name or "").translate(_LETTERS)
    return single_spaces(text).casefold()


def to_ascii_digits(text: str) -> str:
    return (text or "").translate(_DIGITS)


def normalize_phone(phone: str) -> str:
    """Digits only, Arabic-Indic digits converted."""
    return "".join(ch for ch in to_ascii_digits(phone) if ch.isdigit() and ch.isascii())


def normalize_national_id(national_id: str | None) -> str | None:
    """Digits converted and spaces removed; ``None`` when empty."""
    text = re.sub(r"[\s-]", "", to_ascii_digits(national_id or ""))
    return text or None


def format_file_no(year: int, number: int) -> str:
    """``2026-000123``: the year and the number within it."""
    return f"{year:04d}-{number:06d}"


def parse_file_no(file_no: str) -> tuple[int, int] | None:
    match = _FILE_NO.match(file_no or "")
    return (int(match[1]), int(match[2])) if match else None


@dataclass(frozen=True, slots=True)
class PatientDetails:
    """What reception types on the registration form (DB-08). No clinical data."""

    full_name: str
    sex: Sex | str
    date_of_birth: date | None = None
    national_id: str | None = None
    phone: str = ""
    job: str = ""
    address: str = ""


def clean_details(details: PatientDetails, *, today: date) -> PatientDetails:
    """The details trimmed and checked; raises ``InvalidDetailError`` on the first bad value."""
    full_name = single_spaces(details.full_name)
    if not full_name:
        raise InvalidDetailError(
            "full_name_required", _("Enter the patient's full name."), "full_name"
        )
    if len(full_name) > FULL_NAME_MAX:
        raise InvalidDetailError("full_name_too_long", _("The name is too long."), "full_name")
    try:
        sex = Sex(details.sex)
    except ValueError:
        raise InvalidDetailError("sex_invalid", _("Choose male or female."), "sex") from None
    birth = details.date_of_birth
    if birth is not None and birth > today:
        raise InvalidDetailError(
            "date_of_birth_in_future",
            _("The date of birth cannot be in the future."),
            "date_of_birth",
        )
    if birth is not None and birth < EARLIEST_BIRTH:
        raise InvalidDetailError(
            "date_of_birth_invalid", _("Check the date of birth."), "date_of_birth"
        )
    national_id = normalize_national_id(details.national_id)
    if national_id is not None and (
        not national_id.isdigit() or len(national_id) > NATIONAL_ID_MAX
    ):
        raise InvalidDetailError(
            "national_id_invalid",
            _("The national ID may contain digits only (at most 20)."),
            "national_id",
        )
    phone = single_spaces(to_ascii_digits(details.phone))
    if phone and (len(normalize_phone(phone)) < PHONE_MIN_DIGITS or len(phone) > PHONE_MAX):
        raise InvalidDetailError("phone_invalid", _("Check the phone number."), "phone")
    job = single_spaces(details.job)
    if len(job) > JOB_MAX:
        raise InvalidDetailError("job_too_long", _("The job is too long."), "job")
    address = single_spaces(details.address)
    if len(address) > ADDRESS_MAX:
        raise InvalidDetailError("address_too_long", _("The address is too long."), "address")
    return replace(
        details,
        full_name=full_name,
        sex=sex,
        national_id=national_id,
        phone=phone,
        job=job,
        address=address,
    )
