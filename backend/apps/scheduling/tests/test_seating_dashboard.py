"""Chairs now on the dashboard: a supervisor seats students and frees a chair (DB-21, SV-15,
BR-15)."""

import pytest
from django.urls import reverse

from apps.accounts.dashboard.navigation import screens_for
from apps.core.application.dtos import Actor
from apps.scheduling import container
from apps.scheduling.application.services import SeatStudentCommand
from apps.scheduling.domain.seating import limit_passed
from apps.scheduling.models import ChairOccupancy

from .conftest import BETWEEN_SESSIONS, ENDO, IN_MORNING, OUTSIDER, S1, S2, S3, SUPERVISOR

NOW = "/dashboard/scheduling/chairassignment/now/"


@pytest.mark.parametrize(
    ("per_chair", "expected"),
    [((), None), ((None, None), None), ((2, 2), None), ((3, 1), 1), ((None, 1), 1), ((2,), None)],
)
def test_the_smallest_number_counts_when_more_are_chosen(per_chair, expected):
    assert limit_passed(per_chair) == expected


def test_warnings_name_the_students_without_a_course_here(fakes):
    query = fakes.seatable()

    assert not query.warnings(SUPERVISOR, ENDO, (S1,)).any
    found = query.warnings(SUPERVISOR, ENDO, (S1, OUTSIDER))
    assert [user.id for user in found.not_enrolled] == [OUTSIDER]


def test_a_chosen_student_stays_in_the_list_whatever_is_searched(fakes):
    name = fakes.accounts.get_user(S3).full_name_ar

    found = fakes.seatable().seatable(SUPERVISOR, ENDO, name, keep=(S2,))

    assert [s.id for s in found] == [S2, S3]


def _seat(chair) -> str:
    return reverse("admin:scheduling_seat", args=[chair.pk])


def _free(chair) -> str:
    return reverse("admin:scheduling_free", args=[chair.pk])


@pytest.mark.django_db
class TestChairsNow:
    def test_the_list_leads_to_seating_and_freeing(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        client = dashboard_as(world.supervisor)
        first = world.chairs[0]
        page = client.get(NOW).content.decode()
        assert _seat(first) in page
        assert _seat(world.broken) not in page

        response = client.post(_seat(first), {"action": "seat", "students": [world.students[0].pk]})

        assert response.status_code == 302
        occupancy = ChairOccupancy.objects.get(freed_at=None)
        assert occupancy.chair_id == first.pk
        page = client.get(NOW).content.decode()
        assert _seat(first) not in page
        assert _free(first) in page
        assert "202101" in page

        assert client.post(_free(first)).status_code == 302
        occupancy.refresh_from_db()
        assert occupancy.freed_at is not None

    def test_a_warning_comes_once_before_seating(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        client = dashboard_as(world.supervisor)
        outsider = world.students[3]
        chosen = {"action": "seat", "students": [world.students[0].pk, outsider.pk]}

        response = client.post(_seat(world.chairs[0]), chosen)

        assert response.status_code == 200
        assert "is not enrolled in a course of this clinic" in response.content.decode()
        assert not ChairOccupancy.objects.exists()
        warned = response.context["warned"]
        assert client.post(_seat(world.chairs[0]), {**chosen, "warned": warned}).status_code == 302
        assert ChairOccupancy.objects.count() == 1

    def test_another_choice_is_warned_about_again(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        client = dashboard_as(world.supervisor)
        everyone = [s.pk for s in world.students[:3]]

        response = client.post(
            _seat(world.chairs[0]), {"action": "seat", "students": everyone, "warned": "1"}
        )

        assert response.status_code == 200
        assert "allows at a chair: 2." in response.content.decode()
        assert not ChairOccupancy.objects.exists()

    def test_search_keeps_the_chosen(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        first, other = world.students[0], world.students[3]

        response = dashboard_as(world.supervisor).post(
            _seat(world.chairs[0]),
            {"action": "search", "q": other.university_id, "students": [first.pk]},
        )

        assert [s.id for s in response.context["students"]] == [first.pk, other.pk]
        assert response.context["chosen"] == (first.pk,)
        assert not ChairOccupancy.objects.exists()

    def test_the_services_refusal_is_shown(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        client = dashboard_as(world.supervisor)
        assert client.post(_seat(world.chairs[0]), {"action": "seat"}).context["error"]
        student = world.students[0].pk
        container.seat_student().execute(
            Actor(world.supervisor.pk, "supervisor"),
            SeatStudentCommand(world.chairs[0].pk, (student,)),
        )

        response = client.post(_seat(world.chairs[1]), {"action": "seat", "students": [student]})

        assert response.status_code == 200
        assert response.context["error"]
        assert ChairOccupancy.objects.count() == 1

    def test_no_session_no_seating(self, world, dashboard_as, at_damascus):
        at_damascus(BETWEEN_SESSIONS)
        client = dashboard_as(world.supervisor)

        page = client.get(NOW).content.decode()

        assert "No session is running now" in page
        assert _seat(world.chairs[0]) not in page

    def test_only_the_clinics_supervisor(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        chair = world.chairs[0]
        for user in (world.other_supervisor, world.dean, world.admin, world.manager):
            client = dashboard_as(user)
            assert client.get(_seat(chair)).status_code == 404
            assert client.post(_free(chair)).status_code == 404
        assert dashboard_as(world.dean).get(NOW).status_code == 404
        assert dashboard_as(world.supervisor).get(_free(chair)).status_code == 405

    @pytest.mark.parametrize("role", ["supervisor", "dean", "super_admin", "management"])
    def test_only_supervisors_see_it_in_the_sidebar(self, world, role):
        names = [i.url_name for _g, items in screens_for(role, world.dean.pk) for i in items]

        assert ("admin:scheduling_chairs_now" in names) == (role == "supervisor")

    def test_in_arabic(self, world, dashboard_as, at_damascus):
        at_damascus(IN_MORNING)
        client = dashboard_as(world.supervisor, "ar")

        assert "إجلاس طلاب" in client.get(NOW).content.decode()
        page = client.get(_seat(world.chairs[0])).content.decode()
        assert "الاسم أو الرقم الجامعي" in page
