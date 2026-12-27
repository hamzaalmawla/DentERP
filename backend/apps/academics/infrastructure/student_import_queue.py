"""Adapter of the ``StudentImportQueue`` port: sends the Celery task (run eagerly in tests)."""

from apps.core.application.dtos import Actor


class CeleryStudentImportQueue:
    def run_batch(self, import_id: int, actor: Actor) -> None:
        from apps.academics.tasks import import_student_batch  # it imports the container

        import_student_batch.delay(import_id, actor.user_id, actor.role)
