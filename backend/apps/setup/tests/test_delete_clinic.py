"""Deleting and restoring a clinic (DB-04, DB-25, SYS-10, BR-13): the services with in-memory
fakes, then the dashboard against PostgreSQL."""

from datetime import UTC, datetime, timedelta

import pytest
from django.utils import timezone

from apps.core.domain.errors import DomainError, NotFoundError
from apps.core.models import AuditLog
from apps.patients.testing import InMemoryPatientsFacade
from apps.scheduling.application.dtos import OccupancyDTO
from apps.setup import container
from apps.setup.application.services import (
    DeleteClinic,
    GetClinicContents,
    RenewSensorKey,
    RestoreClinic,
)
from apps.setup.domain.records import Table
from apps.setup.models import Chair, Clinic, Session

from .helpers import ADMIN, NOT_ADMINS, clinic

SENSOR = {"sensor_number": "5", "sensor_pairing_code": "CODE"}


class TestServices:
    @pytest.fixture
    def patients(self):
        return InMemoryPatientsFacade()

    @pytest.fixture
    def contents(self, fakes, patients):
        return GetClinicContents(fakes.store.chairs, patients, fakes.scheduling, fakes.clock)

    @pytest.fixture
    def delete(self, fakes, contents):
        s = fakes.store
        service = DeleteClinic(
            s.records, s.clinics, contents, fakes.set_record_active(), fakes.audit, fakes.uow
        )
        return lambda clinic_id, actor=ADMIN: service.execute(actor, clinic_id)

    @pytest.fixture
    def restore(self, fakes):
        service = RestoreClinic(fakes.set_record_active())
        return lambda clinic_id, actor=ADMIN: service.execute(actor, clinic_id)

    @pytest.fixture
    def seat(self, fakes):
        def seat(clinic_id, *student_ids, freed=False):
            now = datetime.combine(fakes.clock.today(), datetime.min.time(), UTC)
            fakes.scheduling.add_occupancy(
                OccupancyDTO(
                    id=len(fakes.scheduling.occupancies) + 1,
                    chair_id=1,
                    clinic_id=clinic_id,
                    day=fakes.clock.today(),
                    session_id=1,
                    student_ids=student_ids,
                    seated_by_id=50,
                    seated_at=now,
                    ends_at=now + timedelta(hours=1),
                    freed_at=now if freed else None,
                )
            )

        return seat

    def is_active(self, fakes, clinic_id):
        return fakes.store.records.get(Table.CLINIC, clinic_id).is_active

    def test_sys10_an_empty_clinic_is_switched_off_and_audited(self, fakes, delete):
        clinic_id = fakes.save(Table.CLINIC, **clinic())

        delete(clinic_id)

        assert not self.is_active(fakes, clinic_id)
        assert fakes.audit.entries[-1].action == "deactivate"
        assert fakes.audit.entries[-1].object_id == str(clinic_id)

    def test_refused_while_patients_wait(self, fakes, patients, delete):
        clinic_id = fakes.save(Table.CLINIC, **clinic(**SENSOR))
        patients.queue = {3: clinic_id, 4: clinic_id, 5: clinic_id + 100}

        with pytest.raises(DomainError) as error:
            delete(clinic_id)

        assert error.value.code == "clinic_has_waiting_patients"
        assert error.value.details == {"count": 2}
        stored = fakes.store.records.get(Table.CLINIC, clinic_id)
        assert stored.is_active
        assert stored.values["sensor_number"] == "5"

    def test_refused_while_students_are_seated(self, fakes, seat, delete):
        clinic_id = fakes.save(Table.CLINIC, **clinic())
        seat(clinic_id, 40, 41)
        seat(clinic_id, 42, freed=True)
        seat(clinic_id + 100, 43)

        with pytest.raises(DomainError) as error:
            delete(clinic_id)

        assert error.value.code == "clinic_has_seated_students"
        assert error.value.details == {"count": 2}
        assert self.is_active(fakes, clinic_id)

    def test_students_who_left_do_not_stop_it(self, fakes, seat, delete):
        clinic_id = fakes.save(Table.CLINIC, **clinic())
        seat(clinic_id, 40, freed=True)

        delete(clinic_id)

        assert not self.is_active(fakes, clinic_id)

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda actor: actor.role)
    def test_only_the_setup_admins(self, fakes, delete, restore, actor):
        clinic_id = fakes.save(Table.CLINIC, **clinic())
        with pytest.raises(DomainError, match="permission_denied"):
            delete(clinic_id, actor)
        assert self.is_active(fakes, clinic_id)

        delete(clinic_id)
        with pytest.raises(DomainError, match="permission_denied"):
            restore(clinic_id, actor)
        assert not self.is_active(fakes, clinic_id)

    def test_db25_the_bridge_number_and_the_key_are_freed(self, fakes, delete):
        clinic_id = fakes.save(Table.CLINIC, **clinic(**SENSOR))
        key = RenewSensorKey(fakes.store.clinics, fakes.audit, fakes.uow).execute(ADMIN, clinic_id)
        assert fakes.facade().clinic_of_sensor_key(key) == clinic_id

        delete(clinic_id)

        assert fakes.store.sensor_keys[clinic_id] == ""
        assert fakes.facade().clinic_of_sensor_key(key) is None
        other = fakes.save(Table.CLINIC, **clinic(number="6", **SENSOR))
        assert fakes.store.records.get(Table.CLINIC, other).values["sensor_number"] == "5"
        assert "CODE" not in str(fakes.audit.entries)

    def test_restore_brings_it_back_without_the_bridge(self, fakes, delete, restore):
        clinic_id = fakes.save(Table.CLINIC, **clinic(**SENSOR))
        chair_id = fakes.save(Table.CHAIR, clinic_id=clinic_id, number=1)
        delete(clinic_id)

        restore(clinic_id)

        stored = fakes.store.records.get(Table.CLINIC, clinic_id)
        assert stored.is_active
        assert (stored.values["number"], stored.values["sensor_number"]) == ("5", "")
        assert [c.id for c in fakes.facade().list_chairs(clinic_id)] == [chair_id]
        assert fakes.audit.entries[-1].action == "activate"

    def test_deleting_twice_changes_nothing(self, fakes, patients, delete):
        clinic_id = fakes.save(Table.CLINIC, **clinic())
        delete(clinic_id)
        written = len(fakes.audit.entries)
        patients.queue = {3: clinic_id}

        delete(clinic_id)

        assert len(fakes.audit.entries) == written

    def test_a_clinic_that_does_not_exist(self, delete, restore):
        for service in (delete, restore):
            with pytest.raises(NotFoundError):
                service(999)

    def test_what_the_clinic_holds(self, fakes, patients, seat, contents):
        clinic_id = fakes.save(Table.CLINIC, **clinic())
        for number in (1, 2):
            fakes.save(Table.CHAIR, clinic_id=clinic_id, number=number)
        patients.queue = {3: clinic_id}
        seat(clinic_id, 40, 41)

        found = contents.execute(clinic_id)

        assert (found.chairs, found.waiting_patients, found.seated_students) == (2, 1, 2)


