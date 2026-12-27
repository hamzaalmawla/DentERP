"""The Patients dashboard screens (DB-08 to DB-11, DB-20): who opens them, registration with
the duplicate checks, details with their history, "Send to diagnosis clinic", today's queue."""

import pytest
from django.urls import reverse

from apps.core.models import AuditLog
from apps.patients import container
from apps.patients.application.services import (
    AssignFromQueueCommand,
    RegisterPatientCommand,
    SendToQueueCommand,
)
from apps.patients.models import (
    DiagnosisQueueEntry,
    Patient,
    PatientAssignment,
    PatientTransfer,
)

from .conftest import actor_of
from .helpers import details

pytestmark = pytest.mark.django_db

LIST = reverse("admin:patients_patient_changelist")
ADD = reverse("admin:patients_patient_add")
QUEUE = reverse("admin:patients_diagnosisqueueentry_changelist")
DETAIL_FIELDS = {"full_name", "national_id", "date_of_birth", "sex", "job", "phone", "address"}


def _change(patient_id) -> str:
    return reverse("admin:patients_patient_change", args=[patient_id])


def _form(**values) -> dict:
    return {
        "full_name": "أحمد محمد العلي",
        "national_id": "01020304050",
        "date_of_birth": "1990-05-01",
        "sex": "male",
        "job": "مهندس",
        "phone": "0933123456",
        "address": "دمشق",
        **values,
    }


def _register(world, **values):
    return container.register_patient().execute(
        actor_of(world.reception, "reception"), RegisterPatientCommand(details(**values))
    )


def _shown_fields(response) -> set[str]:
    form = response.context["adminform"]
    return {
        field
        for fieldset in form
        for line in fieldset
        for field in (line.fields if hasattr(line, "fields") else [])
    } - {"confirm_duplicate"}


class TestWhoOpensWhat:
    @pytest.mark.parametrize("url", [LIST, ADD, QUEUE])
    @pytest.mark.parametrize("who", ["reception", "admin"])
    def test_reception_and_the_administrator(self, dashboard_as, world, who, url):
        assert dashboard_as(getattr(world, who)).get(url).status_code == 200

    @pytest.mark.parametrize("who", ["management", "supervisor"])
    def test_management_and_supervisors_read_only(self, dashboard_as, world, who):
        client = dashboard_as(getattr(world, who))

        assert client.get(LIST).status_code == 200
        assert client.get(QUEUE).status_code == 200
        assert client.get(ADD).status_code == 403

    def test_supervisors_find_patients_under_clinical(self, dashboard_as, world):
        response = dashboard_as(world.supervisor).get(QUEUE)
        navigation = [str(group["title"]) for group in response.context["sidebar_navigation"]]

        assert "Clinical" in navigation
        assert "Patients" not in navigation


class TestRegister:
    def test_us09_reception_registers_a_patient(self, dashboard_as, world):
        response = dashboard_as(world.reception).post(ADD, _form())

        assert response.status_code == 302
        patient = Patient.objects.get()
        assert patient.file_no.endswith("-000001")
        assert patient.created_by == world.reception
        assert AuditLog.objects.filter(action="create", model="patients.Patient").count() == 1

    def test_us09_a_matching_national_id_blocks_saving(self, dashboard_as, world):
        _register(world)

        response = dashboard_as(world.reception).post(
            ADD, _form(full_name="شخص آخر", phone="", confirm_duplicate="on")
        )

        assert response.status_code == 200
        assert "national_id" in response.context["adminform"].form.errors
        assert Patient.objects.count() == 1

    def test_us09_a_matching_name_and_phone_warns_then_saves_on_confirm(self, dashboard_as, world):
        first = _register(world)
        client = dashboard_as(world.reception)

        warned = client.post(ADD, _form(national_id="999"))
        assert warned.status_code == 200
        assert first.file_no in str(warned.context["adminform"].form.errors["confirm_duplicate"])
        assert Patient.objects.count() == 1

        saved = client.post(ADD, _form(national_id="999", confirm_duplicate="on"))
        assert saved.status_code == 302
        assert Patient.objects.count() == 2

    def test_an_invalid_value_shows_on_its_field(self, dashboard_as, world):
        response = dashboard_as(world.reception).post(ADD, _form(phone="12"))

        assert "phone" in response.context["adminform"].form.errors
        assert not Patient.objects.exists()


