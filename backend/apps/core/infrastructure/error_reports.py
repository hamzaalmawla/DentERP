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
    """Start Sentry with ``initialize`` (``sentry_sdk.init``). Without a DSN nothing is called.

    A wrong DSN is logged, without its value, and never stops the server.
    """
    if not dsn.strip():
        return False
    try:
        initialize(
            dsn=dsn.strip(),
            environment=environment,
            before_send=scrub_event,
            # Errors only: no performance data and no sessions.
            before_send_transaction=lambda event, hint: None,
            auto_session_tracking=False,
            # The scrubber removes these too; not collecting them is the first line of defence.
            send_default_pii=False,
            include_local_variables=False,
            max_request_body_size="never",
            max_breadcrumbs=0,
        )
    except Exception as error:
        logger.error("Error reports are off: Sentry did not start (%s).", type(error).__name__)
        return False
    return True
