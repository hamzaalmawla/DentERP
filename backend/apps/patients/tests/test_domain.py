"""Patient details: normalization for search and duplicates, checks, file numbers."""

from dataclasses import replace
from datetime import date

import pytest

from apps.core.domain.errors import DomainError
from apps.patients.domain.patient import (
    clean_details,
    format_file_no,
    normalize_name,
    normalize_national_id,
    normalize_phone,
    parse_file_no,
)
from apps.patients.domain.values import Sex

from .helpers import details

TODAY = date(2026, 12, 1)


class TestNormalizeName:
    @pytest.mark.parametrize(
        ("typed", "normalized"),
        [
            ("أحمد", "احمد"),
            ("إبراهيم", "ابراهيم"),
            ("آمنة", "امنه"),
            ("مُحَمَّد", "محمد"),
            ("مصطفى", "مصطفي"),
            ("فاطمة", "فاطمه"),
            ("  سامر    الحمصي ", "سامر الحمصي"),
            ("عـــلي", "علي"),
            ("Sami  ALI", "sami ali"),
        ],
    )
    def test_forms_of_a_name_match(self, typed, normalized):
        assert normalize_name(typed) == normalized

    def test_two_spellings_of_one_name_are_equal(self):
        assert normalize_name("أسامة الحِمصي") == normalize_name("اسامه الحمصي")


class TestNormalizeDigits:
    def test_phone_keeps_digits_only(self):
        assert normalize_phone("+963 (933) 123-456") == "963933123456"

    def test_arabic_indic_digits_are_converted(self):
        assert normalize_phone("٠٩٣٣١٢٣٤٥٦") == "0933123456"
        assert normalize_phone("۰۹۳۳") == "0933"

    def test_national_id(self):
        assert normalize_national_id(" ٠١٠٢ 0304-050 ") == "01020304050"
        assert normalize_national_id("  ") is None
        assert normalize_national_id(None) is None


class TestFileNumber:
    def test_format(self):
        assert format_file_no(2026, 123) == "2026-000123"

    def test_parse(self):
        assert parse_file_no("2026-000123") == (2026, 123)
        assert parse_file_no("26-1") is None


class TestCleanDetails:
    def test_valid_details_are_trimmed(self):
        cleaned = clean_details(
            details(full_name="  أحمد   العلي ", national_id="٠١٠٢٠٣٠٤٠٥٠", job=" طالب "),
            today=TODAY,
        )

        assert cleaned.full_name == "أحمد العلي"
        assert cleaned.national_id == "01020304050"
        assert cleaned.job == "طالب"
        assert cleaned.sex is Sex.MALE

    def test_an_empty_national_id_is_none(self):
        assert clean_details(details(national_id=""), today=TODAY).national_id is None

    @pytest.mark.parametrize(
        ("values", "code", "field"),
        [
            ({"full_name": "  "}, "full_name_required", "full_name"),
            ({"full_name": "x" * 151}, "full_name_too_long", "full_name"),
            ({"sex": "other"}, "sex_invalid", "sex"),
            ({"date_of_birth": date(2026, 12, 2)}, "date_of_birth_in_future", "date_of_birth"),
            ({"date_of_birth": date(1850, 1, 1)}, "date_of_birth_invalid", "date_of_birth"),
            ({"national_id": "12AB"}, "national_id_invalid", "national_id"),
            ({"national_id": "1" * 21}, "national_id_invalid", "national_id"),
            ({"phone": "12-34"}, "phone_invalid", "phone"),
            ({"job": "x" * 101}, "job_too_long", "job"),
            ({"address": "x" * 256}, "address_too_long", "address"),
        ],
    )
    def test_each_bad_value_is_refused_on_its_field(self, values, code, field):
        with pytest.raises(DomainError) as error:
            clean_details(replace(details(), **values), today=TODAY)

        assert error.value.code == code
        assert error.value.details["field"] == field

    def test_no_phone_is_allowed(self):
        assert clean_details(details(phone=""), today=TODAY).phone == ""
