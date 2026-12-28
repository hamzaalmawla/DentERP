"""Notifications use cases with in-memory fakes of their ports (SYS-03, ST-14, SV-14, US-24)."""

import logging
from datetime import UTC, datetime

import pytest

from apps.core.application.dtos import Actor, NotificationTarget
from apps.core.testing import FakeUnitOfWork, FixedClock
from apps.notifications.application.dtos import PushOutcome
from apps.notifications.application.facade import NotificationsFacadeService
from apps.notifications.application.queries import NotificationQueries
from apps.notifications.application.services import (
    MarkRead,
    MarkReadCommand,
    SendNotification,
    SendPush,
)
from apps.notifications.domain.notification import isolate_file_numbers
from apps.notifications.testing import (
    FakeDeviceTokens,
    FakePushQueue,
    FakePushSender,
    FakeTranslator,
    InMemoryNotificationRepository,
)

SARA, OMAR, HIBA = 1, 2, 3
APPROVED_AR = "وافق المشرف على المرحلة «%(step_name)s»."
TRANSLATIONS = {
    ("Step approved", "ar"): "تمت الموافقة على المرحلة",
    ("Your supervisor approved the step “%(step_name)s”.", "ar"): APPROVED_AR,
}


class Fakes:
    def __init__(self) -> None:
        self.notifications = InMemoryNotificationRepository()
        self.devices = FakeDeviceTokens()
        self.translator = FakeTranslator(TRANSLATIONS)
        self.queue = FakePushQueue()
        self.sender = FakePushSender()
        self.uow = FakeUnitOfWork()
        self.clock = FixedClock(datetime(2026, 12, 5, 10, 0, tzinfo=UTC))

    def send(self) -> SendNotification:
        return SendNotification(
            self.notifications, self.devices, self.translator, self.queue, self.uow
        )

    def push(self) -> SendPush:
        return SendPush(self.notifications, self.devices, self.devices, self.sender)

    def mark(self) -> MarkRead:
        return MarkRead(self.notifications, self.clock, self.uow)

    def queries(self) -> NotificationQueries:
        return NotificationQueries(self.notifications)

    def notify(self, recipients, type="step_approved", params=None, target=None):
        return self.send().execute(
            recipients,
            type,
            f"notifications.{type}.title",
            f"notifications.{type}.body",
            params if params is not None else {"step_name_ar": "الحفر", "step_name_en": "Access"},
            target or NotificationTarget("case", 7),
        )


@pytest.fixture
def fakes() -> Fakes:
    return Fakes()


def actor(user_id: int) -> Actor:
    return Actor(user_id, "student")


class TestSendNotification:
    def test_a_row_per_recipient_in_the_recipients_language(self, fakes):
        fakes.devices.add(SARA, "sara-phone", language="en")
        fakes.devices.add(OMAR, "omar-phone", language="ar")

        ids = fakes.notify([SARA, OMAR, SARA])

        by_user = {n.recipient_id: n for n in (fakes.notifications.get(pk) for pk in ids)}
        assert set(by_user) == {SARA, OMAR}
        assert (by_user[SARA].title, by_user[SARA].body) == (
            "Step approved",
            "Your supervisor approved the step “Access”.",
        )
        assert (by_user[OMAR].title, by_user[OMAR].body) == (
            "تمت الموافقة على المرحلة",
            "وافق المشرف على المرحلة «الحفر».",
        )
        assert by_user[SARA].target == NotificationTarget("case", 7)
        assert by_user[SARA].type == "step_approved"
        assert by_user[SARA].read_at is None

    def test_a_user_without_a_phone_reads_arabic(self, fakes):
        [pk] = fakes.notify([HIBA])

        assert fakes.notifications.get(pk).title == "تمت الموافقة على المرحلة"

    def test_the_push_is_queued_only_after_the_rows_are_committed(self, fakes):
        ids = fakes.notify([SARA, OMAR])

        assert fakes.uow.commits == 1
        assert fakes.queue.queued == ids

    def test_no_recipients_stores_nothing(self, fakes):
        assert fakes.notify([]) == []
        assert fakes.notifications.rows == {}
        assert fakes.queue.queued == []

    def test_an_unknown_type_is_stored_with_its_type_as_title(self, fakes, caplog):
        with caplog.at_level(logging.WARNING):
            [pk] = fakes.notify([SARA], type="something_new", params={})

        assert fakes.notifications.get(pk).title == "something_new"
        assert "something_new" in caplog.text

    def test_a_missing_placeholder_is_left_empty(self, fakes):
        [pk] = fakes.notify([SARA], type="step_returned", params={})

        assert fakes.notifications.get(pk).body == "Your supervisor returned the step “”:"


