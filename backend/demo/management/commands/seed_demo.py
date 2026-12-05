"""``python manage.py seed_demo``: demo data for development and staging (P1.12).

Loads the default setup data and courses first (``seed_defaults``, ``seed_academics``), the
``demo_<role>`` users (``create_demo_users``), then the demo itself through the services of
every module: 20 students and a second supervisor, enrollments and supervisor scopes, floor
plans, a week of chair distribution, 30 patients with diagnoses, referrals and cases in every
state, rounds and tickets, and a board grant (see ``demo/seeder.py``). Every demo user has
the same password (``--password``; default ``Spu-Demo-2026``).

Refuses to run unless ``DEMO_DATA_ALLOWED`` is on (development and staging settings, never
production). Runs in one transaction; when the demo is already there nothing more is made, so
running it twice creates no duplicates. No push is sent while Firebase is not configured
(``FIREBASE_CREDENTIALS_FILE`` empty).
"""

from django.conf import settings
from django.core.management.base import BaseCommand, CommandError
from django.db import transaction

from demo.seeder import DEFAULT_PASSWORD, DemoSeeder


class Command(BaseCommand):
    help = "Load the demo data (development and staging only; safe to run again)."

    def add_arguments(self, parser):
        parser.add_argument(
            "--password",
            default=DEFAULT_PASSWORD,
            help=f"Password of every demo user (default: {DEFAULT_PASSWORD}).",
        )

    def handle(self, *args, password: str, **options):
        if not settings.DEMO_DATA_ALLOWED:
            raise CommandError(
                "Demo data is for development and staging only (DEMO_DATA_ALLOWED is off)."
            )
        with transaction.atomic():
            report = DemoSeeder(password).seed()
        if report.already:
            self.stdout.write("The demo data is already loaded; nothing changed.")
            return
        for kind, count in sorted(report.made.items()):
            self.stdout.write(f"{kind}: {count}")
        self.stdout.write(
            self.style.SUCCESS(
                f"Demo data loaded. Every demo user's password: {password} "
                "(demo_<role>, demo_supervisor_endo, demo_student_01 to demo_student_20)."
            )
        )
