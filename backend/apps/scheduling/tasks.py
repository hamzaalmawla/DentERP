"""Celery tasks of the scheduling module (driving adapters: each calls one service)."""

from celery import shared_task

from apps.core.infrastructure.request_context import acting_as
from apps.scheduling import container


@shared_task(name="scheduling.end_finished_occupancies")
def end_finished_occupancies() -> int:
    """Celery beat, every minute: free the chairs whose session is over (BR-15)."""
    with acting_as(None):
        return container.end_finished_occupancies().execute()