class TestEditAndHistory:
    def test_editing_details_writes_a_history_row_shown_on_the_page(self, dashboard_as, world):
        patient = _register(world)
        client = dashboard_as(world.reception)

        response = client.post(_change(patient.id), _form(address="حلب"))

        assert response.status_code == 302
        stored = Patient.objects.get()
        assert stored.address == "حلب"
        assert stored.history.count() == 2
        page = client.get(_change(patient.id)).content.decode()
        assert "Change history" in page
        assert "address" in page

    def test_reception_sees_no_clinical_field(self, dashboard_as, world):
        patient = _register(world)

        response = dashboard_as(world.reception).get(_change(patient.id))

        assert _shown_fields(response) == {"file_no", *DETAIL_FIELDS, "change_history"}

    @pytest.mark.parametrize("who", ["management", "supervisor"])
    def test_read_only_roles_cannot_change(self, dashboard_as, world, who):
        patient, _entry = _sent(world)

        client = dashboard_as(getattr(world, who))
        assert client.get(_change(patient.id)).status_code == 200
        assert client.post(_change(patient.id), _form(address="حلب")).status_code == 403
        assert Patient.objects.get().address == "دمشق"


def _sent(world, clinic=None, **values):
    patient = _register(world, **values)
    entry = container.send_to_diagnosis_queue().execute(
        actor_of(world.reception, "reception"),
        SendToQueueCommand(patient.id, (clinic or world.clinic).pk),
    )
    return patient, entry


class TestSearch:
    def test_by_part_of_a_name_or_a_phone(self, dashboard_as, world):
        first = _register(world, full_name="أسامة الحمصي", phone="0944555666", national_id="777")
        _register(world, full_name="رنا", phone="0911000000", national_id="2")
        client = dashboard_as(world.reception)

        for text in ("اسامه", "555666", first.file_no, "777"):
            response = client.get(LIST, {"q": text})
            assert [p.pk for p in response.context["cl"].result_list] == [first.id], text

    def test_a_supervisor_sees_only_their_scope(self, dashboard_as, world):
        mine, _ = _sent(world)
        _sent(world, world.other_clinic, national_id="2", phone="")

        response = dashboard_as(world.supervisor).get(LIST)

        assert [p.pk for p in response.context["cl"].result_list] == [mine.id]


class TestSendToQueue:
    def test_us09_reception_sends_the_patient_to_a_diagnosis_clinic(self, dashboard_as, world):
        patient = _register(world)
        url = reverse("admin:patients_patient_send_to_queue_action", args=[patient.id])
        client = dashboard_as(world.reception)

        page = client.get(url)
        assert page.status_code == 200
        choices = dict(page.context["form"].fields["clinic_id"].choices)
        assert set(choices) == {world.clinic.pk, world.other_clinic.pk}  # never the Endo clinic

        response = client.post(url, {"clinic_id": world.clinic.pk})
        assert response.status_code == 302
        entry = DiagnosisQueueEntry.objects.get()
        assert (entry.patient_id, entry.clinic, entry.status) == (
            patient.id,
            world.clinic,
            "waiting",
        )

    def test_a_second_waiting_entry_is_refused_on_the_form(self, dashboard_as, world):
        patient, _entry = _sent(world)
        url = reverse("admin:patients_patient_send_to_queue_action", args=[patient.id])

        response = dashboard_as(world.reception).post(url, {"clinic_id": world.other_clinic.pk})

        assert response.status_code == 200
        assert response.context["form"].errors
        assert DiagnosisQueueEntry.objects.count() == 1

    @pytest.mark.parametrize("who", ["management", "supervisor"])
    def test_read_only_roles_cannot_send(self, dashboard_as, world, who):
        patient, _entry = _sent(world)
        url = reverse("admin:patients_patient_send_to_queue_action", args=[patient.id])

        response = dashboard_as(getattr(world, who)).post(url, {"clinic_id": world.clinic.pk})

        assert response.status_code == 403


