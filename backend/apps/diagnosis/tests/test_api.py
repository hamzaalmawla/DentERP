"""The diagnosis endpoints against PostgreSQL, end to end (US-11 backend, US-12, US-13)."""

import pytest
from rest_framework.test import APIClient

from apps.academics.models import Course, SupervisorScope
from apps.core.models import AuditLog
from apps.diagnosis.models import Diagnosis
from apps.patients.models import DiagnosisQueueEntry

pytestmark = pytest.mark.django_db

URL = "/api/v1/diagnoses/"


def _url(pk, action=""):
    return f"{URL}{pk}/{action + '/' if action else ''}"


def _start(client, world, **body):
    response = client.post(URL, {"patient_id": world.patient.pk, **body}, format="json")
    assert response.status_code == 201, response.json()
    return response.json()


def _approved(api_as, world):
    student = api_as(world.student)
    diagnosis = _start(student, world)
    assert (
        student.patch(_url(diagnosis["id"]), world.complete_body(), format="json").status_code
        == 200
    )
    response = student.post(
        _url(diagnosis["id"], "submit"), {"supervisor_id": world.supervisor.pk}, format="json"
    )
    assert response.status_code == 200, response.json()
    response = api_as(world.supervisor).post(_url(diagnosis["id"], "approve"), format="json")
    assert response.status_code == 200, response.json()
    return response.json()


def test_us11_a_student_fills_and_submits_a_diagnosis(
    api_as, world, django_capture_on_commit_callbacks
):
    student = api_as(world.student)
    diagnosis = _start(student, world)
    assert diagnosis["status"] == "draft"
    assert diagnosis["clinic_id"] == world.clinic.pk

    saved = student.patch(_url(diagnosis["id"]), world.complete_body(), format="json")
    assert saved.status_code == 200, saved.json()
    body = saved.json()
    assert body["tooth_findings"] == [{"tooth": 36, "code_id": world.caries.pk}]
    assert body["plan_items"][0]["department_id"] == world.department.pk
    assert body["plan_items"][0]["status"] == "planned"

    with django_capture_on_commit_callbacks(execute=True) as callbacks:
        submitted = student.post(
            _url(diagnosis["id"], "submit"), {"supervisor_id": world.supervisor.pk}, format="json"
        )
    assert submitted.status_code == 200, submitted.json()
    assert submitted.json()["status"] == "submitted"
    # The notification after the commit (P1.10: its row), then its push after the row's commit.
    assert len(callbacks) == 2


def test_us13_approval_locks_the_diagnosis_and_finishes_the_queue_entry(api_as, world):
    approved = _approved(api_as, world)

    assert approved["status"] == "approved"
    assert approved["approved_at"]
    entry = DiagnosisQueueEntry.objects.get(patient=world.patient)
    assert entry.status == "done"
    locked = api_as(world.student).patch(
        _url(approved["id"]), {"diagnosis_text": "x"}, format="json"
    )
    assert locked.status_code == 409
    assert locked.json()["code"] == "diagnosis_locked"
    actions = set(
        AuditLog.objects.filter(model="diagnosis.Diagnosis").values_list("action", flat=True)
    )
    assert {"create", "update", "submit", "approve"} <= actions


def test_sys05_a_change_after_approval_is_a_new_version(api_as, world):
    approved = _approved(api_as, world)

    revision = _start(api_as(world.student), world, revise=True)

    assert (revision["version"], revision["previous_id"]) == (2, approved["id"])
    assert revision["tooth_findings"] == approved["tooth_findings"]
    assert Diagnosis.objects.get(pk=approved["id"]).status == "approved"


