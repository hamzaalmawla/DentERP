"""``python manage.py grant_dean <username>``: give the dean role to a user (P1.5b).

Run on the server for the first dean; after that, a dean gives the role in the dashboard.
Safe to run again: a user who is already a dean is left as they are.
"""

from django.core.management.base import BaseCommand, CommandError

from apps.accounts import container
from apps.core.domain.errors import NotFoundError
from apps.core.infrastructure.request_context import acting_as


class Command(BaseCommand):
    help = "Give the dean role to a user (server only)."

    def add_arguments(self, parser):
        parser.add_argument("username")

    def handle(self, *args, username: str, **options):
        try:
            with acting_as(None):
                given = container.grant_dean().execute(username)
        except NotFoundError:
            raise CommandError(f"No active user named {username!r}.") from None
        if given:
            self.stdout.write(self.style.SUCCESS(f"{username} is now a dean."))
        else:
            self.stdout.write(f"{username} is already a dean; nothing changed.")