class TestTodaysQueue:
    def test_reception_sees_todays_queue_with_each_status(self, dashboard_as, world):
        _first, entry = _sent(world)
        _sent(world, world.other_clinic, national_id="2", phone="")
        container.assign_from_queue().execute(
            actor_of(world.supervisor, "supervisor"),
            AssignFromQueueCommand(entry.id, world.student.pk),
        )

        response = dashboard_as(world.reception).get(QUEUE)

        assert response.status_code == 200
        rows = response.context["cl"].result_list
        assert [row.status for row in rows] == ["assigned", "waiting"]
        page = response.content.decode()
        assert "First student" in page
        assert "Assigned" in page

    def test_a_supervisor_sees_their_clinics_only(self, dashboard_as, world):
        _sent(world)
        _sent(world, world.other_clinic, national_id="2", phone="")

        response = dashboard_as(world.supervisor).get(QUEUE)

        assert [row.clinic_id for row in response.context["cl"].result_list] == [world.clinic.pk]

    def test_patients_waiting_from_earlier_days_stay_in_sight(self, dashboard_as, world):
        _patient, waiting = _sent(world)
        _patient, assigned = _sent(world, national_id="2", phone="")
        container.assign_from_queue().execute(
            actor_of(world.supervisor, "supervisor"),
            AssignFromQueueCommand(assigned.id, world.student.pk),
        )
        DiagnosisQueueEntry.objects.update(sent_at=waiting.sent_at.replace(year=2025))
        _patient, today = _sent(world, national_id="3", phone="")
        client = dashboard_as(world.reception)

        def shown(**query):
            return [row.pk for row in client.get(QUEUE, query).context["cl"].result_list]

        assert shown() == [waiting.id, today.id]
        assert shown(day="today") == [today.id]
        assert shown(day="all") == [waiting.id, assigned.id, today.id]


class TestCancelFromTheQueue:
    """DB-20: reception and the clinic's supervisor take out a patient who left."""

    @staticmethod
    def _url(entry) -> str:
        return reverse("admin:patients_diagnosisqueueentry_cancel", args=[entry.id])

    @pytest.mark.parametrize("who", ["reception", "admin", "supervisor"])
    def test_the_row_leads_to_the_page_which_cancels(self, dashboard_as, world, who):
        _patient, entry = _sent(world)
        client = dashboard_as(getattr(world, who))
        assert self._url(entry) in client.get(QUEUE).content.decode()
        assert client.get(self._url(entry)).status_code == 200

        response = client.post(self._url(entry), {"reason": "غادر المريض"})

        assert response.status_code == 302
        assert response.url == QUEUE
        row = DiagnosisQueueEntry.objects.get()
        assert (row.status, row.cancel_reason) == ("cancelled", "غادر المريض")
        page = client.get(QUEUE).content.decode()
        assert "غادر المريض" in page
        assert self._url(entry) not in page  # nothing left to cancel

    def test_a_missing_reason_shows_on_its_field(self, dashboard_as, world):
        _patient, entry = _sent(world)

        response = dashboard_as(world.reception).post(self._url(entry), {"reason": " "})

        assert response.status_code == 200
        assert "reason" in response.context["form"].errors
        assert DiagnosisQueueEntry.objects.get().status == "waiting"

    def test_a_patient_given_to_a_student_meanwhile(self, dashboard_as, world):
        _patient, entry = _sent(world)
        container.assign_from_queue().execute(
            actor_of(world.supervisor, "supervisor"),
            AssignFromQueueCommand(entry.id, world.student.pk),
        )

        response = dashboard_as(world.reception).post(self._url(entry), {"reason": "غادر"})

        assert response.status_code == 200
        assert "no longer waiting" in response.content.decode()

    def test_management_only_reads(self, dashboard_as, world):
        _patient, entry = _sent(world)
        client = dashboard_as(world.management)

        assert self._url(entry) not in client.get(QUEUE).content.decode()
        assert client.post(self._url(entry), {"reason": "غادر"}).status_code == 403

    def test_a_supervisor_of_another_clinic_does_not_find_it(self, dashboard_as, world):
        _patient, entry = _sent(world, world.other_clinic)

        client = dashboard_as(world.supervisor)
        assert client.post(self._url(entry), {"reason": "غادر"}).status_code == 404


