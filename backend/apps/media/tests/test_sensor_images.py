"""X-ray sensor images on the server (ST-16, SV-16, BR-16, US-27): the services with in-memory
fakes, then the endpoints against PostgreSQL."""

import json
from dataclasses import dataclass, field
from datetime import UTC, datetime, timedelta

import pytest
from django.conf import settings
from django.core.files.uploadedfile import SimpleUploadedFile
from django.utils import timezone
from rest_framework.test import APIClient

from apps.core.application.dtos import Actor
from apps.core.domain.errors import DomainError, NotFoundError
from apps.core.models import AuditLog
from apps.media.application.sensor import (
    DeleteOldSensorImages,
    ReceiveSensorImage,
    RemoveSensorImage,
    SensorImageAccess,
    SensorImageQueries,
    SensorUploadCommand,
    TakenSensorImages,
    TakeSensorImage,
)
from apps.media.infrastructure.sensor_images import OrmSensorImageRepository
from apps.media.models import MediaFile, SensorImage
from apps.media.tasks import delete_old_sensor_images
from apps.media.testing import (
    InMemorySensorImageRepository,
    jpeg_with_metadata,
    png_with_text,
)
from apps.scheduling.testing import InMemorySchedulingFacade
from apps.setup import container as setup_container

from .conftest import (
    CLINIC,
    NOW,
    OTHER_PATIENT,
    OTHER_STUDENT_ACTOR,
    PATIENT,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    SUPERVISOR_ID,
    TECHNICIAN,
    Fakes,
)

KEY = "key-of-the-clinic"
OTHER_CLINIC = 21


@dataclass
class SensorFakes(Fakes):
    sensor: InMemorySensorImageRepository = field(default_factory=InMemorySensorImageRepository)
    scheduling: InMemorySchedulingFacade = field(default_factory=InMemorySchedulingFacade)

    def __post_init__(self) -> None:
        self.setup.sensor_keys = {KEY: CLINIC, "other-key": OTHER_CLINIC}
        self.scheduling.sensor_clinics = {STUDENT: {CLINIC}, SUPERVISOR_ID: {CLINIC}}

    def access(self) -> SensorImageAccess:
        return SensorImageAccess(self.sensor, self.scheduling, self.clock)

    def receive(self, export_id="e1", key=KEY, content=None, label="Ahmad", at=None):
        return ReceiveSensorImage(
            self.sensor, self.images, self.storage, self.setup, self.clock, self.audit, self.uow
        ).execute(
            SensorUploadCommand(
                key, jpeg_with_metadata() if content is None else content, export_id, label, at
            )
        )

    def waiting(self, actor=STUDENT_ACTOR):
        return SensorImageQueries(self.access(), self.storage, self.clock).waiting(actor)

    def take(self, image_id, actor=STUDENT_ACTOR, patient_id=PATIENT):
        return TakeSensorImage(
            self.access(),
            self.sensor,
            self.media,
            self.storage,
            self.patients,
            self.clock,
            self.audit,
            self.uow,
        ).execute(actor, image_id, patient_id)

    def taken(self, since=None, key=KEY):
        return TakenSensorImages(self.sensor, self.setup, self.clock).execute(key, since)

    def taken_ids(self, since=None, key=KEY) -> list[str]:
        return [image.export_id for image in self.taken(since, key).taken]

    def remove(self, image_id, actor=SUPERVISOR):
        return RemoveSensorImage(
            self.access(), self.sensor, self.storage, self.audit, self.uow
        ).execute(actor, image_id)

    def delete_old(self) -> int:
        return DeleteOldSensorImages(
            self.sensor, self.storage, self.clock, self.audit, self.uow
        ).execute()

    def later(self, **delta) -> None:
        self.clock = type(self.clock)(NOW + timedelta(**delta))


@pytest.fixture
def fakes() -> SensorFakes:
    return SensorFakes()