class TestIsolateFileNumbers:
    def test_nfr08_every_file_number_is_isolated(self):
        assert (
            isolate_file_numbers("الملف 2026-000013، 2027-1000001")
            == "الملف \u20682026-000013\u2069، \u20682027-1000001\u2069"
        )

    @pytest.mark.parametrize(
        "text", ["", "وافق مشرفك على الخطوة.", "2026-2027", "2026-12-28", "12026-000013"]
    )
    def test_nfr08_other_texts_are_unchanged(self, text):
        assert isolate_file_numbers(text) == text


class TestSendPush:
    def test_the_push_goes_to_every_phone_of_the_recipient(self, fakes):
        fakes.devices.add(SARA, "old-phone")
        fakes.devices.add(SARA, "new-phone")
        [pk] = fakes.notify([SARA])

        assert fakes.push().execute(pk) == PushOutcome.SENT

        [(tokens, title, _body, data)] = fakes.sender.sent
        assert tokens == ("new-phone", "old-phone")
        assert title == "تمت الموافقة على المرحلة"
        assert data == {"notification_id": str(pk), "type": "step_approved", "target": "case:7"}

    def test_nfr08_the_push_isolates_a_file_number_and_the_row_keeps_it_plain(self, fakes):
        fakes.devices.add(SARA, "phone-1", "en")
        [pk] = fakes.notify(
            [SARA],
            type="patient_transferred_away",
            params={"file_no": "2026-000013", "reason": "travel"},
        )

        fakes.push().execute(pk)

        plain = "Patient 2026-000013 was transferred to another student: travel"
        assert fakes.notifications.get(pk).body == plain
        [(_, _, body, _)] = fakes.sender.sent
        assert body == plain.replace("2026-000013", "\u20682026-000013\u2069")

    def test_a_push_failure_keeps_the_row(self, fakes, caplog):
        fakes.devices.add(SARA, "sara-phone")
        [pk] = fakes.notify([SARA])
        fakes.sender.fail = True

        with caplog.at_level(logging.WARNING):
            assert fakes.push().execute(pk) == PushOutcome.FAILED

        assert fakes.notifications.get(pk) is not None
        assert fakes.queries().unread_count(SARA) == 1
        assert "failed" in caplog.text
        assert fakes.devices.tokens_of(SARA) == ["sara-phone"]

    def test_dead_tokens_are_removed(self, fakes):
        fakes.devices.add(SARA, "gone")
        fakes.devices.add(SARA, "alive")
        fakes.sender.dead = {"gone"}
        [pk] = fakes.notify([SARA])

        assert fakes.push().execute(pk) == PushOutcome.SENT

        assert fakes.devices.forgotten == ["gone"]
        assert fakes.devices.tokens_of(SARA) == ["alive"]

    def test_push_is_skipped_without_credentials(self, fakes):
        fakes.sender = FakePushSender(enabled=False)
        fakes.devices.add(SARA, "sara-phone")
        [pk] = fakes.notify([SARA])

        assert fakes.push().execute(pk) == PushOutcome.SKIPPED

        assert fakes.sender.sent == []
        assert fakes.notifications.get(pk) is not None

    def test_a_user_without_a_phone_gets_no_push(self, fakes):
        [pk] = fakes.notify([SARA])

        assert fakes.push().execute(pk) == PushOutcome.NO_DEVICE
        assert fakes.sender.sent == []

    def test_a_missing_notification(self, fakes):
        assert fakes.push().execute(999) == PushOutcome.NOT_FOUND