def test_us13_return_needs_a_comment_and_is_audited(api_as, world):
    student = api_as(world.student)
    diagnosis = _start(student, world)
    student.patch(_url(diagnosis["id"]), world.complete_body(), format="json")
    student.post(
        _url(diagnosis["id"], "submit"), {"supervisor_id": world.supervisor.pk}, format="json"
    )
    supervisor = api_as(world.supervisor)

    refused = supervisor.post(_url(diagnosis["id"], "return"), {"comment": " "}, format="json")
    assert refused.status_code == 400
    assert refused.json()["code"] == "comment_required"

    returned = supervisor.post(
        _url(diagnosis["id"], "return"), {"comment": "أكمل الفحص"}, format="json"
    )
    assert returned.status_code == 200
    assert returned.json()["return_comment"] == "أكمل الفحص"
    assert AuditLog.objects.filter(model="diagnosis.Diagnosis", action="return").exists()


def test_br02_a_second_diagnosis_in_progress_is_refused(api_as, world):
    client = api_as(world.student)
    _start(client, world)

    response = client.post(URL, {"patient_id": world.patient.pk}, format="json")

    assert response.status_code == 409
    assert response.json()["code"] == "diagnosis_in_progress"


def test_a_supervisor_of_another_clinic_gets_404(api_as, world):
    diagnosis = _start(api_as(world.student), world)

    assert api_as(world.other_supervisor).get(_url(diagnosis["id"])).status_code == 404
    assert api_as(world.supervisor).get(_url(diagnosis["id"])).status_code == 200
    assert api_as(world.other_student).get(_url(diagnosis["id"])).status_code == 404


def test_supervisors_cannot_edit_and_students_cannot_approve(api_as, world):
    diagnosis = _start(api_as(world.student), world)

    assert (
        api_as(world.supervisor).patch(_url(diagnosis["id"]), {}, format="json").status_code == 403
    )
    assert api_as(world.student).post(_url(diagnosis["id"], "approve")).status_code == 403


def test_invalid_values_are_refused_with_their_code(api_as, world):
    client = api_as(world.student)
    diagnosis = _start(client, world)

    bad_tooth = client.patch(
        _url(diagnosis["id"]),
        {"tooth_findings": [{"tooth": 19, "code_id": world.caries.pk}]},
        format="json",
    )
    bad_score = client.patch(
        _url(diagnosis["id"]),
        {"index_scores": [{"definition_id": world.calculus.pk, "score": 4}]},
        format="json",
    )

    assert (bad_tooth.status_code, bad_tooth.json()["code"]) == (400, "invalid_tooth")
    assert (bad_score.status_code, bad_score.json()["code"]) == (400, "index_score_out_of_range")


def test_xray_images_are_linked_by_media_id(api_as, world):
    """P1.5: the ids come from POST /media/ (the media module's tests cover the rest)."""
    from django.core.files.uploadedfile import SimpleUploadedFile

    from apps.media.testing import jpeg_with_metadata

    client = api_as(world.student)
    diagnosis = _start(client, world)
    upload = client.post(
        "/api/v1/media/",
        {
            "file": SimpleUploadedFile("x.jpg", jpeg_with_metadata(), "image/jpeg"),
            "kind": "xray",
            "patient_id": world.patient.pk,
        },
        format="multipart",
    )
    assert upload.status_code == 201, upload.json()

    response = client.patch(
        _url(diagnosis["id"]), {"xray_media_ids": [upload.json()["id"]]}, format="json"
    )
    missing = client.patch(_url(diagnosis["id"]), {"xray_media_ids": [99999]}, format="json")

    assert response.status_code == 200, response.json()
    assert response.json()["xray_media_ids"] == [upload.json()["id"]]
    assert missing.status_code == 404


def test_us12_alerts_in_the_patient_record_and_list(api_as, world):
    student = api_as(world.student)
    diagnosis = _start(student, world)
    student.patch(_url(diagnosis["id"]), world.complete_body(), format="json")

    record = student.get(f"/api/v1/patients/{world.patient.pk}/")
    listed = student.get("/api/v1/patients/")

    assert record.status_code == 200, record.json()
    assert record.json()["alerts"] == [
        {"item_id": world.anticoagulant.pk, "question": "Anticoagulants", "details": "Warfarin"}
    ]
    assert listed.json()["results"][0]["alerts"][0]["item_id"] == world.anticoagulant.pk


