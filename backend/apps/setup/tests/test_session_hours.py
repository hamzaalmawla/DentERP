"""The sessions of one clinic, or of one clinic type, never overlap (DB-04, gap G7): the services
with in-memory fakes, then the dashboard and two saves at the same moment on PostgreSQL."""

import threading
from datetime import time

import pytest
from django.conf import settings
from django.db import connection

from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, DomainError
from apps.core.models import AuditLog
from apps.core.testing import FakeUnitOfWork, InMemoryAuditLogger
from apps.setup import container
from apps.setup.application.services import (
    SaveRecordCommand,
    SeedDefaults,
    SetRecordActiveCommand,
)
from apps.setup.domain.records import Table
from apps.setup.models import Clinic, Session

from .helpers import ADMIN, NOT_ADMINS, clinic, session


def hours(start: str, end: str, **values) -> dict:
    return session(start_time=time.fromisoformat(start), end_time=time.fromisoformat(end), **values)


def activate(fakes, record_id: int, active: bool = True, actor=ADMIN) -> None:
    fakes.set_record_active().execute(
        actor, SetRecordActiveCommand(Table.SESSION, record_id, active)
    )


def refused(call, *args, **values) -> DomainError:
    with pytest.raises(DomainError) as error:
        call(*args, **values)
    assert error.value.code == "session_overlap"
    return error.value


class TestSaving:
    @pytest.mark.parametrize(
        ("start", "end"),
        [
            ("10:00", "11:30"),  # the same hours
            ("10:30", "11:00"),  # inside
            ("09:00", "12:00"),  # around
            ("09:30", "10:01"),  # over its start
            ("11:29", "12:00"),  # over its end
        ],
    )
    def test_overlapping_hours_are_refused(self, fakes, start, end):
        fakes.save(Table.SESSION, **hours("10:00", "11:30"))
        audited = len(fakes.audit.entries)

        refused(fakes.save, Table.SESSION, **hours(start, end))

        assert len(fakes.store.active(Table.SESSION)) == 1
        assert len(fakes.audit.entries) == audited

    @pytest.mark.parametrize(("start", "end"), [("08:00", "10:00"), ("11:30", "13:00")])
    def test_hours_that_only_touch_are_allowed(self, fakes, start, end):
        fakes.save(Table.SESSION, **hours("10:00", "11:30"))

        fakes.save(Table.SESSION, **hours(start, end))

        assert len(fakes.store.active(Table.SESSION)) == 2

    def test_the_error_names_the_other_session_and_its_hours(self, fakes):
        fakes.save(Table.SESSION, **hours("09:00", "10:00", name_en="Second", name_ar="الثانية"))
        first = fakes.save(Table.SESSION, **hours("08:00", "09:00"))

        error = refused(fakes.save, Table.SESSION, **hours("08:30", "09:15"))

        assert error.details == {
            "field": "start_time",
            "session_id": first,  # the earliest, when there are several
            "name_ar": "الأولى",
            "name_en": "First",
            "start_time": "08:00",
            "end_time": "09:00",
            "wanted_start": "08:30",
            "wanted_end": "09:15",
        }

    def test_a_session_does_not_clash_with_itself(self, fakes):
        record_id = fakes.save(Table.SESSION, **hours("08:00", "09:30"))

        fakes.save(Table.SESSION, record_id, **hours("08:15", "09:45", name_en="Renamed"))

        stored = fakes.store.records.get(Table.SESSION, record_id).values
        assert (stored["start_time"], stored["name_en"]) == (time(8, 15), "Renamed")

    def test_a_change_into_another_session_is_refused(self, fakes):
        fakes.save(Table.SESSION, **hours("08:00", "09:30"))
        second = fakes.save(Table.SESSION, **hours("09:30", "11:00"))

        refused(fakes.save, Table.SESSION, second, **hours("09:00", "11:00"))

        assert fakes.store.records.get(Table.SESSION, second).values["start_time"] == time(9, 30)

    def test_a_deactivated_session_is_not_in_the_way(self, fakes):
        old = fakes.save(Table.SESSION, **hours("08:00", "09:30"))
        activate(fakes, old, False)

        fakes.save(Table.SESSION, **hours("08:30", "09:15"))

    def test_another_clinic_or_type_has_its_own_hours(self, fakes):
        one = fakes.save(Table.CLINIC, **clinic(number="1"))
        two = fakes.save(Table.CLINIC, **clinic(number="2"))
        # The clinic's own sessions replace those of its type, so the two never meet.
        for target in (
            {"clinic_type": "treatment"},
            {"clinic_type": "diagnosis"},
            {"clinic_type": None, "clinic_id": one},
            {"clinic_type": None, "clinic_id": two},
        ):
            fakes.save(Table.SESSION, **hours("08:00", "09:30", **target))
            refused(fakes.save, Table.SESSION, **hours("08:30", "09:15", **target))

    def test_moving_a_session_to_another_clinic_checks_its_new_clinic(self, fakes):
        own = fakes.save(Table.CLINIC, **clinic())
        fakes.save(Table.SESSION, **hours("08:00", "09:30", clinic_type=None, clinic_id=own))
        typed = fakes.save(Table.SESSION, **hours("08:00", "09:30"))

        refused(
            fakes.save,
            Table.SESSION,
            typed,
            **hours("08:00", "09:30", clinic_type=None, clinic_id=own),
        )

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
    def test_only_the_system_administrator(self, fakes, actor):
        fakes.save(Table.SESSION, **hours("08:00", "09:30"))

        with pytest.raises(AccessDeniedError):
            fakes.save_record().execute(
                actor, SaveRecordCommand(Table.SESSION, hours("08:30", "09:15"))
            )


