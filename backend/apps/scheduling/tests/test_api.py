"""Scheduling API (P1.5b): chairs now, seatable students, seat and free, with real JWT
tokens. Only a supervisor of the clinic may use them."""

import pytest

from .conftest import BETWEEN_SESSIONS, IN_MORNING


@pytest.fixture
def sup(world, api_as, at_damascus):
    at_damascus(IN_MORNING)
    return api_as(world.supervisor)


def _seat(client, chair, *students):
    return client.post(
        f"/api/v1/chairs/{chair.pk}/seat/", {"student_ids": [s.pk for s in students]}, format="json"
    )


@pytest.mark.django_db
class TestMyClinics:
    """``GET /clinics/mine/`` (SV-11, SV-15): only the clinics the supervisor works in."""

    URL = "/api/v1/clinics/mine/"

    def test_only_the_clinics_of_the_supervisor(self, world, sup):
        response = sup.get(self.URL, headers={"accept-language": "ar"})

        assert response.status_code == 200, response.json()
        assert response.json() == [
            {
                "id": world.clinic.pk,
                "number": "2",
                "name": "اللبية",
                "type": "treatment",
            }
        ]

    def test_the_name_is_in_the_language_of_the_request(self, world, sup):
        [clinic] = sup.get(self.URL, headers={"accept-language": "en"}).json()

        assert clinic["name"] == "Endo"

    def test_a_clinic_out_of_use_is_left_out(self, world, sup):
        world.clinic.is_active = False
        world.clinic.save()

        assert sup.get(self.URL).json() == []

    def test_a_supervisor_with_no_clinic_gets_none(self, make_user, api_as):
        assert api_as(make_user("sup3", "supervisor")).get(self.URL).json() == []

    @pytest.mark.parametrize("who", ["student", "manager"])
    def test_other_roles_are_refused(self, world, api_as, who):
        user = world.students[0] if who == "student" else world.manager

        assert api_as(user).get(self.URL).status_code == 403


@pytest.mark.django_db
class TestSupervisor:
    def test_chairs_now(self, world, sup):
        _seat(sup, world.chairs[0], world.students[0])

        response = sup.get(f"/api/v1/clinics/{world.clinic.pk}/chairs/now/")

        assert response.status_code == 200
        body = response.json()
        assert body["closed"] is False
        assert body["counts"] == {"out_of_service": 1, "busy": 1, "reserved": 0, "available": 1}
        chairs = {c["id"]: c for c in body["chairs"]}
        busy = chairs[world.chairs[0].pk]
        assert busy["state"] == "busy"
        assert busy["display_name"] == "A1"
        assert [s["id"] for s in busy["students"]] == [world.students[0].pk]
        assert chairs[world.broken.pk]["state"] == "out_of_service"
        assert "patient" not in str(body)

    def test_seat_and_free(self, world, sup):
        chair = world.chairs[1]

        seated = _seat(sup, chair, *world.students[:3])
        assert seated.status_code == 201, seated.json()
        assert seated.json()["end_reason"] is None
        assert len(seated.json()["student_ids"]) == 3

        freed = sup.post(f"/api/v1/chairs/{chair.pk}/free/")
        assert freed.status_code == 200, freed.json()
        assert freed.json()["end_reason"] == "freed"

    @pytest.mark.parametrize(
        ("case", "status", "code"),
        [
            ("busy", 409, "chair_busy"),
            ("broken", 409, "chair_out_of_service"),
            ("count", 400, "students_count"),
            ("seated", 409, "student_already_seated"),
            ("not_student", 400, "not_a_student"),
        ],
    )
    def test_seat_errors(self, world, sup, case, status, code):
        a, b = world.chairs
        _seat(sup, a, world.students[0])
        response = {
            "busy": lambda: _seat(sup, a, world.students[1]),
            "broken": lambda: _seat(sup, world.broken, world.students[1]),
            "count": lambda: _seat(sup, b, *world.students),
            "seated": lambda: _seat(sup, b, world.students[0]),
            "not_student": lambda: _seat(sup, b, world.manager),
        }[case]()

        assert (response.status_code, response.json()["code"]) == (status, code)

    def test_seat_outside_a_session(self, world, sup, at_damascus):
        at_damascus(BETWEEN_SESSIONS)

        response = _seat(sup, world.chairs[0], world.students[0])

        assert (response.status_code, response.json()["code"]) == (400, "no_session_now")

    def test_free_a_free_chair(self, world, sup):
        response = sup.post(f"/api/v1/chairs/{world.chairs[0].pk}/free/")

        assert (response.status_code, response.json()["code"]) == (409, "chair_not_busy")

    def test_seatable_students(self, world, sup):
        _seat(sup, world.chairs[0], world.students[1])

        listed = sup.get(f"/api/v1/clinics/{world.clinic.pk}/seatable-students/").json()
        assert {s["id"] for s in listed} == {s.pk for s in world.students[:3]}
        seated = next(s for s in listed if s["id"] == world.students[1].pk)
        assert seated["chair_id"] == world.chairs[0].pk
        assert seated["students_per_chair"] == world.course.students_per_chair == 2

        searched = sup.get(
            f"/api/v1/clinics/{world.clinic.pk}/seatable-students/", {"q": "202104"}
        ).json()
        assert [(s["id"], s["in_clinic_course"], s["students_per_chair"]) for s in searched] == [
            (world.students[3].pk, False, None)
        ]

    def test_other_clinics_are_not_found(self, world, sup):
        other = world.other_clinic.pk
        assert sup.get(f"/api/v1/clinics/{other}/chairs/now/").status_code == 404
        assert sup.get(f"/api/v1/clinics/{other}/seatable-students/").status_code == 404
        assert _seat(sup, world.other_chair, world.students[0]).status_code == 404
        assert sup.post(f"/api/v1/chairs/{world.other_chair.pk}/free/").status_code == 404

    def test_arabic_error_message(self, world, api_as, at_damascus):
        at_damascus(IN_MORNING)
        client = api_as(world.supervisor, language="ar")

        response = client.post(f"/api/v1/chairs/{world.chairs[0].pk}/free/")

        assert response.json()["message"] != "Nobody is seated at this chair."


@pytest.mark.django_db
@pytest.mark.parametrize("who", ["students", "manager", "admin"])
def test_other_roles_are_refused(world, api_as, at_damascus, who):
    at_damascus(IN_MORNING)
    user = world.students[0] if who == "students" else getattr(world, who)
    client = api_as(user)
    clinic, chair = world.clinic.pk, world.chairs[0].pk

    for response in (
        client.get(f"/api/v1/clinics/{clinic}/chairs/now/"),
        client.get(f"/api/v1/clinics/{clinic}/seatable-students/"),
        client.post(f"/api/v1/chairs/{chair}/seat/", {"student_ids": [1]}, format="json"),
        client.post(f"/api/v1/chairs/{chair}/free/"),
    ):
        assert response.status_code == 403
