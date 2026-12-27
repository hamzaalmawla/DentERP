"""The patients endpoints (design section 7) with each allowed role and the refused ones."""

import pytest
from rest_framework.test import APIClient

from apps.diagnosis.application.dtos import MedicalAlertDTO
from apps.diagnosis.testing import InMemoryDiagnosisFacade
from apps.patients import container
from apps.patients.application.services import RegisterPatientCommand, SendToQueueCommand
from apps.patients.models import DiagnosisQueueEntry, PatientAssignment, PatientTransfer
from apps.workcards.testing import InMemoryWorkcardsFacade

from .conftest import actor_of
from .helpers import details

pytestmark = pytest.mark.django_db

PATIENTS = "/api/v1/patients/"
QUEUE = "/api/v1/diagnosis-queue/"


def _register(world, **values):
    return container.register_patient().execute(
        actor_of(world.reception, "reception"), RegisterPatientCommand(details(**values))
    )


def _queued(world, clinic=None, **values):
    patient = _register(world, **values)
    entry = container.send_to_diagnosis_queue().execute(
        actor_of(world.reception, "reception"),
        SendToQueueCommand(patient.id, (clinic or world.clinic).pk),
    )
    return patient, entry


def _assign(api_as, world, entry, student=None):
    return api_as(world.supervisor).post(
        f"{QUEUE}{entry.id}/assign/",
        {"student_id": (student or world.student).pk},
        format="json",
    )


@pytest.fixture
def diagnosis(monkeypatch):
    """The diagnosis module's fake, until P1.4 builds the real one."""
    fake = InMemoryDiagnosisFacade()
    monkeypatch.setattr("apps.diagnosis.container.facade", lambda: fake)
    return fake


@pytest.fixture
def workcards(monkeypatch):
    fake = InMemoryWorkcardsFacade()
    monkeypatch.setattr("apps.workcards.container.facade", lambda: fake)
    return fake


class TestDiagnosisQueue:
    def test_us10_the_queue_shows_the_patients_waiting_in_my_clinics(self, api_as, world):
        patient, entry = _queued(world)
        _queued(world, world.other_clinic, national_id="2", phone="")

        response = api_as(world.supervisor).get(QUEUE)

        assert response.status_code == 200
        assert response.json() == [
            {
                "id": entry.id,
                "patient": {
                    "id": patient.id,
                    "file_no": patient.file_no,
                    "full_name": "أحمد محمد العلي",
                    "sex": "male",
                    "date_of_birth": "1990-05-01",
                },
                "clinic_id": world.clinic.pk,
                "status": "waiting",
                "sent_at": response.json()[0]["sent_at"],
                "assigned_student_id": None,
                "assigned_at": None,
            }
        ]
        assert response.json()[0]["sent_at"].endswith("Z")

    def test_filter_by_clinic(self, api_as, world):
        _queued(world)

        client = api_as(world.supervisor)
        assert client.get(QUEUE, {"clinic": world.other_clinic.pk}).json() == []
        assert len(client.get(QUEUE, {"clinic": world.clinic.pk}).json()) == 1

    @pytest.mark.parametrize("role", ["student", "reception", "management", "technician"])
    def test_other_roles_are_refused(self, api_as, make_user, role, world):
        assert api_as(make_user(f"u_{role}", role)).get(QUEUE).status_code == 403

    def test_anonymous_is_refused(self):
        assert APIClient().get(QUEUE).status_code == 401


class TestAssign:
    def test_us10_after_assignment_the_patient_is_in_the_students_list(self, api_as, world):
        patient, entry = _queued(world)

        response = _assign(api_as, world, entry)

        assert response.status_code == 200
        assert response.json()["status"] == "assigned"
        assert response.json()["assigned_student_id"] == world.student.pk
        mine = api_as(world.student).get(PATIENTS).json()
        assert [p["id"] for p in mine["results"]] == [patient.id]

    def test_a_supervisor_outside_the_diagnosis_clinic_gets_404(self, api_as, world):
        _patient, entry = _queued(world)

        response = api_as(world.other_supervisor).post(
            f"{QUEUE}{entry.id}/assign/", {"student_id": world.student.pk}, format="json"
        )

        assert response.status_code == 404
        assert not PatientAssignment.objects.exists()

    def test_a_student_not_enrolled_in_the_clinic_is_refused(self, api_as, make_user, world):
        _patient, entry = _queued(world)
        outsider = make_user("2021099", "student")

        response = _assign(api_as, world, entry, outsider)

        assert response.status_code == 400
        assert response.json()["code"] == "student_not_in_clinic"

    def test_twice_is_a_conflict(self, api_as, world):
        _patient, entry = _queued(world)
        _assign(api_as, world, entry)

        response = _assign(api_as, world, entry, world.other_student)

        assert response.status_code == 409
        assert response.json()["code"] == "queue_entry_not_waiting"

    def test_a_missing_student_id_is_a_validation_error(self, api_as, world):
        _patient, entry = _queued(world)

        response = api_as(world.supervisor).post(f"{QUEUE}{entry.id}/assign/", {}, format="json")

        assert response.status_code == 400
        assert response.json()["code"] == "validation_error"

    def test_a_student_is_refused(self, api_as, world):
        _patient, entry = _queued(world)

        response = api_as(world.student).post(
            f"{QUEUE}{entry.id}/assign/", {"student_id": world.student.pk}, format="json"
        )

        assert response.status_code == 403
        assert DiagnosisQueueEntry.objects.get().status == "waiting"


