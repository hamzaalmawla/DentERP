"""Error reports (Sentry): nothing without a DSN, and never a patient's or a user's data."""

import json

from apps.core.infrastructure.error_reports import REMOVED, scrub_event, start_error_reports

DSN = "https://key@errors.example.invalid/1"
SECRET = "SECRET-PERSONAL-DATA"


class FakeSentry:
    def __init__(self, error=None):
        self.calls = []
        self.error = error

    def init(self, **options):
        self.calls.append(options)
        if self.error:
            raise self.error


def full_event():
    """An event shaped like the SDK's, with personal data everywhere it could be."""
    return {
        "event_id": "a" * 32,
        "timestamp": "2026-12-22T10:00:00Z",
        "platform": "python",
        "level": "error",
        "logger": "django.request",
        "environment": "staging",
        "server_name": SECRET,
        "transaction": "/api/v1/patients/{id}/",
        "transaction_info": {"source": "route"},
        "exception": {
            "values": [
                {
                    "type": "IntegrityError",
                    "module": "django.db.utils",
                    "value": f"Key (national_id)=({SECRET}) already exists.",
                    "mechanism": {"type": "django", "data": {"x": SECRET}},
                    "stacktrace": {
                        "frames": [
                            {
                                "filename": "apps/patients/services.py",
                                "function": "execute",
                                "lineno": 12,
                                "context_line": "    self.patients.add(patient)",
                                "vars": {"full_name": SECRET},
                            }
                        ]
                    },
                }
            ]
        },
        "logentry": {"message": SECRET, "formatted": SECRET, "params": [SECRET]},
        "message": SECRET,
        "request": {
            "method": "POST",
            "url": f"https://x/api/v1/patients/{SECRET}/",
            "query_string": f"search={SECRET}",
            "headers": {"Authorization": SECRET},
            "cookies": {"sessionid": SECRET},
            "data": {"phone": SECRET},
            "env": {"REMOTE_ADDR": SECRET},
        },
        "user": {"id": 1, "username": SECRET, "ip_address": SECRET},
        "breadcrumbs": {"values": [{"message": SECRET}]},
        "extra": {"celery-job": {"args": [SECRET]}},
        "tags": {"patient": SECRET},
        "threads": {"values": [{"vars": SECRET}]},
        "contexts": {
            "runtime": {"name": "CPython", "version": "3.13", "build": SECRET},
            "trace": {"trace_id": "b" * 32, "description": SECRET},
            "response": {"body": SECRET},
        },
        "a_field_of_a_later_version": SECRET,
    }


def test_nothing_is_called_without_a_dsn():
    sentry = FakeSentry()

    assert start_error_reports("", "production", sentry.init) is False
    assert start_error_reports("  ", "production", sentry.init) is False
    assert sentry.calls == []


def test_with_a_dsn_sentry_starts_once_and_collects_no_personal_data():
    sentry = FakeSentry()

    assert start_error_reports(DSN, "staging", sentry.init) is True

    [options] = sentry.calls
    assert options["dsn"] == DSN
    assert options["environment"] == "staging"
    assert options["before_send"] is scrub_event
    for kind in ("log", "metric", "span"):
        assert options[f"before_send_{kind}"]({"body": SECRET}, {}) is None
    collected = options["data_collection"]
    assert collected["user_info"] is False
    assert collected["stack_frame_variables"] is False
    assert collected["http_bodies"] == []
    assert collected["cookies"] == collected["url_query_params"] == {"mode": "off"}
    assert options["trace_propagation_targets"] == []
    assert options["max_request_body_size"] == "never"
    assert options["max_breadcrumbs"] == 0


def test_a_wrong_dsn_is_logged_without_its_value_and_does_not_stop_the_server(caplog):
    sentry = FakeSentry(error=ValueError(f"bad dsn {DSN}"))

    assert start_error_reports(DSN, "staging", sentry.init) is False
    assert "Sentry did not start (ValueError)" in caplog.text
    assert DSN not in caplog.text


def test_no_personal_data_is_left_in_an_event():
    assert SECRET not in json.dumps(scrub_event(full_event(), {}))


def test_what_is_needed_to_find_the_error_is_kept():
    clean = scrub_event(full_event())

    [error] = clean["exception"]["values"]
    assert (error["type"], error["value"]) == ("IntegrityError", REMOVED)
    assert error["stacktrace"]["frames"] == [
        {
            "filename": "apps/patients/services.py",
            "function": "execute",
            "lineno": 12,
            "context_line": "    self.patients.add(patient)",
        }
    ]
    assert clean["request"] == {"method": "POST"}
    assert clean["transaction"] == "/api/v1/patients/{id}/"
    assert clean["contexts"]["runtime"] == {"name": "CPython", "version": "3.13"}


def test_a_transaction_named_after_the_real_address_is_removed():
    event = {"transaction": f"/patients/{SECRET}/", "transaction_info": {"source": "url"}}

    assert scrub_event(event) == {"contexts": {}}


def test_an_almost_empty_event_does_not_fail():
    event = {"level": "error", "exception": None, "request": None, "contexts": {"trace": None}}

    assert scrub_event(event) == {"level": "error", "contexts": {}}
