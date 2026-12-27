"""The distribution and attendance against PostgreSQL, the API with real JWT tokens and the
dashboard pages (P1.8)."""

import threading
from datetime import date

import pytest
from django.db import IntegrityError, connection, transaction
from django.utils import translation

from apps.core.application.dtos import Actor
from apps.core.domain.errors import DomainError
from apps.scheduling import container
from apps.scheduling.application.dtos import DistributionEntry
from apps.scheduling.application.services import SaveDistributionCommand, SeatStudentCommand
from apps.scheduling.infrastructure.repositories import OrmChairAssignmentRepository
from apps.scheduling.models import Attendance, ChairAssignment

from .conftest import IN_MORNING

TODAY = date(2026, 12, 1)
TOMORROW = date(2026, 12, 2)
PLANNER = "/dashboard/scheduling/chairassignment/planner/"
ATTENDANCE = "/dashboard/scheduling/chairassignment/attendance/"


def _sessions(world):
    from apps.setup.models import Session

    return list(Session.objects.filter(clinic=world.clinic).order_by("order"))


def _save(world, entries, *, actor=None, day=TODAY, slots=()):
    actor = actor or Actor(world.admin.pk, "super_admin")
    return container.save_distribution().execute(
        actor,
        SaveDistributionCommand(
            world.clinic.pk,
            world.course.pk,
            tuple(slots),
            tuple(DistributionEntry(day, s.pk, c.pk, st.pk) for s, c, st in entries),
        ),
    )


@pytest.fixture
def planned(world, at_damascus):
    """Morning of today: students 1 and 2 on chair A1, student 3 on chair A2."""
    at_damascus(IN_MORNING)
    morning, _late = _sessions(world)
    a1, a2 = world.chairs
    s1, s2, s3, _s4 = world.students
    _save(world, [(morning, a1, s1), (morning, a1, s2), (morning, a2, s3)])
    return {row.student_id: row for row in ChairAssignment.objects.all()}


@pytest.mark.django_db
class TestRepository:
    def test_replace_slot_keeps_moves_removes_and_adds(self, world, planned):
        repo = OrmChairAssignmentRepository()
        morning, _late = _sessions(world)
        _a1, a2 = world.chairs
        s1, s2, s3, _s4 = world.students
        kept_id = planned[s1.pk].pk
        version = repo.version()

        saved = repo.replace_slot(
            world.clinic.pk, world.course.pk, TODAY, morning.pk, [(a2.pk, s1.pk), (a2.pk, s3.pk)]
        )

        assert (saved.added, saved.removed, saved.kept) == (0, 1, 2)
        rows = repo.in_range(world.clinic.pk, TODAY, TODAY)
        assert {(r.chair_id, r.student_id) for r in rows} == {(a2.pk, s1.pk), (a2.pk, s3.pk)}
        assert kept_id in {r.id for r in rows}
        assert not ChairAssignment.all_objects.get(student=s2).is_active  # never deleted
        assert repo.version() != version

    def test_one_active_assignment_per_student_and_session(self, world, planned):
        morning, _late = _sessions(world)
        with pytest.raises(IntegrityError), transaction.atomic():
            ChairAssignment.objects.create(
                clinic=world.clinic,
                chair=world.chairs[1],
                date=TODAY,
                session=morning,
                course=world.course,
                student=world.students[0],
            )

    def test_replace_slot_turns_the_unique_index_into_student_twice(self, world, planned):
        morning, _late = _sessions(world)
        other_course = type(world.course).objects.create(
            code="PERIO",
            name_ar="لثة",
            name_en="Perio",
            type="clinical",
            department=world.course.department,
            term=world.course.term,
            students_per_chair=1,
        )
        with pytest.raises(DomainError) as excinfo, transaction.atomic():
            OrmChairAssignmentRepository().replace_slot(
                world.clinic.pk,
                other_course.pk,
                TODAY,
                morning.pk,
                [(world.chairs[1].pk, world.students[0].pk)],
            )
        assert excinfo.value.code == "student_twice"

    def test_mark_stores_one_attendance_row_per_assignment(self, world, planned):
        repo = OrmChairAssignmentRepository()
        pk = planned[world.students[0].pk].pk

        repo.mark(pk, True, by_user_id=world.supervisor.pk, at=IN_MORNING)
        marked = repo.mark(pk, False, by_user_id=world.supervisor.pk, at=IN_MORNING)

        assert marked.present is False
        assert Attendance.objects.filter(chair_assignment_id=pk).count() == 1
        assert repo.get(pk).present is False

    def test_reads(self, world, planned):
        repo = OrmChairAssignmentRepository()
        s1 = world.students[0]
        a1 = world.chairs[0]

        assert [r.student_id for r in repo.of_students([s1.pk], TODAY, TOMORROW)] == [s1.pk]
        assert {r.student_id for r in repo.for_chair(a1.pk, TODAY)} == {
            s1.pk,
            world.students[1].pk,
        }
        assert len(repo.in_clinics_on([world.clinic.pk], TODAY)) == 3
        assert repo.for_chair(a1.pk, TOMORROW) == []