class TestCancel:
    def _cancel(self, client, entry, reason="غادر المريض"):
        return client.post(f"{QUEUE}{entry.id}/cancel/", {"reason": reason}, format="json")

    def test_the_supervisor_takes_a_patient_out_of_the_queue(self, api_as, world):
        patient, entry = _queued(world)
        client = api_as(world.supervisor)

        response = self._cancel(client, entry)

        assert response.status_code == 200
        assert response.json()["status"] == "cancelled"
        assert client.get(QUEUE).json() == []
        row = DiagnosisQueueEntry.objects.get()
        assert (row.cancel_reason, row.cancelled_by) == ("غادر المريض", world.supervisor)
        assert row.cancelled_at is not None
        # The one-waiting-entry rule of the database lets the patient wait again.
        again = container.send_to_diagnosis_queue().execute(
            actor_of(world.reception, "reception"), SendToQueueCommand(patient.id, world.clinic.pk)
        )
        assert [e["id"] for e in client.get(QUEUE).json()] == [again.id]

    def test_outside_their_clinics_is_404(self, api_as, world):
        _patient, entry = _queued(world)

        assert self._cancel(api_as(world.other_supervisor), entry).status_code == 404

    def test_a_reason_is_needed(self, api_as, world):
        _patient, entry = _queued(world)

        response = self._cancel(api_as(world.supervisor), entry, "  ")

        assert response.status_code == 400
        assert response.json()["code"] == "reason_required"

    def test_twice_is_a_conflict(self, api_as, world):
        _patient, entry = _queued(world)
        client = api_as(world.supervisor)
        self._cancel(client, entry)

        response = self._cancel(client, entry)

        assert response.status_code == 409
        assert response.json()["code"] == "queue_entry_not_waiting"

    @pytest.mark.parametrize("role", ["student", "reception", "management", "technician"])
    def test_other_roles_are_refused(self, api_as, make_user, role, world):
        _patient, entry = _queued(world)

        assert self._cancel(api_as(make_user(f"u_{role}", role)), entry).status_code == 403


class TestPatientList:
    def test_a_supervisor_sees_the_patients_of_their_scope(self, api_as, world):
        mine, _ = _queued(world)
        _queued(world, world.other_clinic, national_id="2", phone="")

        body = api_as(world.supervisor).get(PATIENTS).json()

        assert body["count"] == 1
        assert body["results"][0]["id"] == mine.id
        assert set(body["results"][0]) == {
            "id",
            "file_no",
            "full_name",
            "sex",
            "date_of_birth",
            "national_id",
            "phone",
            "job",
            "address",
            "registered_at",
            "alerts",  # P1.4: the medical alerts, shown first (ST-03)
        }

    def test_search_and_pages(self, api_as, world):
        for n in range(3):
            _queued(world, national_id=str(n), phone="", full_name=f"سامر {n}")
        client = api_as(world.supervisor)

        assert client.get(PATIENTS, {"search": "سامر 1"}).json()["count"] == 1
        page = client.get(PATIENTS, {"page_size": 2}).json()
        assert (page["count"], len(page["results"]), page["previous"]) == (3, 2, None)
        assert "page=2" in page["next"]
        last = client.get(page["next"]).json()
        assert (len(last["results"]), last["next"]) == (1, None)

    def test_a_student_with_no_patient_sees_none(self, api_as, world):
        _queued(world)

        assert api_as(world.student).get(PATIENTS).json()["count"] == 0

    @pytest.mark.parametrize("role", ["reception", "management", "technician", "super_admin"])
    def test_other_roles_are_refused(self, api_as, make_user, role, world):
        assert api_as(make_user(f"u_{role}", role)).get(PATIENTS).status_code == 403