class TestReceive:
    def test_us27_the_image_is_on_the_clinics_list(self, fakes):
        fakes.receive(at="2026-12-01T08:59:58+00:00")

        (image,) = fakes.waiting()

        assert (image.clinic_id, image.label) == (CLINIC, "Ahmad")
        assert image.exported_at == datetime(2026, 12, 1, 8, 59, 58, tzinfo=UTC)
        assert image.url.startswith("memory://media/")
        assert image.thumbnail_url.startswith("memory://media/thumbnails/")

    def test_the_same_export_sent_twice_is_one_image(self, fakes):
        first, again = fakes.receive(), fakes.receive()

        assert (first.created, again.created, first.id) == (True, False, again.id)
        assert len(fakes.storage.files) == 2  # the image and its thumbnail

    def test_two_clinics_may_use_the_same_export_id(self, fakes):
        assert fakes.receive().id != fakes.receive(key="other-key").id

    def test_the_same_export_twice_at_once_leaves_no_extra_files(self, fakes, monkeypatch):
        fakes.receive()
        real, calls = fakes.sensor.by_export, []

        def late(clinic_id, export_id):  # the first look comes before the other is saved
            calls.append(1)
            return None if len(calls) == 1 else real(clinic_id, export_id)

        monkeypatch.setattr(fakes.sensor, "by_export", late)

        assert fakes.receive().created is False
        assert len(fakes.storage.files) == 2

    @pytest.mark.parametrize("key", ["", "wrong"])
    def test_a_wrong_key_is_refused(self, fakes, key):
        with pytest.raises(DomainError, match="sensor_key_invalid"):
            fakes.receive(key=key)
        assert not fakes.storage.files

    @pytest.mark.parametrize("export_id", [None, "", 7, "x" * 65, "a\nb"])
    def test_an_invalid_export_id_is_refused(self, fakes, export_id):
        with pytest.raises(DomainError, match="sensor_export_invalid"):
            fakes.receive(export_id)

    def test_only_jpeg_and_png(self, fakes):
        fakes.receive("png", content=png_with_text())
        with pytest.raises(DomainError, match="unsupported_file_type"):
            fakes.receive("pdf", content=b"%PDF-1.7")
        with pytest.raises(DomainError, match="file_too_large"):
            fakes.receive("big", content=b"x" * (20 * 1024 * 1024 + 1))

    @pytest.mark.parametrize("at", [None, "not a date", 5, "2027-01-01T00:00:00+00:00"])
    def test_a_wrong_clock_on_the_pc_becomes_the_servers_time(self, fakes, at):
        fakes.receive(at=at)

        assert fakes.waiting()[0].exported_at == NOW


class TestScope:
    def test_br16_only_the_clinics_seated_students_and_supervisors_see_it(self, fakes):
        image_id = fakes.receive().id

        assert [i.id for i in fakes.waiting(SUPERVISOR)] == [image_id]
        assert fakes.waiting(OTHER_STUDENT_ACTOR) == ()
        assert fakes.waiting(TECHNICIAN) == ()

    def test_br16_freeing_the_chair_closes_the_list(self, fakes):
        image_id = fakes.receive().id
        fakes.scheduling.sensor_clinics[STUDENT] = set()

        assert fakes.waiting() == ()
        with pytest.raises(NotFoundError):
            fakes.take(image_id)

    def test_another_clinics_image_cannot_be_taken_or_removed(self, fakes):
        image_id = fakes.receive(key="other-key").id

        with pytest.raises(NotFoundError):
            fakes.take(image_id)
        with pytest.raises(NotFoundError):
            fakes.remove(image_id)

    def test_newest_first(self, fakes):
        first = fakes.receive("a").id
        fakes.later(minutes=1)
        second = fakes.receive("b").id

        assert [i.id for i in fakes.waiting()] == [second, first]