LIST = "/dashboard/setup/clinic/"


@pytest.mark.django_db
class TestDashboard:
    @pytest.fixture
    def admin_client(self, dashboard):
        return dashboard("super_admin")

    @pytest.fixture
    def endo(self):
        row = Clinic.objects.create(
            number="5", name_ar="عيادة اللبية", name_en="Endo", type="diagnosis", **SENSOR
        )
        Chair.objects.create(clinic=row, number=1)
        return row

    @pytest.fixture
    def waiting(self, endo, make_user):
        from apps.patients.models import DiagnosisQueueEntry, Patient

        patient = Patient.objects.create(file_no="2026-000001", full_name="سامر أحمد", sex="male")
        return DiagnosisQueueEntry.objects.create(
            patient=patient, clinic=endo, sent_at=timezone.now()
        )

    @pytest.fixture
    def seated(self, endo, make_user):
        from apps.scheduling.models import ChairOccupancy, OccupancyStudent

        session = Session.objects.create(
            clinic=endo, name_ar="x", name_en="x", start_time="00:00", end_time="23:59", order=1
        )
        now = timezone.now()
        occupancy = ChairOccupancy.objects.create(
            chair=endo.chairs.get(),
            clinic=endo,
            date=timezone.localdate(),
            session=session,
            seated_at=now,
            ends_at=now + timedelta(hours=1),
            seated_by=make_user("supervisor.one", "supervisor"),
        )
        OccupancyStudent.objects.create(
            occupancy=occupancy, student=make_user("student.one", "student")
        )
        return occupancy

    def delete_url(self, row):
        return f"{LIST}{row.pk}/delete-clinic/"

    def restore_url(self, row):
        return f"{LIST}{row.pk}/restore-clinic/"

    def bulk(self, client, action, row, query=""):
        data = {"action": action, "_selected_action": [row.pk]}
        return client.post(LIST + query, data, follow=True)

    def test_two_clicks_delete_an_empty_clinic(self, admin_client, endo):
        page = admin_client.get(f"{LIST}{endo.pk}/change/").content.decode()
        assert self.delete_url(endo) in page
        assert self.restore_url(endo) not in page
        assert self.delete_url(endo) in admin_client.get(LIST).content.decode()

        confirm = admin_client.get(self.delete_url(endo))
        assert confirm.status_code == 200
        assert "Nothing is erased" in confirm.content.decode()
        response = admin_client.post(self.delete_url(endo), follow=True)

        endo.refresh_from_db()
        assert endo.is_active is False
        assert (endo.sensor_number, endo.sensor_upload_key_hash) == ("", "")
        assert "was deleted" in response.content.decode()
        assert list(response.context["cl"].queryset) == []
        assert container.facade().list_clinics() == ()
        entry = AuditLog.objects.get(model="setup.Clinic", action="deactivate")
        assert (entry.object_id, entry.user_id) == (str(endo.pk), admin_client.user.pk)

    @pytest.mark.parametrize(
        ("holds", "why"), [("waiting", "queue: 1"), ("seated", "in it now: 1")]
    )
    def test_no_button_deletes_a_clinic_with_people_in_it(
        self, admin_client, endo, request, holds, why
    ):
        request.getfixturevalue(holds)

        page = admin_client.get(self.delete_url(endo)).content.decode()
        assert why in page
        assert 'type="submit"' not in page.split('id="content"')[-1].split("dashboard-narrow")[-1]
        answers = [
            admin_client.post(self.delete_url(endo)),
            self.bulk(admin_client, "deactivate_selected", endo),
        ]

        for answer in answers:
            assert why in answer.content.decode()
        endo.refresh_from_db()
        assert endo.is_active is True
        assert endo.sensor_number == "5"

    def test_the_bulk_action_also_frees_the_bridge(self, admin_client, endo):
        self.bulk(admin_client, "deactivate_selected", endo)

        endo.refresh_from_db()
        assert (endo.is_active, endo.sensor_number) == (False, "")

    def test_the_list_shows_the_deleted_ones_one_filter_away(self, admin_client, endo):
        gone = Clinic.objects.create(number="6", name_ar="x", name_en="x", type="lab")
        gone.deactivate()

        def shown(query=""):
            return set(admin_client.get(LIST + query).context["cl"].queryset)

        assert shown() == {endo}
        assert shown("?state=deleted") == {gone}
        assert shown("?state=all") == {endo, gone}

    def test_restore_from_the_page_of_a_deleted_clinic(self, admin_client, endo):
        admin_client.post(self.delete_url(endo))
        page = admin_client.get(f"{LIST}{endo.pk}/change/").content.decode()
        assert "This clinic is deleted" in page
        assert self.restore_url(endo) in page
        assert self.delete_url(endo) not in page
        assert "Chair 1" in page  # its chairs are still there to read
        assert "Chairs to add" not in page
        assert "Sensor bridge number" not in page
        deleted = admin_client.get(f"{LIST}?state=deleted").content.decode()
        assert self.restore_url(endo) in deleted

        assert admin_client.get(self.restore_url(endo)).status_code == 200
        response = admin_client.post(self.restore_url(endo), follow=True)

        endo.refresh_from_db()
        assert endo.is_active is True
        assert endo.chairs.count() == 1
        assert "was restored" in response.content.decode()
        assert "This clinic is deleted" not in response.content.decode()
        assert AuditLog.objects.filter(model="setup.Clinic", action="activate").count() == 1

    def test_the_bulk_action_restores_too(self, admin_client, endo):
        admin_client.post(self.delete_url(endo))

        self.bulk(admin_client, "activate_selected", endo, "?state=deleted")

        endo.refresh_from_db()
        assert endo.is_active is True

    def test_the_history_is_still_readable(self, admin_client, endo, waiting):
        from apps.patients.models import DiagnosisQueueEntry

        DiagnosisQueueEntry.objects.update(status="cancelled")
        admin_client.post(self.delete_url(endo))

        waiting.refresh_from_db()
        assert waiting.clinic == endo
        history = admin_client.get("/dashboard/core/auditlog/")
        assert history.status_code == 200

    @pytest.mark.parametrize("role", ["management", "reception", "supervisor"])
    def test_other_roles_cannot_delete_or_restore(self, dashboard, endo, role):
        client = dashboard(role)
        listing = client.get(LIST)
        assert self.delete_url(endo) not in listing.content.decode()
        for call in (client.get, client.post):
            assert call(self.delete_url(endo)).status_code == 403
        endo.refresh_from_db()
        assert endo.is_active is True

        endo.deactivate()
        assert client.post(self.restore_url(endo)).status_code == 403
        endo.refresh_from_db()
        assert endo.is_active is False

    def test_the_pages_are_in_arabic(self, dashboard, endo, waiting):
        client = dashboard("super_admin")
        client.cookies.pop("django_language", None)

        page = client.get(self.delete_url(endo)).content.decode()
        assert 'dir="rtl"' in page
        assert "لا يمكن حذف العيادة" in page
        assert "لا يُمحى شيء" in page
        assert "حذف" in client.get(LIST).content.decode()
        waiting.deactivate()
        done = client.post(self.delete_url(endo), follow=True).content.decode()
        assert "حُذفت العيادة" in done
        assert "هذه العيادة محذوفة" in client.get(f"{LIST}{endo.pk}/change/").content.decode()
        assert "استعادة العيادة" in client.get(self.restore_url(endo)).content.decode()

    def test_after_an_edit_the_message_says_changed(self, dashboard, endo):
        client = dashboard("super_admin")
        client.cookies.pop("django_language", None)

        response = client.post(
            f"{LIST}{endo.pk}/change/",
            {
                "number": "5",
                "name_ar": "عيادة اللبية",
                "name_en": "Endo",
                "type": "diagnosis",
                "department": "",
                "building": "B",
                "floor": "",
                "chairs_to_add": "",
                **SENSOR,
                "chairs-TOTAL_FORMS": "0",
                "chairs-INITIAL_FORMS": "0",
                "_save": "1",
            },
            follow=True,
        )

        (message,) = [str(m) for m in response.context["messages"]]
        assert message.startswith("عُدّلت العيادة")
        endo.refresh_from_db()
        assert endo.building == "B"