class TestPatientDetail:
    def test_the_record_with_the_alerts_first(self, api_as, world, diagnosis):
        patient, entry = _queued(world)
        _assign(api_as, world, entry)
        diagnosis.add_alert(
            patient.id, MedicalAlertDTO(5, "يتناول مميعات الدم", "Takes anticoagulants")
        )

        response = api_as(world.student, language="ar").get(f"{PATIENTS}{patient.id}/")

        assert response.status_code == 200
        body = response.json()
        assert list(body) == ["alerts", "patient", "assignments"]
        assert body["alerts"] == [{"item_id": 5, "question": "يتناول مميعات الدم", "details": ""}]
        assert body["patient"]["file_no"] == patient.file_no
        assert [a["student_id"] for a in body["assignments"]] == [world.student.pk]
        assert {
            key: body["assignments"][0][key] for key in ("student_name_ar", "student_name_en")
        } == {"student_name_ar": "مستخدم 2021001", "student_name_en": "First student"}

    def test_a_student_gets_404_on_a_patient_not_assigned_to_them(self, api_as, world, diagnosis):
        patient, _entry = _queued(world)

        response = api_as(world.student).get(f"{PATIENTS}{patient.id}/")

        assert response.status_code == 404
        assert response.json()["code"] == "not_found"

    def test_no_alerts_without_a_diagnosis(self, api_as, world):
        """P1.4: the real diagnosis facade answers (no more 501)."""
        patient, _entry = _queued(world)

        response = api_as(world.supervisor).get(f"{PATIENTS}{patient.id}/")

        assert response.status_code == 200
        assert response.json()["alerts"] == []

    def test_reception_is_refused(self, api_as, world, diagnosis):
        patient, _entry = _queued(world)

        assert api_as(world.reception).get(f"{PATIENTS}{patient.id}/").status_code == 403


class TestTransfer:
    @pytest.fixture
    def assigned(self, api_as, world):
        patient, entry = _queued(world)
        _assign(api_as, world, entry)
        return patient

    def _transfer(self, api_as, user, patient, **body):
        return api_as(user).post(f"{PATIENTS}{patient.id}/transfer/", body, format="json")

    def test_sv09_the_patient_moves_with_the_reason(self, api_as, world, assigned, workcards):
        response = self._transfer(
            api_as,
            world.supervisor,
            assigned,
            to_student_id=world.other_student.pk,
            reason="الطالب مسافر",
        )

        assert response.status_code == 200, response.json()
        assert response.json()["from_student_id"] == world.student.pk
        assert response.json()["reason"] == "الطالب مسافر"
        transfer = PatientTransfer.objects.get()
        assert (transfer.to_student, transfer.by) == (world.other_student, world.supervisor)
        active = PatientAssignment.objects.filter(active=True)
        assert [a.student for a in active] == [world.other_student]
        assert api_as(world.student).get(PATIENTS).json()["count"] == 0
        assert workcards.transfers == [(assigned.id, world.student.pk, world.other_student.pk)]

    def test_a_reason_is_required(self, api_as, world, assigned, workcards):
        response = self._transfer(
            api_as, world.supervisor, assigned, to_student_id=world.other_student.pk, reason=""
        )

        assert response.status_code == 400
        assert response.json()["code"] == "reason_required"

    def test_with_the_real_workcards_module(self, api_as, world, assigned):
        # P1.6: workcards is built; a patient without open cases moves with none.
        response = self._transfer(
            api_as, world.supervisor, assigned, to_student_id=world.other_student.pk, reason="r"
        )

        assert response.status_code == 200, response.json()
        assert PatientTransfer.objects.get().moved_case_ids == []
        assert PatientAssignment.objects.get(active=True).student == world.other_student

    def test_sv09_the_diagnosis_draft_moves_to_the_new_student(self, api_as, world, assigned):
        diagnoses = "/api/v1/diagnoses/"
        started = api_as(world.student).post(diagnoses, {"patient_id": assigned.id}, format="json")
        assert started.status_code == 201, started.json()
        draft_id = started.json()["id"]

        response = self._transfer(
            api_as, world.supervisor, assigned, to_student_id=world.other_student.pk, reason="r"
        )

        assert response.status_code == 200, response.json()
        edit = {"chief_complaint": "ألم"}
        new_owner = api_as(world.other_student).patch(
            f"{diagnoses}{draft_id}/", edit, format="json"
        )
        assert new_owner.status_code == 200, new_owner.json()
        old_owner = api_as(world.student).patch(f"{diagnoses}{draft_id}/", edit, format="json")
        assert old_owner.status_code == 404

    def test_outside_scope_is_404(self, api_as, world, assigned, workcards):
        response = self._transfer(
            api_as,
            world.other_supervisor,
            assigned,
            to_student_id=world.other_student.pk,
            reason="r",
        )

        assert response.status_code == 404

    def test_a_student_is_refused(self, api_as, world, assigned, workcards):
        response = self._transfer(
            api_as, world.student, assigned, to_student_id=world.other_student.pk, reason="r"
        )

        assert response.status_code == 403