class TestTake:
    def test_st16_it_becomes_an_x_ray_the_student_uploaded(self, fakes):
        media = fakes.take(fakes.receive().id)

        assert (media.kind, media.patient_id, media.uploaded_by_id) == ("xray", PATIENT, STUDENT)
        assert media.owner is None
        assert media.has_thumbnail

    def test_taking_it_again_gives_the_same_x_ray(self, fakes):
        image_id = fakes.receive().id

        assert fakes.take(image_id).id == fakes.take(image_id).id
        assert len(fakes.media.rows) == 1

    def test_a_patient_outside_scope_is_refused(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.take(fakes.receive().id, patient_id=OTHER_PATIENT)

    def test_sv16_a_supervisor_of_the_clinic_takes_it_for_a_patient_in_scope(self, fakes):
        image_id = fakes.receive().id

        media = fakes.take(image_id, actor=SUPERVISOR)

        assert (media.kind, media.patient_id) == ("xray", PATIENT)
        assert media.uploaded_by_id == SUPERVISOR_ID
        with pytest.raises(NotFoundError):
            fakes.take(image_id, actor=SUPERVISOR, patient_id=OTHER_PATIENT)

    def test_nobody_else_takes(self, fakes):
        with pytest.raises(DomainError, match="permission_denied"):
            fakes.take(fakes.receive().id, actor=TECHNICIAN)


class TestEnd:
    def test_sv16_a_supervisor_removes_a_wrong_image(self, fakes):
        image_id = fakes.receive().id

        fakes.remove(image_id)

        assert fakes.waiting() == ()
        assert not fakes.storage.files
        assert fakes.receive().created is False  # sent again, it does not come back
        assert fakes.waiting() == ()

    def test_a_student_cannot_remove(self, fakes):
        with pytest.raises(DomainError, match="permission_denied"):
            fakes.remove(fakes.receive().id, actor=STUDENT_ACTOR)

    def test_after_a_day_it_is_gone_and_a_taken_x_ray_stays(self, fakes):
        image_id = fakes.receive().id
        media = fakes.take(image_id)
        fakes.later(hours=24)

        assert fakes.waiting() == ()  # even before the job runs
        with pytest.raises(NotFoundError):
            fakes.take(image_id)
        assert (fakes.delete_old(), fakes.delete_old()) == (1, 0)
        assert fakes.sensor.rows[image_id].label == ""
        record = fakes.media.get(media.id)
        assert set(fakes.storage.files) == {record.file_name, record.thumbnail_name}

    def test_a_newer_image_is_kept(self, fakes):
        fakes.receive()
        fakes.later(hours=23)

        assert fakes.delete_old() == 0


class TestTaken:
    """What the clinic's PC is told (T-D3E3EY4WEWXG2)."""

    @pytest.mark.parametrize("actor", [STUDENT_ACTOR, SUPERVISOR])
    def test_db25_an_image_attached_in_the_app_is_reported(self, fakes, actor):
        fakes.receive("waits")
        fakes.take(fakes.receive("taken").id, actor=actor)

        (image,) = fakes.taken().taken

        assert (image.export_id, image.taken_at) == ("taken", NOW)

    def test_taking_it_again_keeps_the_first_time(self, fakes):
        image_id = fakes.receive().id
        fakes.take(image_id)
        fakes.later(minutes=5)
        fakes.take(image_id)
        fakes.take(image_id, actor=SUPERVISOR)

        assert [image.taken_at for image in fakes.taken().taken] == [NOW]

    def test_a_failed_attach_marks_nothing(self, fakes, monkeypatch):
        image_id = fakes.receive().id
        with pytest.raises(NotFoundError):
            fakes.take(image_id, patient_id=OTHER_PATIENT)

        def broken(*args):
            raise OSError("storage is down")

        monkeypatch.setattr(fakes.storage, "save", broken)
        with pytest.raises(OSError, match="storage is down"):
            fakes.take(image_id)

        assert fakes.taken_ids() == []

    def test_an_image_nobody_attached_is_not_reported_when_it_ends(self, fakes):
        fakes.remove(fakes.receive("removed").id)
        fakes.receive("expired")
        fakes.later(hours=25)
        fakes.delete_old()

        assert fakes.taken_ids() == []

    def test_one_attached_in_time_is_still_reported_after_it_ended(self, fakes):
        removed, expired = fakes.receive("removed").id, fakes.receive("expired").id
        fakes.take(removed)
        fakes.take(expired)
        fakes.remove(removed)
        fakes.later(hours=48)
        fakes.delete_old()

        assert fakes.taken_ids(since=NOW) == ["removed", "expired"]

    @pytest.mark.parametrize("key", ["", "wrong"])
    def test_a_wrong_key_is_refused(self, fakes, key):
        with pytest.raises(DomainError, match="sensor_key_invalid"):
            fakes.taken(key=key)

    def test_br16_another_clinics_images_are_not_reported(self, fakes):
        fakes.take(fakes.receive().id)

        assert fakes.taken_ids(key="other-key") == []

    def test_asking_again_from_the_returned_moment_misses_nothing(self, fakes):
        first, second = fakes.receive("first").id, fakes.receive("second").id
        slow = fakes.receive("slow").id
        fakes.take(first)
        fakes.take(second)  # at the same moment
        answer = fakes.taken()
        assert [image.export_id for image in answer.taken] == ["first", "second"]

        # Its time was kept before the PC asked, but it was saved only now.
        fakes.sensor.mark_taken(slow, NOW - timedelta(seconds=30))

        assert "slow" in fakes.taken_ids(since=answer.next_since)
        fakes.later(minutes=10)
        later = fakes.taken(since=answer.next_since).next_since
        assert fakes.taken_ids(since=later) == []

    def test_a_long_list_comes_in_parts(self, fakes, monkeypatch):
        monkeypatch.setattr("apps.media.application.sensor.TAKEN_MAX", 2)
        for minute, export_id in enumerate(("a", "b", "c")):
            fakes.later(minutes=minute)
            fakes.take(fakes.receive(export_id).id)
        fakes.later(hours=1)

        part = fakes.taken()
        assert [image.export_id for image in part.taken] == ["a", "b"]
        assert fakes.taken_ids(since=part.next_since) == ["b", "c"]


# --- The endpoints ------------------------------------------------------------------------

UPLOAD = "/api/v1/sensor-bridges/images/"
IMAGES = "/api/v1/sensor-images/"
TAKEN = "/api/v1/sensor-bridges/taken/"


def _send(key, export_id="e1", content=None, payload=None):
    """The request of Nanopix Bridge (its bridge/cloud/rest.py)."""
    body = payload or {
        "id": export_id,
        "created_at": "2026-12-01T09:00:00+00:00",
        "clinic_id": "someone else",
        "metadata": {"patient_name": "Ahmad Khaled"},
    }
    file = SimpleUploadedFile("x.jpg", content or jpeg_with_metadata(), "image/jpeg")
    return APIClient().post(
        UPLOAD,
        {"file": file, "payload": json.dumps(body)},
        format="multipart",
        HTTP_AUTHORIZATION=f"Bearer {key}",
    )


@pytest.mark.django_db
class TestApi:
    @pytest.fixture
    def key(self, world, make_user):
        world.clinic.sensor_number, world.clinic.sensor_pairing_code = "1", "CODE"
        world.clinic.save(update_fields=["sensor_number", "sensor_pairing_code"])
        admin = make_user("sensor.admin", "super_admin")
        return setup_container.renew_sensor_key().execute(
            Actor(admin.pk, "super_admin"), world.clinic.pk
        )

    @pytest.fixture
    def seated(self, world):
        from apps.scheduling.models import ChairOccupancy, OccupancyStudent
        from apps.setup.models import Chair, Session

        chair = Chair.objects.create(clinic=world.clinic, number=1)
        session = Session.objects.create(
            clinic=world.clinic,
            name_ar="x",
            name_en="x",
            start_time="00:00",
            end_time="23:59",
            order=1,
        )
        now = timezone.now()
        occupancy = ChairOccupancy.objects.create(
            chair=chair,
            clinic=world.clinic,
            date=now.date(),
            session=session,
            ends_at=now + timedelta(hours=1),
            seated_by=world.supervisor,
        )
        return OccupancyStudent.objects.create(occupancy=occupancy, student=world.student)

    def test_from_the_pc_to_the_diagnosis(self, api_as, world, key, seated):
        sent = _send(key)
        assert sent.status_code == 201, sent.json()
        assert _send(key).status_code == 200
        student = api_as(world.student)

        listing = student.get(IMAGES)
        assert listing.status_code == 200
        assert listing["Cache-Control"] == "no-store"
        (image,) = listing.json()
        assert (image["id"], image["label"]) == (sent.json()["id"], "Ahmad Khaled")
        assert image["clinic_id"] == world.clinic.pk

        taken = student.post(
            f"{IMAGES}{image['id']}/attach/", {"patient_id": world.patient.pk}, format="json"
        )
        assert taken.status_code == 200, taken.json()
        draft = student.post(
            "/api/v1/diagnoses/", {"patient_id": world.patient.pk}, format="json"
        ).json()
        saved = student.patch(
            f"/api/v1/diagnoses/{draft['id']}/",
            {"xray_media_ids": [taken.json()["id"]]},
            format="json",
        )
        assert saved.status_code == 200, saved.json()
        assert student.get(f"/api/v1/media/{taken.json()['id']}/").json()["has_thumbnail"]

    def test_who_sees_and_removes(self, api_as, world, key):
        image_id = _send(key).json()["id"]

        assert api_as(world.student).get(IMAGES).json() == []  # not seated
        assert api_as(world.other_supervisor).get(IMAGES).json() == []
        assert api_as(world.reception).get(IMAGES).status_code == 403
        assert APIClient().get(IMAGES).status_code == 401
        assert api_as(world.other_supervisor).delete(f"{IMAGES}{image_id}/").status_code == 404
        supervisor = api_as(world.supervisor)
        assert len(supervisor.get(IMAGES).json()) == 1
        assert supervisor.delete(f"{IMAGES}{image_id}/").status_code == 204
        assert supervisor.get(IMAGES).json() == []

    def test_refused_uploads(self, api_as, world, key):
        assert _send("wrong").json()["code"] == "sensor_key_invalid"
        assert _send("wrong").status_code == 403
        assert APIClient().post(UPLOAD, {}, format="multipart").status_code == 400
        assert _send(key, content=b"%PDF-1.7").json()["code"] == "unsupported_file_type"
        assert _send(key, payload={"id": ""}).json()["code"] == "sensor_export_invalid"
        assert _send(key, payload=[1]).status_code == 400
        assert not SensorImage.all_objects.exists()

    def test_db25_the_pc_hears_what_was_taken(self, api_as, world, key, seated):
        def ask(key, **query):
            return APIClient().get(TAKEN, query, HTTP_AUTHORIZATION=f"Bearer {key}")

        image_id = _send(key).json()["id"]
        _send(key, "nobody-took-it")
        assert ask(key).json()["taken"] == []
        attached = api_as(world.student).post(
            f"{IMAGES}{image_id}/attach/", {"patient_id": world.patient.pk}, format="json"
        )
        assert attached.status_code == 200, attached.json()

        answer = ask(key)

        assert answer.status_code == 200, answer.json()
        assert answer["Cache-Control"] == "no-store"
        assert set(answer.json()) == {"taken", "next_since"}
        (image,) = answer.json()["taken"]
        assert set(image) == {"export_id", "taken_at"}  # no name, user, patient or link
        assert image["export_id"] == "e1"
        again = ask(key, since=answer.json()["next_since"]).json()["taken"]
        assert again == [image]
        # Deleted from the server after its 24 hours, it is still reported.
        SensorImage.objects.update(received_at=timezone.now() - timedelta(hours=25))
        delete_old_sensor_images()
        assert ask(key, since=image["taken_at"]).json()["taken"] == [image]

        assert ask(key, since="yesterday").status_code == 400
        assert ask("wrong").status_code == 403
        assert ask("wrong").json()["code"] == "sensor_key_invalid"
        assert APIClient().get(TAKEN).status_code == 403
        setup_container.renew_sensor_key().execute(
            Actor(world.supervisor.pk, "super_admin"), world.clinic.pk
        )
        assert ask(key).status_code == 403  # the key before the new one

    def test_the_repository_keeps_the_first_time_by_clinic(self, world, key):
        first, second = _send(key, "e1").json()["id"], _send(key, "e2").json()["id"]
        repo, now = OrmSensorImageRepository(), timezone.now()

        for image_id, at in ((second, now), (first, now), (first, now + timedelta(hours=1))):
            repo.mark_taken(image_id, at)

        found = repo.taken_since(world.clinic.pk, now, 10)
        assert [(i.export_id, i.taken_at) for i in found] == [("e1", now), ("e2", now)]
        assert repo.taken_since(world.clinic.pk, now + timedelta(seconds=1), 10) == []
        assert len(repo.taken_since(world.clinic.pk, None, 1)) == 1
        assert repo.taken_since(world.clinic.pk + 1, None, 10) == []

    def test_the_hourly_job(self, world, key):
        _send(key)
        SensorImage.objects.update(received_at=timezone.now() - timedelta(hours=25))

        assert delete_old_sensor_images() == 1
        assert delete_old_sensor_images() == 0
        row = SensorImage.all_objects.get()
        assert (row.is_active, row.label, row.file, row.thumbnail) == (False, "", "", "")
        assert not MediaFile.objects.exists()
        assert "Ahmad" not in str(list(AuditLog.objects.values_list("changes", flat=True)))
        job = settings.CELERY_BEAT_SCHEDULE["media.delete_old_sensor_images"]
        assert job["task"] == "media.delete_old_sensor_images"
