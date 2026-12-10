"""X-ray sensor bridges (ST-16, SV-16, BR-16, US-27): who gets a clinic's bridge and its
pairing code.

The rule: a student seated in the clinic now, and the supervisors of the clinic. Service tests
use in-memory fakes; the API test uses the database, real JWT tokens and the real clock.
"""

from datetime import timedelta

import pytest

from apps.core.application.dtos import Actor

from .conftest import (
    ADMIN,
    DEAN,
    ENDO,
    IN_MORNING,
    MANAGER,
    MORNING_END,
    OTHER_CHAIR,
    OTHER_CLINIC,
    OTHER_SUPERVISOR,
    S1,
    S2,
    SUPERVISOR,
)

STUDENT_1 = Actor(S1, "student")
STUDENT_2 = Actor(S2, "student")


@pytest.fixture
def sensors(fakes):
    fakes.setup.add_sensor(ENDO, "2", "88B7-7RAL-HE82")
    fakes.setup.add_sensor(OTHER_CLINIC, "9", "AAAA-BBBB-CCCC")
    return fakes


def _clinics(bridges):
    return [b.clinic_id for b in bridges]


class TestStudent:
    def test_a_seated_student_gets_the_bridge_of_their_clinic(self, sensors):
        sensors.seat(student_ids=(S1,))

        (bridge,) = sensors.sensor_bridges().my_bridges(STUDENT_1)

        assert (bridge.clinic_id, bridge.sensor_number, bridge.pairing_code) == (
            ENDO,
            "2",
            "88B7-7RAL-HE82",
        )
        assert (bridge.clinic_number, bridge.clinic_name_en) == ("2", "Endo")

    def test_a_student_who_is_not_seated_gets_none(self, sensors):
        sensors.seat(student_ids=(S1,))

        assert sensors.sensor_bridges().my_bridges(STUDENT_2) == ()

    def test_a_student_seated_in_another_clinic_gets_only_that_clinic(self, sensors):
        sensors.seat(OTHER_CHAIR, (S2,), actor=OTHER_SUPERVISOR)

        assert _clinics(sensors.sensor_bridges().my_bridges(STUDENT_2)) == [OTHER_CLINIC]

    def test_freeing_the_chair_takes_the_bridge_away(self, sensors):
        sensors.seat(student_ids=(S1,))
        sensors.free()

        assert sensors.sensor_bridges().my_bridges(STUDENT_1) == ()

    def test_after_the_session_ends_the_bridge_is_gone_before_the_job_frees_the_chair(
        self, sensors
    ):
        sensors.seat(student_ids=(S1,))
        sensors.clock.set(MORNING_END + timedelta(minutes=1))

        assert sensors.sensor_bridges().my_bridges(STUDENT_1) == ()

    def test_a_clinic_without_a_sensor_gives_none(self, fakes):
        fakes.seat(student_ids=(S1,))

        assert fakes.sensor_bridges().my_bridges(STUDENT_1) == ()


class TestSupervisor:
    def test_a_supervisor_gets_the_bridges_of_their_clinics_without_being_seated(self, sensors):
        assert _clinics(sensors.sensor_bridges().my_bridges(SUPERVISOR)) == [ENDO]
        assert _clinics(sensors.sensor_bridges().my_bridges(OTHER_SUPERVISOR)) == [OTHER_CLINIC]


@pytest.mark.parametrize(
    "actor", [DEAN, ADMIN, MANAGER, Actor(4, "reception"), Actor(5, "technician")]
)
def test_other_roles_get_none(sensors, actor):
    assert sensors.sensor_bridges().my_bridges(actor) == ()


@pytest.mark.django_db
class TestApi:
    @pytest.fixture
    def with_sensor(self, world, at_damascus):
        at_damascus(IN_MORNING)
        for clinic, number, code in (
            (world.clinic, "2", "88B7-7RAL-HE82"),
            (world.other_clinic, "9", "AAAA-BBBB-CCCC"),
        ):
            clinic.sensor_number, clinic.sensor_pairing_code = number, code
            clinic.save(update_fields=["sensor_number", "sensor_pairing_code"])
        return world

    def test_seated_student_then_freed(self, with_sensor, api_as):
        world = with_sensor
        supervisor, student = api_as(world.supervisor), api_as(world.students[0])
        assert student.get("/api/v1/sensor-bridges/").json() == []

        seat = supervisor.post(
            f"/api/v1/chairs/{world.chairs[0].pk}/seat/",
            {"student_ids": [world.students[0].pk]},
            format="json",
        )
        assert seat.status_code == 201, seat.json()

        response = student.get("/api/v1/sensor-bridges/")
        assert response.status_code == 200
        assert response["Cache-Control"] == "no-store"
        assert response.json() == [
            {
                "clinic_id": world.clinic.pk,
                "clinic_number": "2",
                "clinic_name_ar": "اللبية",
                "clinic_name_en": "Endo",
                "sensor_number": "2",
                "pairing_code": "88B7-7RAL-HE82",
            }
        ]
        assert api_as(world.students[1]).get("/api/v1/sensor-bridges/").json() == []

        supervisor.post(f"/api/v1/chairs/{world.chairs[0].pk}/free/")
        assert student.get("/api/v1/sensor-bridges/").json() == []

    def test_supervisor_sees_only_their_clinics(self, with_sensor, api_as):
        body = api_as(with_sensor.supervisor).get("/api/v1/sensor-bridges/").json()

        assert [b["clinic_id"] for b in body] == [with_sensor.clinic.pk]

    def test_other_roles_are_refused(self, with_sensor, api_as):
        response = api_as(with_sensor.manager).get("/api/v1/sensor-bridges/")

        assert response.status_code == 403

    @pytest.mark.parametrize("role", ["reception", "technician", "super_admin"])  # dean: no app
    def test_br16_no_pairing_code_for_reception_technician_or_staff(
        self, with_sensor, api_as, make_user, role
    ):
        response = api_as(make_user(f"other_{role}", role)).get("/api/v1/sensor-bridges/")

        assert response.status_code == 403
        assert "88B7" not in response.content.decode()

    def test_supervisor_response_is_no_store(self, with_sensor, api_as):
        response = api_as(with_sensor.other_supervisor).get("/api/v1/sensor-bridges/")

        assert response["Cache-Control"] == "no-store"
        assert [b["clinic_id"] for b in response.json()] == [with_sensor.other_clinic.pk]
