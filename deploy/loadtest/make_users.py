"""The 300 users of the load test (README.md in this folder). Staging and test stacks only.

Runs in the backend image after ``seed_demo`` and makes everything through the application
services, like the demo itself: ``load_student_001``… each with an Endodontics case to work on and
a diagnosis still in draft, ``load_supervisor_…``, ``load_technician_…``, ``load_reception_…`` and
``load_board_…`` (may open the live chair board). Then it plans the coming week again with all the
students. The password of every one of them is ``LOAD_PASSWORD``.
"""

import os
import sys
import time
from concurrent.futures import ProcessPoolExecutor

import django

sys.path.insert(0, os.getcwd())
django.setup()

from django.conf import settings  # noqa: E402
from django.db import connections  # noqa: E402

from apps.academics import container as academics  # noqa: E402
from apps.academics.application.services import SaveRecordCommand  # noqa: E402
from apps.academics.domain.records import Table  # noqa: E402
from apps.core.infrastructure.request_context import acting_as  # noqa: E402
from apps.scheduling import container as scheduling  # noqa: E402
from demo.seeder import ENDO_SUPERVISOR, FIRST_NAMES, DemoSeeder, _as  # noqa: E402

# The same numbers as in load.js.
STUDENTS, SUPERVISORS, TECHNICIANS, RECEPTION, BOARDS = 240, 35, 10, 5, 10
DIAGNOSIS_SUPERVISORS = 10  # the first ones; the others work in the treatment clinic
FIRST_NUMBER = 1000  # of the national IDs and phones, after those of the demo


class LoadSeeder(DemoSeeder):
    """The steps of the demo, for the demo users that are already there."""

    def connect(self) -> "LoadSeeder":
        self._clinics()
        p = self._people
        p.admin = _as(self._find("demo_super_admin", "super_admin").id, "super_admin")
        p.reception = _as(self._find("demo_reception", "reception").id, "reception")
        p.dean = _as(self._find("demo_dean", "dean").id, "dean")
        p.diag_sup = _as(self._find("demo_supervisor", "supervisor").id, "supervisor")
        p.endo_sup = _as(self._find(ENDO_SUPERVISOR, "supervisor").id, "supervisor")
        return self

    def user(self, role: str, name: str, number: int) -> int:
        university_id = f"2027{number:05d}" if role == "student" else ""
        return self._create_user(
            f"load_{name}", f"مستخدم {name}", f"Load {name}", role, university_id=university_id
        )

    def save(self, table: Table, values: dict) -> None:
        admin = self._people.admin
        with acting_as(admin.user_id):
            academics.save_record().execute(admin, SaveRecordCommand(table, values))

    def student(self, number: int) -> None:
        student = _as(self.user("student", f"student_{number:03d}", number), "student")
        for course in (self._diag_course, self._endo_course):
            self.save(
                Table.ENROLLMENT, {"student_id": student.user_id, "course_id": course.id}
            )
        # A patient treated by the student: a case with every step still to do.
        n = FIRST_NUMBER + 2 * number
        diagnosis_id = self._patient_with_draft(n, student)
        self._submit(diagnosis_id, student)
        referral_id = self._refer(diagnosis_id, self._approve(diagnosis_id), n)
        self._accept(referral_id)
        self._assign_referral(referral_id, student)
        # And one whose diagnosis the student is still writing.
        self._patient_with_draft(n + 1, student)

    def _patient_with_draft(self, n: int, student) -> int:
        first, sex = FIRST_NAMES[n % len(FIRST_NAMES)]
        patient_id = self._register(n, first, sex)
        self._assign(self._send_to_queue(patient_id), student)
        return self._draft(patient_id, student, n)

    def supervisor(self, number: int) -> None:
        user_id = self.user("supervisor", f"supervisor_{number:03d}", number)
        clinic = self._diag_clinic if number <= DIAGNOSIS_SUPERVISORS else self._endo_clinic
        self.save(Table.SUPERVISOR_SCOPE, {"supervisor_id": user_id, "clinic_id": clinic.id})

    def technician(self, number: int) -> None:
        self.user("technician", f"technician_{number:03d}", number)

    def reception(self, number: int) -> None:
        self.user("reception", f"reception_{number:03d}", number)

    def board(self, number: int) -> None:
        user_id = self.user("management", f"board_{number:03d}", number)
        dean = self._people.dean
        with acting_as(dean.user_id):
            scheduling.grant_board_access().execute(dean, user_id)


def make(job: tuple[str, int]) -> None:
    global _seeder
    if _seeder is None:
        _seeder = LoadSeeder(os.environ["LOAD_PASSWORD"]).connect()
    kind, number = job
    getattr(_seeder, kind)(number)


_seeder = None


def main() -> None:
    if not settings.DEMO_DATA_ALLOWED:
        sys.exit("Never on real patients' records: demo data is off in these settings.")
    seeder = LoadSeeder(os.environ["LOAD_PASSWORD"]).connect()
    if seeder._find("load_board_001", "management") is not None:
        sys.exit("The load users are already there.")
    connections.close_all()

    started = time.monotonic()
    processes = int(os.environ.get("PROCESSES", "4"))
    # Supervisors last: otherwise each patient above sends every one of them notifications.
    stages = [
        [("student", n) for n in range(1, STUDENTS + 1)],
        [("supervisor", n) for n in range(1, SUPERVISORS + 1)]
        + [("technician", n) for n in range(1, TECHNICIANS + 1)]
        + [("reception", n) for n in range(1, RECEPTION + 1)]
        + [("board", n) for n in range(1, BOARDS + 1)],
    ]
    with ProcessPoolExecutor(processes) as pool:
        for jobs in stages:
            list(pool.map(make, jobs))  # list: raises what a job raised
            print(f"{len(jobs)} users after {time.monotonic() - started:.0f} s", flush=True)
    seeder._distribution()
    print(f"The week is planned. Ready after {time.monotonic() - started:.0f} s")


if __name__ == "__main__":
    main()