@pytest.mark.django_db
class TestServicesWithTheDatabase:
    def test_suggest_then_save_fills_in_service_chairs_only(self, world, at_damascus):
        from apps.scheduling.application.services import SuggestDistributionCommand

        at_damascus(IN_MORNING)
        admin = Actor(world.admin.pk, "super_admin")
        suggestion = container.suggest_distribution().execute(
            admin, SuggestDistributionCommand(world.clinic.pk, world.course.pk, TODAY, TOMORROW)
        )
        assert world.broken.pk not in {e.chair_id for e in suggestion}
        assert {e.student_id for e in suggestion} == {s.pk for s in world.students[:3]}

        saved = container.save_distribution().execute(
            admin,
            SaveDistributionCommand(world.clinic.pk, world.course.pk, (), tuple(suggestion)),
        )

        assert saved.added == len(suggestion) == ChairAssignment.objects.count()
        assert len(container.facade().assignments_on(world.clinic.pk, TOMORROW)) > 0

    def test_seating_a_planned_student_marks_them_present(self, world, planned):
        from apps.scheduling.application.services import SeatStudentCommand

        container.seat_student().execute(
            Actor(world.supervisor.pk, "supervisor"),
            SeatStudentCommand(world.chairs[0].pk, [world.students[0].pk]),
        )

        attendance = Attendance.objects.get(chair_assignment=planned[world.students[0].pk])
        assert (attendance.present, attendance.marked_by_id) == (True, world.supervisor.pk)

    def test_board_reserved_and_etag(self, world, planned, dashboard_as):
        client = dashboard_as(world.dean)
        data = client.get("/dashboard/live-chairs/data/")
        clinic = next(c for c in data.json()["clinics"] if c["id"] == world.clinic.pk)
        assert clinic["counts"]["reserved"] == 2
        etag = data["ETag"]

        morning, _late = _sessions(world)
        _save(world, [(morning, world.chairs[0], world.students[0])], day=TOMORROW)

        assert (
            client.get("/dashboard/live-chairs/data/", HTTP_IF_NONE_MATCH=etag).status_code == 200
        )


@pytest.fixture
def sup(world, api_as, planned):
    return api_as(world.supervisor)


