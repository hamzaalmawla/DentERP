"""P1.12 step 3: every Release 1 requirement and user story has a test that names it.

The IDs come from docs/SRS.md (functional requirements marked Must, business rules, user
stories), minus what docs/build-prompts.md section 1 defers to later releases and what only
the mobile app can do (phase 2). A test "names" an ID when its file mentions it (test names,
docstrings or comments, for example ``test_us13_…`` or "BR-05"), or when ``COVERED_BY``
points at an existing test that checks it under another name. The gaps the backend does not
cover are listed in ``KNOWN_GAPS`` with the reason, so a new gap fails this test and a closed
one must be removed from the list.
"""

import re
from pathlib import Path

import pytest
from django.conf import settings

BACKEND = Path(settings.BASE_DIR)
SRS = BACKEND.parent / "docs" / "SRS.md"

# docs/build-prompts.md section 1, "Deferred to later releases".
DEFERRED = {
    "ST-10", "BR-10", "US-05", "US-06", "US-07",  # labs
    "SV-10", "US-23", "ST-13", "SV-12",  # case finder, logbook, student progress screen
    "SYS-08",  # PDF printouts
    "DB-19", "MT-09",  # merge duplicate patients, round reminders
}  # fmt: skip

# Requirements that are the mobile app's alone (phase 2): screens, the phone's camera and
# upload queue, the language switch. Their backend parts are covered under other IDs.
MOBILE_ONLY = {"ST-11", "ST-15", "NFR-10"}

# Tests that check a requirement without naming it: "path::test_function" under backend/.
COVERED_BY = {
    "BR-01": "apps/patients/tests/test_services.py::test_us09_file_numbers_are_unique_and_sequential",  # noqa: E501
    "BR-03": "apps/patients/tests/test_services.py::test_the_old_student_loses_access",
    "BR-06": "apps/workcards/tests/test_services.py::test_submit_out_of_order_is_refused",
    "BR-13": "apps/core/tests/test_base_model.py::test_delete_raises",
    "BR-14": "tests/test_release1_traceability.py::test_br14_no_table_records_a_fee_or_payment",
    "DB-14": "apps/maintenance/tests/test_dashboard.py::test_board_shows_clinics_chairs_and_open_tickets",  # noqa: E501
    "MT-01": "apps/accounts/tests/test_api_auth.py::test_every_role_can_log_in",
    "MT-02": "apps/maintenance/tests/test_queries.py::test_clinics_with_chair_counts_and_open_tickets",  # noqa: E501
    "ST-04": "apps/patients/tests/test_api.py::test_the_record_with_the_alerts_first",
    "ST-07": "apps/workcards/tests/test_api.py::test_student_reads_own_cards_and_case",
    "SV-01": "apps/accounts/tests/test_api_auth.py::test_every_role_can_log_in",
    "SV-13": "apps/maintenance/tests/test_dashboard.py::test_supervisor_reports_a_fault",
    "US-08": "apps/workcards/tests/test_services.py::test_cards_show_progress_with_grades",
}  # fmt: skip

# Release 1 IDs the backend does not cover as a whole, and why.
HOME = (
    "Home screen of the app: no single endpoint; the app (phase 2) builds it from endpoints "
    "tested under their own IDs"
)
KNOWN_GAPS: dict[str, str] = {
    "ST-02": HOME + " (/schedule/, /clinics/{id}/today/, /approvals/, /notifications/).",
    "SV-02": HOME + " (/approvals/, /clinics/{id}/today/, /referrals/?direction=in, "
    "/diagnosis-queue/).",
}


def _ids() -> set[str]:
    if not SRS.exists():  # the dev container mounts backend/ only; CI has the whole repository
        pytest.skip("docs/SRS.md is not in this checkout")
    text = SRS.read_text(encoding="utf-8")
    ids = set()
    for line in text.splitlines():
        found = re.match(r"\|\s*((?:DB|ST|SV|MT|SYS|BR|US)-\d+)\s*\|(.*)", line)
        if not found:
            continue
        code, rest = found.groups()
        cells = [c.strip() for c in rest.strip().strip("|").split("|")]
        functional = not code.startswith(("BR-", "US-"))
        if functional and cells[-1] != "Must":
            continue
        ids.add(code)
    return ids - DEFERRED - MOBILE_ONLY


def _named_in_tests() -> set[str]:
    named = set()
    # "BR-05", "us13" in test_us13_…, "sv09"; never inside a longer word ("test01").
    pattern = re.compile(r"(?<![A-Za-z])(DB|ST|SV|MT|SYS|BR|US)[-_]?0*(\d+)(?!\d)", re.IGNORECASE)
    for path in BACKEND.rglob("test*.py"):
        if ".venv" in path.parts or path.resolve() == Path(__file__).resolve():
            continue
        for prefix, number in pattern.findall(path.read_text(encoding="utf-8")):
            named.add(f"{prefix.upper()}-{int(number):02d}")
    return named


def test_the_srs_lists_are_read():
    ids = _ids()
    assert {"DB-01", "SV-15", "MT-07", "SYS-10", "BR-15", "US-26"} <= ids
    assert {"DB-25", "ST-16", "SV-16", "BR-16", "US-27"} <= ids  # P1.13
    assert not ids & DEFERRED


def test_every_release1_requirement_and_user_story_has_a_test():
    missing = sorted(_ids() - _named_in_tests() - set(COVERED_BY) - set(KNOWN_GAPS))

    assert missing == []


def test_known_gaps_are_still_gaps():
    closed = sorted(set(KNOWN_GAPS) & _named_in_tests())

    assert closed == [], "remove these from KNOWN_GAPS"


def test_every_covering_test_exists():
    absent = []
    for code, target in COVERED_BY.items():
        path, name = target.split("::")
        if f"def {name}(" not in (BACKEND / path).read_text(encoding="utf-8"):
            absent.append(f"{code}: {target}")

    assert absent == []


def test_br14_no_table_records_a_fee_or_payment():
    """BR-14: patients pay no fees, and the system records no payments."""
    from django.apps import apps

    money = re.compile(r"fee|payment|price|amount|invoice|cost", re.IGNORECASE)
    found = [
        f"{model._meta.label}.{f.name}"
        for model in apps.get_models()
        if model._meta.app_label not in {"auth", "contenttypes", "sessions", "admin"}
        for f in model._meta.get_fields()
        if money.search(f.name) or money.search(model.__name__)
    ]

    assert found == []
