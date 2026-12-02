"""``python manage.py seed_academics``: the default courses of Release 1.

Run after ``seed_defaults`` (``make seed`` runs both, in order): setup cannot import academics,
so the academic defaults have their own command. Loads ``apps/academics/seed/defaults.json``:
the 0-100 grading scheme, the Diagnosis course (run in the diagnosis clinic, no case
requirements, no steps) and the Endodontics course (run in the Endodontics clinic, students per
chair 1, steps in order) with its case requirements and its 7 step templates, both in the
current term (docs/build-prompts.md section 1). Safe to run again: records already there are
left as they are, so changes made in the dashboard are kept.
"""

from django.core.management.base import BaseCommand, CommandError

from apps.academics import container
from apps.core.domain.errors import NotFoundError
from apps.core.infrastructure.request_context import acting_as


class Command(BaseCommand):
    help = "Load the default courses (run after seed_defaults; safe to run again)."

    def handle(self, *args, **options):
        try:
            with acting_as(None):
                report = container.seed_academics().execute()
        except NotFoundError as error:
            raise CommandError(
                f"A setup record is missing ({error.details or 'the current term'}). "
                "Run `python manage.py seed_defaults` first."
            ) from error
        for table in sorted(report.created.keys() | report.existing.keys()):
            created, existing = report.created.get(table, 0), report.existing.get(table, 0)
            self.stdout.write(f"{table}: {created} created, {existing} already there")
        if any(report.created.values()):
            self.stdout.write(self.style.SUCCESS("Default academic data loaded."))
        else:
            self.stdout.write("Every default academic record already exists; nothing changed.")
