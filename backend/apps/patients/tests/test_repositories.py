"""The ORM adapters against PostgreSQL: file numbers under concurrency, the constraints, search
and scope, the history of details (DB-11), and search speed on 20,000 patients."""

import threading
import time
from datetime import UTC, date, datetime

import pytest
from django.db import IntegrityError, connection, transaction
from django.utils import timezone

from apps.accounts.models import User
from apps.core.domain.errors import ConflictError
from apps.patients import container
from apps.patients.application.dtos import AssignmentPurpose, PatientScope, QueueStatus
from apps.patients.application.services import (
    EditPatientDetailsCommand,
    RegisterPatientCommand,
)
from apps.patients.domain.patient import format_file_no, normalize_name, normalize_phone
from apps.patients.infrastructure.repositories import (
    OrmAssignmentRepository,
    OrmDiagnosisQueueRepository,
    OrmFileNumberGenerator,
    OrmPatientRepository,
)
from apps.patients.models import DiagnosisQueueEntry, Patient, PatientAssignment

from .conftest import actor_of
from .helpers import details

AT = datetime(2026, 12, 1, 9, 0, tzinfo=UTC)
EVERYONE = PatientScope(everything=True)


def _register(user, **values):
    return container.register_patient().execute(
        actor_of(user, "reception"), RegisterPatientCommand(details(**values))
    )


@pytest.mark.django_db
class TestFileNumbers:
    def test_sequential_per_year(self):
        numbers = OrmFileNumberGenerator()
        with transaction.atomic():
            assert numbers.next_file_no(2026) == "2026-000001"
            assert numbers.next_file_no(2026) == "2026-000002"
            assert numbers.next_file_no(2027) == "2027-000001"

    def test_a_failed_registration_leaves_no_gap(self, world):
        _register(world.reception)
        with pytest.raises(ConflictError):  # the same national ID
            _register(world.reception)

        assert _register(world.reception, national_id="9", phone="").file_no.endswith("000002")


@pytest.mark.django_db(transaction=True)  # real commits, from two threads
def test_us09_two_registrations_at_the_same_time_get_different_numbers():
    # The service checks the actor's role; the user only has to exist (for the audit log).
    reception = User.objects.create_user("reception", "Strong-Pass-2026", full_name_ar="استقبال")
    barrier = threading.Barrier(2)
    numbers, errors = [], []

    def register(national_id):
        try:
            barrier.wait()
            numbers.append(_register(reception, national_id=national_id, phone="").file_no)
        except Exception as error:  # pragma: no cover - reported below
            errors.append(error)
        finally:
            connection.close()

    threads = [threading.Thread(target=register, args=(n,)) for n in ("111", "222")]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()

    assert errors == []
    year = timezone.localdate().year  # the service numbers files by the Damascus year
    assert sorted(numbers) == [format_file_no(year, 1), format_file_no(year, 2)]


@pytest.mark.django_db
class TestConstraints:
    def test_national_id_unique_when_set(self, world):
        _register(world.reception, national_id=None)
        _register(world.reception, national_id=None, phone="")  # two empty IDs are fine
        _register(world.reception, national_id="5", phone="0911111111")

        with pytest.raises(IntegrityError), transaction.atomic():
            Patient.objects.create(
                file_no="2026-999999", full_name="x", sex="male", national_id="5"
            )

    def test_one_waiting_entry_per_patient(self, world):
        patient = _register(world.reception)
        queue = OrmDiagnosisQueueRepository()
        queue.create(patient.id, world.clinic.pk, AT)

        with pytest.raises(IntegrityError), transaction.atomic():
            queue.create(patient.id, world.other_clinic.pk, AT)

    def test_one_active_assignment_per_patient_student_purpose_and_case(self, world):
        patient = _register(world.reception)
        assignments = OrmAssignmentRepository()
        first = assignments.create(
            patient.id, world.student.pk, AssignmentPurpose.DIAGNOSIS, None, AT
        )

        with pytest.raises(IntegrityError), transaction.atomic():
            assignments.create(patient.id, world.student.pk, AssignmentPurpose.DIAGNOSIS, None, AT)

        assignments.end(first.id, AT)
        assert assignments.create(
            patient.id, world.student.pk, AssignmentPurpose.DIAGNOSIS, None, AT
        ).active


