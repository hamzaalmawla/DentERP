"""The ORM adapters against PostgreSQL: the notification rows, the real ``notify`` path through
the container (accounts' device tokens, gettext, the Celery task) and the push sender choice."""

from datetime import timedelta

import pytest
from django.utils import timezone

from apps.accounts.models import DeviceToken
from apps.core.application.dtos import NotificationTarget
from apps.notifications import container
from apps.notifications.domain.notification import NewNotification
from apps.notifications.infrastructure.push import DisabledPushSender, FirebasePushSender
from apps.notifications.infrastructure.repositories import OrmNotificationRepository
from apps.notifications.models import Notification

pytestmark = pytest.mark.django_db


def _row(user, title="t", target=None):
    return NewNotification(user.pk, "step_approved", title, "b", target)


class TestOrmNotificationRepository:
    def test_create_get_and_list_newest_first(self, make_user):
        sara, omar = make_user("sara"), make_user("omar")
        repo = OrmNotificationRepository()

        first, second = repo.create(
            [_row(sara, "1", NotificationTarget("case", 9)), _row(sara, "2")]
        )
        repo.create([_row(omar)])

        stored = repo.get(first)
        assert (stored.recipient_id, stored.title, stored.target) == (
            sara.pk,
            "1",
            NotificationTarget("case", 9),
        )
        assert Notification.objects.get(pk=first).target == "case:9"
        assert [n.id for n in repo.of_user(sara.pk, offset=0, limit=10)] == [second, first]
        assert [n.id for n in repo.of_user(sara.pk, offset=1, limit=10)] == [first]
        assert (repo.count_of(sara.pk), repo.unread_count(sara.pk)) == (2, 2)
        assert repo.get(999_999) is None

    def test_mark_read_only_the_users_own_rows(self, make_user):
        sara, omar = make_user("sara"), make_user("omar")
        repo = OrmNotificationRepository()
        [mine] = repo.create([_row(sara)])
        [theirs] = repo.create([_row(omar)])
        now = timezone.now()

        assert repo.mark_read(sara.pk, [mine, theirs], now) == 1
        assert repo.mark_read(sara.pk, None, now) == 0  # already read

        assert repo.get(mine).read_at == now
        assert repo.get(theirs).read_at is None
        assert repo.mark_read(omar.pk, None, now) == 1
        assert repo.unread_count(omar.pk) == 0


class TestNotifyThroughTheContainer:
    def test_a_row_in_the_recipients_language_and_the_push_skipped(
        self, make_user, settings, django_capture_on_commit_callbacks
    ):
        settings.FIREBASE_CREDENTIALS_FILE = ""
        sara, omar = make_user("sara"), make_user("omar")
        now = timezone.now()
        DeviceToken.objects.create(
            user=sara, platform="ios", token="s", last_seen=now, language="en"
        )
        DeviceToken.objects.create(
            user=sara,
            platform="ios",
            token="old",
            last_seen=now - timedelta(days=9),
            language="ar",
        )

        with django_capture_on_commit_callbacks(execute=True) as pushes:
            container.facade().notify(
                [sara.pk, omar.pk],
                "diagnosis_approved",
                "notifications.diagnosis_approved.title",
                "notifications.diagnosis_approved.body",
                {"diagnosis_id": 4},
                NotificationTarget("diagnosis", 4),
            )

        rows = {n.recipient_id: n for n in Notification.objects.all()}
        assert rows[sara.pk].title == "Diagnosis approved"  # her newest phone is in English
        assert rows[omar.pk].title == "تمت الموافقة على التشخيص"  # no phone: Arabic
        assert rows[omar.pk].target == "diagnosis:4"
        assert container.facade().unread_count(sara.pk) == 1
        assert len(pushes) == 1  # the push task ran after the commit (eager), and skipped


class TestPushSenderChoice:
    def test_push_is_skipped_without_credentials(self, settings):
        settings.FIREBASE_CREDENTIALS_FILE = ""

        sender = container.push_sender()

        assert isinstance(sender, DisabledPushSender)
        assert sender.enabled is False

    def test_firebase_with_credentials(self, settings):
        settings.FIREBASE_CREDENTIALS_FILE = "/run/secrets/firebase.json"

        assert isinstance(container.push_sender(), FirebasePushSender)
