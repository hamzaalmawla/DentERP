"""The media endpoints against PostgreSQL, end to end (ST-11, SYS-06), with a diagnosis that
links X-rays (P1.4 answered 501 for them until this module)."""

import io

import pytest
from django.core.files.uploadedfile import SimpleUploadedFile
from PIL import Image

from apps.core.models import AuditLog
from apps.media.models import MediaFile
from apps.media.testing import jpeg_with_metadata, noisy_png

pytestmark = pytest.mark.django_db

URL = "/api/v1/media/"
DIAGNOSES = "/api/v1/diagnoses/"


def _upload(client, patient=None, *, key=None, content=None, kind="xray", name="x.jpg"):
    body = {
        "file": SimpleUploadedFile(name, content or jpeg_with_metadata(), "image/jpeg"),
        "kind": kind,
    }
    if patient is not None:
        body["patient_id"] = patient.pk
    headers = {"HTTP_IDEMPOTENCY_KEY": key} if key else {}
    return client.post(URL, body, format="multipart", **headers)


def _uploaded(client, world, **values) -> dict:
    response = _upload(client, world.patient, **values)
    assert response.status_code == 201, response.json()
    return response.json()


def _draft(client, world) -> dict:
    response = client.post(DIAGNOSES, {"patient_id": world.patient.pk}, format="json")
    assert response.status_code == 201, response.json()
    return response.json()


def test_upload_then_read_with_signed_links(api_as, world, django_capture_on_commit_callbacks):
    student = api_as(world.student)

    with django_capture_on_commit_callbacks(execute=True):
        response = _upload(
            student, world.patient, key="queue-1", content=jpeg_with_metadata(900, 600)
        )

    assert response.status_code == 201, response.json()
    body = response.json()
    assert body["kind"] == "xray"
    assert (body["patient_id"], body["uploaded_by_id"], body["owner"]) == (
        world.patient.pk,
        world.student.pk,
        None,
    )
    links = student.get(f"{URL}{body['id']}/")
    assert links.status_code == 200, links.json()
    data = links.json()
    assert data["has_thumbnail"] is True  # the Celery task ran (eager) after the commit
    assert data["url"]
    assert data["thumbnail_url"]
    assert data["expires_at"].endswith("Z")
    assert AuditLog.objects.filter(model="media.MediaFile", action="create").count() == 1


def test_a_retry_with_the_same_key_returns_the_same_file(api_as, world):
    student = api_as(world.student)
    first = _uploaded(student, world, key="queue-2")

    retry = _upload(student, world.patient, key="queue-2")

    assert retry.status_code == 200
    assert retry.json()["id"] == first["id"]
    assert MediaFile.objects.count() == 1


def test_a_file_that_is_not_an_image_is_refused_whatever_its_name(api_as, world):
    response = _upload(api_as(world.student), world.patient, content=b"%PDF-1.7", name="a.jpg")

    assert (response.status_code, response.json()["code"]) == (400, "unsupported_file_type")


def test_the_size_limit_comes_from_the_system_setting(api_as, world):
    from apps.setup.models import SystemSetting

    SystemSetting.objects.create(key="photo_max_mb", value=1)

    response = _upload(api_as(world.student), world.patient, content=noisy_png(700), kind="photo")

    assert (response.status_code, response.json()["code"]) == (400, "file_too_large")


def test_a_patient_outside_scope_is_404(api_as, world):
    response = _upload(api_as(world.other_student), world.patient)

    assert response.status_code == 404


def test_reception_cannot_upload(api_as, world):
    response = _upload(api_as(world.reception))

    assert response.status_code == 403


def test_an_unattached_file_is_read_by_its_uploader_only(api_as, world):
    media = _uploaded(api_as(world.student), world)

    assert api_as(world.supervisor).get(f"{URL}{media['id']}/").status_code == 404


def test_a_diagnosis_draft_links_xrays_end_to_end(api_as, world, make_user):
    student = api_as(world.student)
    xray = _uploaded(student, world)
    draft = _draft(student, world)

    saved = student.patch(
        f"{DIAGNOSES}{draft['id']}/", {"xray_media_ids": [xray["id"]]}, format="json"
    )

    assert saved.status_code == 200, saved.json()
    assert saved.json()["xray_media_ids"] == [xray["id"]]
    owner = {"kind": "diagnosis", "object_id": draft["id"]}
    assert student.get(f"{URL}{xray['id']}/").json()["owner"] == owner
    # The supervisor of the clinic reads it; another student and a technician get 404.
    assert api_as(world.supervisor).get(f"{URL}{xray['id']}/").status_code == 200
    assert api_as(world.other_supervisor).get(f"{URL}{xray['id']}/").status_code == 404
    assert api_as(world.other_student).get(f"{URL}{xray['id']}/").status_code == 404
    technician = make_user("tech", "technician")
    assert api_as(technician).get(f"{URL}{xray['id']}/").status_code == 404


def test_another_students_upload_cannot_be_linked(api_as, world):
    from apps.patients.models import PatientAssignment

    PatientAssignment.objects.create(
        patient=world.patient, student=world.other_student, purpose="diagnosis"
    )
    theirs = _uploaded(api_as(world.other_student), world)
    student = api_as(world.student)
    draft = _draft(student, world)

    response = student.patch(
        f"{DIAGNOSES}{draft['id']}/", {"xray_media_ids": [theirs["id"]]}, format="json"
    )

    assert response.status_code == 404
    assert MediaFile.objects.get(pk=theirs["id"]).owner_kind == ""


def test_a_new_version_keeps_the_xrays_of_the_approved_one(api_as, world):
    student = api_as(world.student)
    xray = _uploaded(student, world)
    draft = _draft(student, world)
    body = {**world.complete_body(), "xray_media_ids": [xray["id"]]}
    assert student.patch(f"{DIAGNOSES}{draft['id']}/", body, format="json").status_code == 200
    student.post(
        f"{DIAGNOSES}{draft['id']}/submit/", {"supervisor_id": world.supervisor.pk}, format="json"
    )
    assert api_as(world.supervisor).post(f"{DIAGNOSES}{draft['id']}/approve/").status_code == 200

    revision = student.post(
        DIAGNOSES, {"patient_id": world.patient.pk, "revise": True}, format="json"
    ).json()
    resent = student.patch(
        f"{DIAGNOSES}{revision['id']}/", {"xray_media_ids": [xray["id"]]}, format="json"
    )

    assert revision["xray_media_ids"] == [xray["id"]]
    assert resent.status_code == 200, resent.json()
    stored = MediaFile.objects.get(pk=xray["id"])
    assert (stored.owner_kind, stored.owner_id) == ("diagnosis", draft["id"])  # shared, one file
    assert student.get(f"{URL}{xray['id']}/").status_code == 200


def test_the_stored_image_has_no_metadata(api_as, world):
    from django.core.files.storage import default_storage

    media = _uploaded(api_as(world.student), world)

    row = MediaFile.objects.get(pk=media["id"])
    with default_storage.open(row.file, "rb") as file:
        stored = file.read()
    assert b"PhoneMaker" not in stored
    assert not Image.open(io.BytesIO(stored)).getexif()
