"""Celery tasks of the academics module (driving adapters: each calls one service)."""

from celery import shared_task

from apps.academics import container
from apps.core.application.dtos import Actor
from apps.core.infrastructure.request_context import acting_as


@shared_task(name="academics.import_student_batch")
def import_student_batch(import_id: int, user_id: int, role: str) -> None:
    """The next rows of a student import, on behalf of the administrator who started it. Each
    batch is its own task, so a file of any size stays under the task time limit."""
    with acting_as(user_id):
        container.run_student_import_batch().execute(import_id, Actor(user_id, role))


@shared_task(name="academics.forget_import_passwords")
def forget_import_passwords() -> int:
    """Celery beat, every hour: the passwords of imports older than 24 hours can no longer be
    shown (US-03)."""
    with acting_as(None):
        return container.forget_import_passwords().execute()