@pytest.mark.django_db
class TestAPI:
    def test_schedule_of_a_student(self, world, planned, api_as):
        client = api_as(world.students[0])

        response = client.get("/api/v1/schedule/")

        assert response.status_code == 200, response.json()
        body = response.json()
        assert [(e["day"], e["chair_display_name"], e["course_code"]) for e in body] == [
            ("2026-12-01", "A1", "ENDO")
        ]
        assert body[0]["student_id"] == world.students[0].pk
        assert api_as(world.students[3]).get("/api/v1/schedule/").json() == []

    def test_schedule_of_a_supervisor_and_bad_date(self, world, sup):
        assert len(sup.get("/api/v1/schedule/", {"date": "2026-12-01"}).json()) == 3
        assert sup.get("/api/v1/schedule/", {"date": "first"}).status_code == 400

    def test_clinic_today(self, world, sup):
        response = sup.get(f"/api/v1/clinics/{world.clinic.pk}/today/")

        assert response.status_code == 200, response.json()
        body = response.json()
        assert body["day"] == "2026-12-01"
        cells = {(c["session_id"], c["chair_id"]): c for c in body["cells"]}
        morning, _late = _sessions(world)
        assert [s["student_id"] for s in cells[(morning.pk, world.chairs[0].pk)]["students"]] == [
            world.students[0].pk,
            world.students[1].pk,
        ]
        assert [c["display_name"] for c in body["chairs"]] == ["A1", "A2", "3"]
        assert "patient" not in str(body)

    def test_attendance(self, world, sup, planned):
        marks = [
            {"assignment_id": planned[world.students[0].pk].pk, "present": True},
            {"assignment_id": planned[world.students[1].pk].pk, "present": False},
        ]

        response = sup.post("/api/v1/attendance/", {"marks": marks}, format="json")

        assert response.status_code == 200, response.json()
        assert [m["present"] for m in response.json()] == [True, False]
        assert Attendance.objects.count() == 2

    def test_attendance_outside_the_scope_is_404(self, world, planned, api_as):
        client = api_as(world.other_supervisor)
        marks = [{"assignment_id": planned[world.students[0].pk].pk, "present": True}]

        response = client.post("/api/v1/attendance/", {"marks": marks}, format="json")

        assert response.status_code == 404
        assert client.get(f"/api/v1/clinics/{world.clinic.pk}/today/").status_code == 404

    def test_move(self, world, sup, planned):
        pk = planned[world.students[2].pk].pk

        moved = sup.post(
            f"/api/v1/assignments/{pk}/move/", {"chair_id": world.chairs[0].pk}, format="json"
        )
        assert moved.status_code == 400, moved.json()
        assert moved.json()["code"] == "chair_full"

        broken = sup.post(
            f"/api/v1/assignments/{pk}/move/", {"chair_id": world.broken.pk}, format="json"
        )
        assert (broken.status_code, broken.json()["code"]) == (409, "chair_out_of_service")

        pk = planned[world.students[0].pk].pk
        ok = sup.post(
            f"/api/v1/assignments/{pk}/move/", {"chair_id": world.chairs[1].pk}, format="json"
        )
        assert ok.status_code == 200, ok.json()
        assert ok.json()["chair_id"] == world.chairs[1].pk

    @pytest.mark.parametrize("role", ["student", "manager"])
    def test_forbidden_roles(self, world, planned, api_as, role):
        user = world.students[0] if role == "student" else world.manager
        client = api_as(user)
        pk = planned[world.students[0].pk].pk

        assert client.get(f"/api/v1/clinics/{world.clinic.pk}/today/").status_code == 403
        assert (
            client.post(
                "/api/v1/attendance/",
                {"marks": [{"assignment_id": pk, "present": True}]},
                format="json",
            ).status_code
            == 403
        )
        assert (
            client.post(
                f"/api/v1/assignments/{pk}/move/", {"chair_id": world.chairs[1].pk}, format="json"
            ).status_code
            == 403
        )
        if role == "manager":
            assert client.get("/api/v1/schedule/").status_code == 403

    def test_schema_has_the_endpoints(self, client):
        schema = client.get("/api/v1/schema/", {"format": "json"}).json()
        for path in (
            "/api/v1/schedule/",
            "/api/v1/clinics/{id}/today/",
            "/api/v1/attendance/",
            "/api/v1/assignments/{id}/move/",
        ):
            assert path in schema["paths"], path