@pytest.mark.django_db
class TestPatientRepository:
    def test_search_by_each_key(self, world):
        first = _register(
            world.reception, full_name="أسامة الحمصي", national_id="0101", phone="0944 555 666"
        )
        _register(world.reception, full_name="رنا", national_id="0202", phone="0911 000 000")
        repository = OrmPatientRepository()

        for text in (first.file_no, "000001", "0101", "اسامه", "الحِمصي", "555666", "٠٩٤٤"):
            page = repository.search(EVERYONE, text, 0, 20)
            assert [p.id for p in page.items] == [first.id], text

    def test_scope_of_a_student_and_a_supervisor(self, world):
        assigned = _register(world.reception)
        queued_elsewhere = _register(world.reception, national_id="2", phone="")
        OrmAssignmentRepository().create(
            assigned.id, world.student.pk, AssignmentPurpose.DIAGNOSIS, None, AT
        )
        OrmDiagnosisQueueRepository().create(queued_elsewhere.id, world.other_clinic.pk, AT)
        repository = OrmPatientRepository()

        student = PatientScope(student_id=world.student.pk)
        assert [p.id for p in repository.search(student, "", 0, 20).items] == [assigned.id]
        assert repository.get_in_scope(student, queued_elsewhere.id) is None

        supervisor = container.resolve_scope().for_actor(actor_of(world.supervisor, "supervisor"))
        assert supervisor.clinic_ids == {world.clinic.pk}
        assert supervisor.student_ids == {world.student.pk, world.other_student.pk}
        assert [p.id for p in repository.search(supervisor, "", 0, 20).items] == [assigned.id]
        other = container.resolve_scope().for_actor(actor_of(world.other_supervisor, "supervisor"))
        assert [p.id for p in repository.search(other, "", 0, 20).items] == [queued_elsewhere.id]

    def test_same_name_and_phone(self, world):
        first = _register(world.reception, full_name="أحمد العلي", phone="0933123456")

        matches = OrmPatientRepository().same_name_and_phone(
            normalize_name("احمد العلي"), normalize_phone("٠٩٣٣١٢٣٤٥٦")
        )

        assert [m.id for m in matches] == [first.id]

    def test_summaries_by_id_in_one_query(self, world, django_assert_num_queries):
        first = _register(world.reception)
        second = _register(world.reception, national_id="2", phone="0944000000")
        gone = _register(world.reception, national_id="3", phone="0955000000")
        Patient.all_objects.filter(pk=gone.id).update(is_active=False)

        with django_assert_num_queries(1):
            summaries = OrmPatientRepository().summaries([second.id, first.id, gone.id, 999_999])

        assert sorted(s.id for s in summaries) == [first.id, second.id]
        assert {s.id: s.file_no for s in summaries} == {
            first.id: first.file_no,
            second.id: second.file_no,
        }
        assert OrmPatientRepository().summaries([]) == []

    def test_editing_details_writes_a_history_row(self, world):
        patient = _register(world.reception)

        container.edit_patient_details().execute(
            actor_of(world.reception, "reception"),
            EditPatientDetailsCommand(patient.id, details(address="حلب")),
        )

        history = Patient.objects.get(pk=patient.id).history.order_by("history_id")
        assert [h.history_type for h in history] == ["+", "~"]
        assert [h.address for h in history] == ["دمشق", "حلب"]
        changes = history.last().diff_against(history.first()).changes
        assert [c.field for c in changes] == ["address"]

    def test_counts(self, world):
        patient = _register(world.reception)
        OrmDiagnosisQueueRepository().create(patient.id, world.clinic.pk, AT)
        repository = OrmPatientRepository()
        # Registration days are Damascus days, not UTC days.
        today = timezone.localdate(Patient.objects.get(pk=patient.id).created_at)

        assert repository.registered_count(today, today) == 1
        assert OrmDiagnosisQueueRepository().waiting_count([world.clinic.pk]) == 1
        assert OrmDiagnosisQueueRepository().waiting_count([world.other_clinic.pk]) == 0

    def test_a_registration_after_21_utc_counts_for_the_next_damascus_day(self, world, monkeypatch):
        # 22:30 UTC on 3 Dec is 01:30 on 4 Dec in Damascus (UTC+3).
        late = datetime(2026, 12, 3, 22, 30, tzinfo=UTC)
        monkeypatch.setattr(timezone, "now", lambda: late)  # the clock and ``auto_now_add``
        patient = _register(world.reception)
        repository = OrmPatientRepository()

        assert Patient.objects.get(pk=patient.id).created_at == late
        assert repository.registered_count(date(2026, 12, 4), date(2026, 12, 4)) == 1
        assert repository.registered_count(date(2026, 12, 3), date(2026, 12, 3)) == 0

    def test_queue_entries_by_status_and_day(self, world):
        patient = _register(world.reception)
        queue = OrmDiagnosisQueueRepository()
        entry = queue.create(patient.id, world.clinic.pk, AT)
        queue.mark_assigned(entry.id, world.student.pk, world.supervisor.pk, AT)

        assigned = queue.entries(status=QueueStatus.ASSIGNED, sent_on=timezone.localdate(AT))
        assert [e.assigned_student_id for e in assigned] == [world.student.pk]
        assert queue.entries(status=QueueStatus.WAITING) == []
        assert DiagnosisQueueEntry.objects.get().assigned_by == world.supervisor


@pytest.mark.django_db
def test_search_is_under_2_seconds_on_20000_patients(world):
    """DB-10: search by file number, national ID, name or phone on 20,000 patients."""
    names = ["أحمد", "محمد", "سامر", "رنا", "فاطمة", "خالد", "ليلى", "يوسف"]
    rows = []
    for n in range(1, 20_001):
        name = f"{names[n % 8]} {names[(n // 8) % 8]} {n}"
        phone = f"09{n:08d}"
        rows.append(
            Patient(
                file_no=format_file_no(2026, n),
                full_name=name,
                name_normalized=normalize_name(name),
                national_id=f"{n:011d}",
                phone=phone,
                phone_normalized=phone,
                sex="male",
            )
        )
    Patient.objects.bulk_create(rows, batch_size=5000)
    with connection.cursor() as cursor:
        cursor.execute("ANALYZE patients_patient")
    reception = actor_of(world.reception, "reception")
    queries = container.patient_queries()

    for text in ("2026-012345", "00000012345", "سامر رنا 1234", "0900012345", "فاطمه", "12345"):
        started = time.perf_counter()
        page = queries.search(reception, text)
        elapsed = time.perf_counter() - started
        assert page.total >= 1, text
        assert elapsed < 2, (text, elapsed)

    assert PatientAssignment.objects.count() == 0
