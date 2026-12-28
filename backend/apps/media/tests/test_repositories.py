"""The ORM media repository against PostgreSQL."""

import threading

import pytest
from django.db import IntegrityError, connection, transaction

from apps.media.application.dtos import MediaKind, MediaOwner, OwnerKind
from apps.media.application.ports import MediaRepository
from apps.media.application.records import NewMedia
from apps.media.infrastructure.repositories import OrmMediaRepository
from apps.media.models import MediaFile

pytestmark = pytest.mark.django_db


@pytest.fixture
def people(django_user_model):
    from apps.patients.models import Patient

    student = django_user_model.objects.create_user("2021001", "Strong-Pass-2026")
    patient = Patient.objects.create(file_no="2026-000001", full_name="مريض", sex="male")
    return student, patient


def _new(student, patient, key="k-1", **values) -> NewMedia:
    return NewMedia(
        **{
            "kind": MediaKind.XRAY,
            "uploaded_by_id": student.pk,
            "patient_id": patient.pk if patient else None,
            "taken_at": None,
            "file_name": f"media/{key}.jpg",
            "content_type": "image/jpeg",
            "size": 10,
            "width": 2,
            "height": 1,
            "idempotency_key": key,
            **values,
        }
    )


def test_it_fits_the_port():
    assert isinstance(OrmMediaRepository(), MediaRepository)


def test_create_and_read_back(people):
    student, patient = people
    repo = OrmMediaRepository()

    record, created = repo.create(_new(student, patient))

    assert created
    assert repo.get(record.id) == record
    assert (record.kind, record.patient_id, record.owner) == (MediaKind.XRAY, patient.pk, None)
    assert repo.by_idempotency_key(student.pk, "k-1") == record
    assert repo.by_idempotency_key(student.pk + 1, "k-1") is None


def test_the_same_key_twice_returns_the_first_row(people):
    student, patient = people
    repo = OrmMediaRepository()
    first, _ = repo.create(_new(student, patient))

    with transaction.atomic():  # the clash must not break the caller's transaction
        again, created = repo.create(_new(student, patient, file_name="media/other.jpg"))
        assert MediaFile.objects.count() == 1

    assert (again.id, created) == (first.id, False)


def test_attach_and_list_by_owner(people):
    student, patient = people
    repo = OrmMediaRepository()
    a, _ = repo.create(_new(student, patient, "a"))
    b, _ = repo.create(_new(student, patient, "b"))
    owner = MediaOwner(OwnerKind.DIAGNOSIS, 7, patient.pk)

    repo.attach([b.id, a.id], owner)

    assert [r.id for r in repo.of_owner(owner)] == [a.id, b.id]
    assert repo.get(a.id).owner == owner
    assert repo.of_owner(MediaOwner(OwnerKind.STEP, 7)) == []
    assert [r.id for r in repo.get_many([a.id, b.id, 999_999], lock=True)] == [a.id, b.id]


def test_thumbnail_and_file_name(people):
    student, patient = people
    repo = OrmMediaRepository()
    record, _ = repo.create(_new(student, patient))

    repo.set_thumbnail(record.id, "media/thumbnails/t.jpg")
    repo.set_file_name(record.id, "media/renamed.jpg")

    saved = repo.get(record.id)
    assert (saved.thumbnail_name, saved.file_name) == (
        "media/thumbnails/t.jpg",
        "media/renamed.jpg",
    )
    assert saved.dto().has_thumbnail


def test_a_deactivated_file_is_gone_but_its_key_stays_used(people):
    student, patient = people
    repo = OrmMediaRepository()
    record, _ = repo.create(_new(student, patient))
    MediaFile.objects.get(pk=record.id).deactivate()

    assert repo.get(record.id) is None
    assert repo.by_idempotency_key(student.pk, "k-1").id == record.id


def test_owner_kind_and_id_go_together(people):
    student, patient = people
    record, _ = OrmMediaRepository().create(_new(student, patient))

    with pytest.raises(IntegrityError), transaction.atomic():
        MediaFile.objects.filter(pk=record.id).update(owner_kind="diagnosis")


@pytest.mark.django_db(transaction=True)
def test_two_retries_at_once_store_one_row(people):
    """The unique key holds when two requests with the same Idempotency-Key race."""
    student, patient = people
    results, barrier = [], threading.Barrier(2)

    def upload():
        try:
            barrier.wait()
            with transaction.atomic():
                results.append(OrmMediaRepository().create(_new(student, patient, "race")))
        finally:
            connection.close()

    threads = [threading.Thread(target=upload) for _ in range(2)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()

    assert sorted(created for _, created in results) == [False, True]
    assert len({record.id for record, _ in results}) == 1
    assert MediaFile.objects.filter(idempotency_key="race").count() == 1