@pytest.mark.django_db
class TestDashboard:
    def test_planner_for_admin_dean_and_supervisor(self, world, planned, dashboard_as):
        for user in (world.admin, world.dean, world.supervisor):
            page = dashboard_as(user).get(PLANNER, {"clinic": world.clinic.pk})
            assert page.status_code == 200, user
            content = page.content.decode()
            assert "distribution-data" in content
            assert 'value="save"' in content

    def test_header_shows_the_page_name_not_the_model(self, world, planned, dashboard_as):
        client = dashboard_as(world.admin)
        for url, name in ((PLANNER, "Chair distribution"), (ATTENDANCE, "Attendance")):
            with translation.override("en"):
                content = client.get(url, HTTP_ACCEPT_LANGUAGE="en").content.decode()
            header = content.split('id="content-main"')[0]
            assert name in header
            assert "Chair assignments" not in header

    def test_planner_is_read_only_for_management(self, world, planned, dashboard_as):
        client = dashboard_as(world.manager)
        page = client.get(PLANNER)
        assert page.status_code == 200
        assert 'value="save"' not in page.content.decode()

        refused = client.post(PLANNER, {"action": "save", "entries": "[]", "slots": "[]"})
        assert ChairAssignment.objects.count() == 3
        assert refused.status_code == 200

    def test_planner_supervisor_sees_only_own_clinics(self, world, planned, dashboard_as):
        client = dashboard_as(world.other_supervisor)
        content = client.get(PLANNER, {"clinic": world.clinic.pk}).content.decode()
        assert f'value="{world.other_clinic.pk}" selected' in content
        assert f'value="{world.clinic.pk}"' not in content

    def test_planner_hidden_from_reception(self, world, make_user, dashboard_as):
        reception = make_user("desk", "reception")
        assert dashboard_as(reception).get(PLANNER).status_code == 404

    def test_planner_suggest_and_save(self, world, planned, dashboard_as):
        client = dashboard_as(world.supervisor)
        query = (
            f"?clinic={world.clinic.pk}&course={world.course.pk}&start=2026-12-02&end=2026-12-02"
        )

        suggested = client.post(PLANNER + query, {"action": "suggest"})
        assert suggested.status_code == 200
        assert ChairAssignment.objects.filter(date=TOMORROW).count() == 0  # not saved

        morning, _late = _sessions(world)
        entries = (
            f'[{{"day": "2026-12-02", "session_id": {morning.pk}, '
            f'"chair_id": {world.chairs[0].pk}, "student_id": {world.students[0].pk}}}]'
        )
        saved = client.post(PLANNER + query, {"action": "save", "entries": entries, "slots": "[]"})
        assert saved.status_code == 302
        assert ChairAssignment.objects.filter(date=TOMORROW).count() == 1

        bad = (
            f'[{{"day": "2026-12-02", "session_id": {morning.pk}, '
            f'"chair_id": {world.broken.pk}, "student_id": {world.students[0].pk}}}]'
        )
        refused = client.post(PLANNER + query, {"action": "save", "entries": bad, "slots": "[]"})
        assert refused.status_code == 200
        assert "BR-12" in refused.content.decode()

    def test_attendance_page(self, world, planned, dashboard_as):
        client = dashboard_as(world.supervisor)
        page = client.get(ATTENDANCE, {"clinic": world.clinic.pk, "date": "2026-12-01"})
        assert page.status_code == 200
        pk = planned[world.students[0].pk].pk
        assert f'name="mark-{pk}"' in page.content.decode()

        saved = client.post(
            f"{ATTENDANCE}?clinic={world.clinic.pk}&date=2026-12-01", {f"mark-{pk}": "1"}
        )

        assert saved.status_code == 302
        assert Attendance.objects.get(chair_assignment_id=pk).present is True

    def test_attendance_page_read_only_for_management_and_future(
        self, world, planned, dashboard_as
    ):
        pk = planned[world.students[0].pk].pk
        manager = dashboard_as(world.manager)
        assert f'name="mark-{pk}"' not in manager.get(ATTENDANCE).content.decode()
        assert manager.post(ATTENDANCE, {f"mark-{pk}": "1"}).status_code == 403
        future = dashboard_as(world.supervisor).get(ATTENDANCE, {"date": "2026-12-05"})
        assert future.status_code == 200

    def test_sidebar_has_the_scheduling_pages(self, world):
        from apps.accounts.dashboard.navigation import screens_for

        for role in ("dean", "super_admin", "management", "supervisor"):
            names = [s.url_name for _g, items in screens_for(role, None) for s in items]
            assert "admin:scheduling_distribution" in names
            assert "admin:scheduling_attendance" in names
        assert not [
            s
            for _g, items in screens_for("reception", None)
            for s in items
            if s.url_name == "admin:scheduling_distribution"
        ]