class TestActivating:
    @pytest.fixture
    def old(self, fakes) -> int:
        """A deactivated session at 08:00 to 09:30."""
        record_id = fakes.save(Table.SESSION, **hours("08:00", "09:30"))
        activate(fakes, record_id, False)
        return record_id

    def test_an_overlapping_session_stays_deactivated(self, fakes, old):
        fakes.save(Table.SESSION, **hours("08:30", "09:15", name_en="New"))

        error = refused(activate, fakes, old)

        assert error.details["name_en"] == "New"
        assert not fakes.store.records.is_active(Table.SESSION, old)
        assert fakes.audit.actions()[-1] == "create"

    def test_free_hours_are_allowed(self, fakes, old):
        fakes.save(Table.SESSION, **hours("09:30", "11:00"))

        activate(fakes, old)

        assert fakes.store.records.is_active(Table.SESSION, old)

    def test_deactivating_is_always_allowed(self, fakes, old):
        """Overlapping sessions saved before this rule can be put right."""
        new = fakes.save(Table.SESSION, **hours("08:30", "09:15"))
        fakes.store.records.set_active(Table.SESSION, old, True)

        activate(fakes, new, False)

        assert not fakes.store.records.is_active(Table.SESSION, new)

    def test_only_the_system_administrator(self, fakes, old):
        with pytest.raises(AccessDeniedError):
            activate(fakes, old, actor=NOT_ADMINS[0])


class TestSeed:
    def test_a_default_session_whose_hours_are_taken_is_left_out(self, fakes):
        """The administrator renumbered a default session: loading the defaults again neither
        fails nor adds the same hours a second time."""
        rows = [
            {**session(), "start_time": "08:00", "end_time": "09:30", "order": 1},
            {**session(), "start_time": "09:30", "end_time": "11:00", "order": 2},
        ]

        class Source:
            def load(self):
                return {"session": rows}

        s = fakes.store
        seed = SeedDefaults(
            s.records,
            s.terms,
            s.settings,
            Source(),
            InMemoryAuditLogger(),
            FakeUnitOfWork(),
            clinics=s.clinics,
            chairs=s.chairs,
        )
        assert seed.execute().created["session"] == 2
        first = s.records.find(Table.SESSION, {"order": 1})
        fakes.save(Table.SESSION, first, **hours("08:00", "09:30", order=7))

        report = seed.execute()

        assert report.created.get("session", 0) == 0
        assert report.existing["session"] == 2
        assert len(s.active(Table.SESSION)) == 2


# --- The dashboard, on PostgreSQL ----------------------------------------------------------