class TestAssignFromTheQueue:
    """SV-03 and DB-21: the clinic's supervisor gives a waiting patient to a student."""

    @staticmethod
    def _url(entry) -> str:
        return reverse("admin:patients_diagnosisqueueentry_assign", args=[entry.id])

    def test_the_row_leads_to_the_page_which_assigns(self, dashboard_as, world):
        _patient, entry = _sent(world)
        client = dashboard_as(world.supervisor)
        assert self._url(entry) in client.get(QUEUE).content.decode()
        page = client.get(self._url(entry))
        assert [pk for pk, _name in page.context["form"].fields["student_id"].choices if pk] == [
            world.student.pk,
            world.other_student.pk,
        ]

        response = client.post(self._url(entry), {"student_id": world.student.pk})

        assert (response.status_code, response.url) == (302, QUEUE)
        row = DiagnosisQueueEntry.objects.get()
        assert (row.status, row.assigned_student_id) == ("assigned", world.student.pk)
        assert PatientAssignment.objects.get().student_id == world.student.pk
        assert self._url(entry) not in client.get(QUEUE).content.decode()

    def test_a_student_who_is_not_offered_is_refused(self, dashboard_as, world, make_user):
        _patient, entry = _sent(world)
        stranger = make_user("2021009", "student")

        response = dashboard_as(world.supervisor).post(
            self._url(entry), {"student_id": stranger.pk}
        )

        assert response.status_code == 200
        assert "student_id" in response.context["form"].errors
        assert DiagnosisQueueEntry.objects.get().status == "waiting"

    def test_a_patient_taken_meanwhile_shows_the_services_message(self, dashboard_as, world):
        _patient, entry = _sent(world)
        container.assign_from_queue().execute(
            actor_of(world.supervisor, "supervisor"),
            AssignFromQueueCommand(entry.id, world.other_student.pk),
        )

        response = dashboard_as(world.supervisor).post(
            self._url(entry), {"student_id": world.student.pk}
        )

        assert response.status_code == 200
        assert "no longer waiting" in response.content.decode()

    @pytest.mark.parametrize("who", ["reception", "management", "admin"])
    def test_only_supervisors(self, dashboard_as, world, who):
        _patient, entry = _sent(world)
        client = dashboard_as(getattr(world, who))

        assert self._url(entry) not in client.get(QUEUE).content.decode()
        assert client.get(self._url(entry)).status_code == 403

    def test_a_supervisor_of_another_clinic_does_not_find_it(self, dashboard_as, world):
        _patient, entry = _sent(world)

        assert dashboard_as(world.other_supervisor).get(self._url(entry)).status_code == 404