def test_the_patient_record_without_a_diagnosis_has_no_alerts(api_as, world):
    response = api_as(world.student).get(f"/api/v1/patients/{world.patient.pk}/")

    assert response.status_code == 200
    assert response.json()["alerts"] == []


def test_st06_the_student_chooses_from_the_supervisors_submit_accepts(api_as, world, make_user):
    make_user("dr.unscoped", "supervisor")
    inactive = make_user("dr.gone", "supervisor", is_active=False)
    SupervisorScope.objects.create(supervisor=inactive, clinic=world.clinic)
    by_course = make_user("dr.course", "supervisor", full_name_en="Dr Course")
    SupervisorScope.objects.create(supervisor=by_course, course=Course.objects.get(code="DIAG"))
    student = api_as(world.student)
    diagnosis = _start(student, world)
    student.patch(_url(diagnosis["id"]), world.complete_body(), format="json")

    response = student.get(_url(diagnosis["id"], "supervisors"))

    assert response.status_code == 200, response.json()
    # By Arabic name.
    assert response.json() == [
        {"id": user.pk, "name_ar": user.full_name_ar, "name_en": user.full_name_en}
        for user in (by_course, world.supervisor)
    ]
    submitted = student.post(
        _url(diagnosis["id"], "submit"),
        {"supervisor_id": response.json()[0]["id"]},
        format="json",
    )
    assert submitted.status_code == 200, submitted.json()


def test_the_supervisor_list_of_another_students_diagnosis_is_404(api_as, world):
    diagnosis = _start(api_as(world.student), world)
    url = _url(diagnosis["id"], "supervisors")

    assert api_as(world.other_student).get(url).status_code == 404
    assert api_as(world.student).get(_url(99999, "supervisors")).status_code == 404


def test_the_supervisor_list_is_for_students_only(api_as, world, make_user):
    diagnosis = _start(api_as(world.student), world)
    url = _url(diagnosis["id"], "supervisors")

    assert APIClient().get(url).status_code == 401
    for user in (world.supervisor, make_user("tech", "technician")):
        assert api_as(user).get(url).status_code == 403


def test_sv16_a_supervisor_adds_an_x_ray_to_a_submitted_diagnosis(api_as, world):
    from apps.media.models import MediaFile

    student, supervisor = api_as(world.student), api_as(world.supervisor)
    pk = _start(student, world)["id"]
    student.patch(_url(pk), world.complete_body(), format="json")
    xray = MediaFile.objects.create(
        kind="xray",
        uploaded_by=world.supervisor,
        patient=world.patient,
        file="media/x.jpg",
        content_type="image/jpeg",
        size=10,
        width=1,
        height=1,
        idempotency_key="x",
    )
    body = {"media_ids": [xray.pk]}
    early = supervisor.post(_url(pk, "xrays"), body, format="json")
    assert (early.status_code, early.json()["code"]) == (409, "diagnosis_status")
    student.post(_url(pk, "submit"), {"supervisor_id": world.supervisor.pk}, format="json")

    response = supervisor.post(_url(pk, "xrays"), body, format="json")

    assert response.status_code == 200, response.json()
    assert response.json()["xray_media_ids"] == [xray.pk]
    assert student.get(_url(pk)).json()["xray_media_ids"] == [xray.pk]
    entry = AuditLog.objects.filter(action="update", object_id=str(pk)).latest("pk")
    assert entry.user_id == world.supervisor.pk
    assert supervisor.post(_url(pk, "xrays"), {"media_ids": []}, format="json").status_code == 400
    assert student.post(_url(pk, "xrays"), body, format="json").status_code == 403
