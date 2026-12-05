"""Celery tasks of the notifications module (driving adapters: each calls one service)."""

from celery import shared_task

from apps.notifications import container


@shared_task(name="notifications.send_push", ignore_result=True)
def send_push(notification_id: int) -> str:
    """The push of one stored notification. A failure is logged and the row stays (SYS-03);
    it is not retried: the user still sees the notification in the app's list."""
    return container.send_push().execute(notification_id).value