class TestTransfer:
    """SV-09, US-17 and DB-21: a supervisor moves a patient to another student."""

    @staticmethod
    def _url(patient) -> str:
        return reverse("admin:patients_patient_transfer_action", args=[patient.id])

    @pytest.fixture
    def assigned(self, world):
        patient, entry = _sent(world)
        container.assign_from_queue().execute(
            actor_of(world.supervisor, "supervisor"),
            AssignFromQueueCommand(entry.id, world.student.pk),
        )
        return patient

    def test_the_patient_page_leads_to_the_page_which_transfers(
        self, dashboard_as, world, assigned
    ):
        client = dashboard_as(world.supervisor)
        assert self._url(assigned) in client.get(_change(assigned.id)).content.decode()
        form = client.get(self._url(assigned)).context["form"]
        assert "from_student_id" not in form.fields  # one student has the patient
        assert [pk for pk, _name in form.fields["to_student_id"].choices if pk] == [
            world.other_student.pk
        ]

        response = client.post(
            self._url(assigned), {"to_student_id": world.other_student.pk, "reason": "غياب"}
        )

        assert (response.status_code, response.url) == (302, _change(assigned.id))
        moved = PatientTransfer.objects.get()
        assert (moved.from_student_id, moved.to_student_id, moved.reason) == (
            world.student.pk,
            world.other_student.pk,
            "غياب",
        )

    def test_several_students_have_the_patient_choose_which_one(
        self, dashboard_as, world, assigned, make_user
    ):
        from apps.academics.models import Course, Enrollment

        third = make_user("2021003", "student")
        course = Course.objects.get()
        Enrollment.objects.create(student=third, course=course, term=world.term)
        PatientAssignment.objects.create(
            patient_id=assigned.id, student=world.other_student, purpose="diagnosis"
        )
        client = dashboard_as(world.supervisor)
        form = client.get(self._url(assigned)).context["form"]
        assert {pk for pk, _name in form.fields["from_student_id"].choices if pk} == {
            world.student.pk,
            world.other_student.pk,
        }

        response = client.post(
            self._url(assigned),
            {
                "from_student_id": world.other_student.pk,
                "to_student_id": third.pk,
                "reason": "غياب",
            },
        )

        assert response.status_code == 302
        assert PatientTransfer.objects.get().from_student_id == world.other_student.pk

    def test_a_missing_reason_shows_on_its_field(self, dashboard_as, world, assigned):
        response = dashboard_as(world.supervisor).post(
            self._url(assigned), {"to_student_id": world.other_student.pk, "reason": " "}
        )

        assert response.status_code == 200
        assert "reason" in response.context["form"].errors
        assert not PatientTransfer.objects.exists()

    def test_nobody_has_the_patient(self, dashboard_as, world):
        patient, _entry = _sent(world)

        response = dashboard_as(world.supervisor).post(
            self._url(patient), {"to_student_id": world.student.pk, "reason": "غياب"}
        )

        assert response.status_code == 200
        assert "No student is assigned" in response.content.decode()

    @pytest.mark.parametrize("who", ["reception", "management", "admin"])
    def test_only_supervisors(self, dashboard_as, world, assigned, who):
        client = dashboard_as(getattr(world, who))

        assert self._url(assigned) not in client.get(_change(assigned.id)).content.decode()
        assert client.post(self._url(assigned), {}).status_code == 403

    def test_a_supervisor_of_another_clinic_does_not_find_it(self, dashboard_as, world, assigned):
        assert dashboard_as(world.other_supervisor).get(self._url(assigned)).status_code == 404

    def test_in_arabic(self, dashboard_as, world, assigned):
        page = dashboard_as(world.supervisor, language="ar").get(self._url(assigned))

        assert "نقل إلى طالب آخر" in page.content.decode()


def test_errors_and_screens_are_in_arabic(dashboard_as, world):
    first = _register(world)

    response = dashboard_as(world.reception, language="ar").post(ADD, _form(full_name="آخر"))

    errors = response.context["adminform"].form.errors["national_id"]
    assert errors == [f"يوجد مريض مسجل بهذا الرقم الوطني (الإضبارة {first.file_no})."]
    assert "رقم الإضبارة" in dashboard_as(world.reception, language="ar").get(LIST).content.decode()