def form_data(start: str, end: str, **values) -> dict:
    return {
        "clinic": "",
        "clinic_type": "treatment",
        "name_ar": "الثانية",
        "name_en": "Second",
        "start_time": start,
        "end_time": end,
        "order": 2,
        "_save": "1",
        **values,
    }


@pytest.mark.django_db
class TestDashboard:
    @pytest.fixture
    def first(self) -> Session:
        return Session.objects.create(**hours("08:00", "09:30"))

    @pytest.mark.parametrize(
        ("language", "message"),
        [
            (
                "en",
                "The hours 08:30 to 09:15 overlap the session “First”, from 08:00 to 09:30.",
            ),
            ("ar", "الوقت من 08:30 إلى 09:15 يتداخل مع «الأولى»، من 08:00 إلى 09:30."),
        ],
    )
    def test_the_message_is_shown_on_the_start_time(self, dashboard, first, language, message):
        client = dashboard("super_admin")
        client.cookies[settings.LANGUAGE_COOKIE_NAME] = language

        response = client.post("/dashboard/setup/session/add/", form_data("08:30", "09:15"))

        assert response.status_code == 200
        assert response.context["adminform"].form.errors == {"start_time": [message]}
        assert message in response.content.decode()
        assert list(Session.all_objects.all()) == [first]
        assert not AuditLog.objects.filter(model="setup.Session").exists()

    def test_changing_the_hours_of_a_session(self, dashboard, first):
        client = dashboard("super_admin")
        second = Session.objects.create(**hours("09:30", "11:00", order=2))
        url = f"/dashboard/setup/session/{second.pk}/change/"

        assert client.post(url, form_data("09:00", "11:00")).status_code == 200
        second.refresh_from_db()
        assert second.start_time == time(9, 30)

        assert client.post(url, form_data("09:45", "11:00")).status_code == 302
        second.refresh_from_db()
        assert second.start_time == time(9, 45)

    def test_a_session_of_one_clinic_beside_one_of_its_type(self, dashboard, first):
        client = dashboard("super_admin")
        own = Clinic.objects.create(**clinic())
        data = form_data("08:30", "09:15", clinic=own.pk, clinic_type="")

        assert client.post("/dashboard/setup/session/add/", data).status_code == 302
        assert client.post("/dashboard/setup/session/add/", data).status_code == 200
        assert Session.objects.filter(clinic=own).count() == 1

    def test_the_activate_action_says_why_a_session_stays_deactivated(self, dashboard, first):
        old = Session.objects.create(**hours("08:30", "09:15"), is_active=False)

        page = dashboard("super_admin").post(
            "/dashboard/setup/session/?is_active__exact=0",
            {"action": "activate_selected", "_selected_action": [old.pk]},
            follow=True,
        )

        assert any("overlap the session “First”" in str(m) for m in page.context["messages"])
        old.refresh_from_db()
        assert old.is_active is False


@pytest.mark.django_db(transaction=True)  # real commits, from two threads
@pytest.mark.parametrize("activating", [False, True], ids=["two new", "new and activated"])
def test_two_overlapping_sessions_at_the_same_moment_one_is_saved(make_user, activating):
    actor = Actor(make_user("admin").pk, "super_admin")
    old = Session.objects.create(**hours("08:00", "09:30"), is_active=False)
    barrier = threading.Barrier(2)
    saved, errors = [], []

    def create(start, end):
        command = SaveRecordCommand(Table.SESSION, hours(start, end))
        return container.save_record().execute(actor, command)

    def activate_old():
        command = SetRecordActiveCommand(Table.SESSION, old.pk, True)
        return container.set_record_active().execute(actor, command)

    def run(call, *args):
        try:
            barrier.wait()
            saved.append(call(*args))
        except DomainError as error:
            errors.append(error.code)
        finally:
            connection.close()

    other = (activate_old,) if activating else (create, "08:00", "09:30")
    threads = [threading.Thread(target=run, args=a) for a in (other, (create, "08:30", "09:15"))]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()

    assert (len(saved), errors) == (1, ["session_overlap"])
    assert Session.objects.count() == 1