@pytest.mark.django_db(transaction=True)  # real commits, from two threads
def test_two_clinics_planning_one_student_at_the_same_moment_one_wins(world, at_damascus):
    from apps.academics.models import CourseClinic
    from apps.setup.models import Session

    at_damascus(IN_MORNING)
    CourseClinic.objects.create(course=world.course, clinic=world.other_clinic)
    student = world.students[0]
    actor = Actor(world.admin.pk, "super_admin")
    barrier = threading.Barrier(2)
    saved, errors = [], []

    def plan(clinic, chair):
        try:
            session = Session.objects.filter(clinic=clinic).order_by("order").first()
            entry = DistributionEntry(TODAY, session.pk, chair.pk, student.pk)
            command = SaveDistributionCommand(clinic.pk, world.course.pk, (), (entry,))
            barrier.wait()
            saved.append(container.save_distribution().execute(actor, command))
        except DomainError as error:
            errors.append(error.code)
        finally:
            connection.close()

    places = [(world.clinic, world.chairs[0]), (world.other_clinic, world.other_chair)]
    threads = [threading.Thread(target=plan, args=place) for place in places]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()

    assert (len(saved), errors) == (1, ["student_twice"])
    assert ChairAssignment.objects.filter(student=student, date=TODAY).count() == 1


def test_a_blocking_ticket_tells_the_planned_students_and_the_supervisor(
    world, planned, django_capture_on_commit_callbacks
):
    """Gap G10, through the real services: the ticket, the chair's status, the notifications."""
    from apps.maintenance import container as maintenance
    from apps.maintenance.application.services import OpenTicketCommand
    from apps.notifications.models import Notification
    from apps.setup.models import FaultCategory

    fault = FaultCategory.objects.create(name_ar="عطل", name_en="Broken", blocks_chair=True)
    s1, s2, _s3, _s4 = world.students
    command = OpenTicketCommand(world.chairs[0].pk, fault.pk, "تسرب ماء")

    with django_capture_on_commit_callbacks(execute=True):
        maintenance.open_ticket().execute(Actor(world.supervisor.pk, "supervisor"), command)
    assert set(
        Notification.objects.filter(type__startswith="chair_out").values_list(
            "recipient_id", "type"
        )
    ) == {(s1.pk, "chair_out_student"), (s2.pk, "chair_out_student")}

    other = OpenTicketCommand(world.chairs[1].pk, fault.pk, "تسرب ماء")
    with django_capture_on_commit_callbacks(execute=True):
        maintenance.open_ticket().execute(Actor(world.admin.pk, "super_admin"), other)
    told = Notification.objects.get(recipient=world.supervisor, type="chair_out_supervisor")
    assert "A2" in told.body
    assert told.body.endswith("1")


@pytest.mark.django_db(transaction=True)  # real commits: what runs after them has no transaction
def test_a_broken_chair_with_a_seated_student_is_told_about_after_a_real_commit(world, at_damascus):
    from apps.notifications.models import Notification
    from apps.setup import container as setup
    from apps.setup.application.dtos import ChairStatus

    at_damascus(IN_MORNING)
    chair, student = world.chairs[0], world.students[0]
    container.seat_student().execute(
        Actor(world.supervisor.pk, "supervisor"), SeatStudentCommand(chair.pk, (student.pk,))
    )

    setup.facade().set_chair_status(
        chair.pk, ChairStatus.OUT_OF_SERVICE, reason="عطل", by_user_id=world.admin.pk
    )

    told = Notification.objects.filter(type__startswith="chair_out")
    assert set(told.values_list("recipient_id", "type")) == {
        (student.pk, "chair_out_student"),
        (world.supervisor.pk, "chair_out_supervisor"),
    }