class TestMarkRead:
    def test_by_ids(self, fakes):
        first, second = fakes.notify([SARA]), fakes.notify([SARA])

        marked = fakes.mark().execute(actor(SARA), MarkReadCommand(tuple(first)))

        assert marked == 1
        assert fakes.notifications.get(first[0]).read_at == fakes.clock.now()
        assert fakes.notifications.get(second[0]).read_at is None
        assert fakes.queries().unread_count(SARA) == 1

    def test_all(self, fakes):
        fakes.notify([SARA])
        fakes.notify([SARA])
        fakes.notify([OMAR])

        assert fakes.mark().execute(actor(SARA), MarkReadCommand()) == 2

        assert fakes.queries().unread_count(SARA) == 0
        assert fakes.queries().unread_count(OMAR) == 1

    def test_a_read_notification_is_not_marked_again(self, fakes):
        ids = fakes.notify([SARA])
        fakes.mark().execute(actor(SARA), MarkReadCommand())
        fakes.clock.advance(hours=1)

        assert fakes.mark().execute(actor(SARA), MarkReadCommand(tuple(ids))) == 0
        assert fakes.notifications.get(ids[0]).read_at == datetime(2026, 12, 5, 10, 0, tzinfo=UTC)

    def test_another_users_notifications_are_not_marked(self, fakes):
        omars = fakes.notify([OMAR])

        assert fakes.mark().execute(actor(SARA), MarkReadCommand(tuple(omars))) == 0

        assert fakes.notifications.get(omars[0]).read_at is None

    def test_no_ids_changes_nothing(self, fakes):
        fakes.notify([SARA])

        assert fakes.mark().execute(actor(SARA), MarkReadCommand(())) == 0
        assert fakes.uow.commits == 1  # only the notify


class TestQueries:
    def test_only_the_users_own_newest_first_with_the_unread_count(self, fakes):
        mine = [fakes.notify([SARA])[0] for _ in range(3)]
        fakes.notify([OMAR])
        fakes.mark().execute(actor(SARA), MarkReadCommand((mine[0],)))

        page = fakes.queries().page(actor(SARA), page=1, page_size=2)

        assert [n.id for n in page.items] == [mine[2], mine[1]]
        assert (page.count, page.unread_count) == (3, 2)
        second = fakes.queries().page(actor(SARA), page=2, page_size=2)
        assert [n.id for n in second.items] == [mine[0]]

    def test_the_page_size_is_kept_between_1_and_100(self, fakes):
        assert fakes.queries().page(actor(SARA), page=0, page_size=500).page_size == 100
        assert fakes.queries().page(actor(SARA), page=-3, page_size=0).page == 1


class TestFacade:
    def facade(self, fakes) -> NotificationsFacadeService:
        return NotificationsFacadeService(send=fakes.send(), queries=fakes.queries())

    def test_notify_is_the_notifier_port_and_unread_count_reads_the_badge(self, fakes):
        facade = self.facade(fakes)

        facade.notify(
            [SARA],
            "diagnosis_approved",
            "notifications.diagnosis_approved.title",
            "notifications.diagnosis_approved.body",
            {"diagnosis_id": 3},
            NotificationTarget("diagnosis", 3),
        )

        assert facade.unread_count(SARA) == 1
        assert facade.unread_count(OMAR) == 0

    def test_a_failure_is_logged_and_never_raised_to_the_caller(self, fakes, caplog):
        class Broken:
            def create(self, rows):
                raise RuntimeError("database down")

        fakes.notifications = Broken()

        with caplog.at_level(logging.ERROR):
            self.facade(fakes).notify([SARA], "step_approved", "t", "b")

        assert "step_approved" in caplog.text
