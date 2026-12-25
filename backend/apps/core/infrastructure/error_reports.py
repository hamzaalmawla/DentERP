"""What an error report sent to Sentry may contain, and when one is sent at all (P3.1d).

The system holds medical records, so a report names the place of the error and nothing about
the people involved. ``scrub_event`` builds a new event from a list of allowed fields; anything
else, including fields a later Sentry version adds, is left out. In particular:

- the messages of exceptions (PostgreSQL puts the duplicate national ID in them), log texts,
  local variables, breadcrumbs, tags and extra data are never sent;
- of the request, only its method and the route pattern (``/patients/{id}/``), never the
  address, the query string, headers, cookies or body.
"""

import logging
from collections.abc import Callable, Mapping
from functools import partial
from typing import Any

logger = logging.getLogger(__name__)

REMOVED = "[removed]"

_EVENT_FIELDS = ("event_id", "timestamp", "platform", "level", "logger", "environment", "release")
_FRAME_FIELDS = (
    *("filename", "abs_path", "module", "function", "lineno", "in_app"),
    *("pre_context", "context_line", "post_context"),  # lines of our source code
)
_CONTEXTS = {"runtime": ("name", "version"), "trace": ("trace_id", "span_id")}
# Where Sentry took the transaction's name from. The others ("url") hold a real address.
_SAFE_TRANSACTION_SOURCES = {"route", "component", "task"}


# sentry-sdk 3: what it may collect by itself. Whatever is not named here is on by default.
_OFF = {"mode": "off"}
_COLLECT_NOTHING = {
    "user_info": False,
    "cookies": _OFF,
    "http_headers": {"request": _OFF},
    "http_bodies": [],
    "url_query_params": _OFF,
    "graphql": {"document": False, "variables": False},
    "gen_ai": {"inputs": False, "outputs": False},
    "mcp": {"inputs": False, "outputs": False},
    "database_query_data": False,
    "queues": False,
    "stack_frame_variables": False,
}


def _drop(item: Any, hint: Any) -> None:
    """A ``before_send_…`` that sends nothing."""


def _only(source: Any, fields: tuple[str, ...]) -> dict[str, Any]:
    if not isinstance(source, Mapping):
        return {}
    return {field: source[field] for field in fields if source.get(field) is not None}


def _exception(value: Mapping[str, Any]) -> dict[str, Any]:
    frames = (value.get("stacktrace") or {}).get("frames") or []
    return {
        **_only(value, ("type", "module")),
        "value": REMOVED,
        "stacktrace": {"frames": [_only(frame, _FRAME_FIELDS) for frame in frames]},
    }


def scrub_event(event: Mapping[str, Any], hint: Any = None) -> dict[str, Any]:
    """Sentry's ``before_send``: the event with only the allowed fields."""
    clean = _only(event, _EVENT_FIELDS)
    exceptions = (event.get("exception") or {}).get("values") or []
    if exceptions:
        clean["exception"] = {"values": [_exception(value) for value in exceptions]}
    if event.get("logentry"):
        clean["logentry"] = {"message": REMOVED}
    request = _only(event.get("request"), ("method",))
    if request:
        clean["request"] = request
    source = (event.get("transaction_info") or {}).get("source")
    if event.get("transaction") and source in _SAFE_TRANSACTION_SOURCES:
        clean["transaction"] = event["transaction"]
        clean["transaction_info"] = {"source": source}
    contexts = event.get("contexts") or {}
    kept = {name: _only(contexts.get(name), fields) for name, fields in _CONTEXTS.items()}
    clean["contexts"] = {name: context for name, context in kept.items() if context}
    return clean


def start_error_reports(dsn: str, environment: str, initialize: Callable[..., object]) -> bool:
    """Start Sentry with ``initialize`` (``sentry_sdk.init``, version 3); without a DSN, do not.

    A wrong DSN is logged, without its value, and never stops the server.
    """
    if not dsn.strip():
        return False
    try:
        initialize(
            dsn=dsn.strip(),
            environment=environment,
            before_send=scrub_event,
            # Errors only: no logs, metrics, performance data, sessions or statistics.
            before_send_log=_drop,
            before_send_metric=_drop,
            before_send_span=_drop,
            auto_session_tracking=False,
            send_client_reports=False,
            # No Sentry headers on our requests to other services (storage, Firebase).
            trace_propagation_targets=[],
            # The scrubber removes these too; not collecting them is the first line of defence.
            data_collection=_COLLECT_NOTHING,
            max_request_body_size="never",
            max_breadcrumbs=0,
        )
    except Exception as error:
        logger.error("Error reports are off: Sentry did not start (%s).", type(error).__name__)
        return False
    return True


def start_sentry(dsn: str, environment: str) -> bool:
    """Start the real Sentry (ADR-B1MV69Z2CRVTJ). Without a DSN it is not even imported."""
    if not dsn.strip():
        return False
    import sentry_sdk
    from sentry_sdk.integrations.logging import LoggingIntegration

    # Version 3 reports only errors that are raised. Ours that are logged instead, such as a
    # push that could not be sent, are reported too; the scrubber removes the text.
    logged_errors = LoggingIntegration(event_level=logging.ERROR)
    return start_error_reports(
        dsn, environment, partial(sentry_sdk.init, integrations=[logged_errors])
    )
