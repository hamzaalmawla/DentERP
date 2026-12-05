"""Notifications persistence (design section 6), part of the persistence adapter:
services never import this file."""

from django.conf import settings
from django.db import models
from django.utils.translation import gettext_lazy as _

from apps.core.models import BaseModel
from apps.notifications.domain.notification import MAX_BODY_LENGTH, MAX_TITLE_LENGTH


class Notification(BaseModel):
    """One recipient's copy of an event (SYS-03), written in the recipient's language when it
    was sent. ``target`` is what the app opens when it is tapped, for example ``case:123``."""

    recipient = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        verbose_name=_("recipient"),
        on_delete=models.PROTECT,
        related_name="+",
    )
    type = models.CharField(_("type"), max_length=50)
    title = models.CharField(_("title"), max_length=MAX_TITLE_LENGTH)
    body = models.TextField(_("body"), max_length=MAX_BODY_LENGTH, blank=True)
    target = models.CharField(_("target"), max_length=100, blank=True)
    read_at = models.DateTimeField(_("read at"), null=True, blank=True)

    class Meta:
        verbose_name = _("notification")
        verbose_name_plural = _("notifications")
        indexes = [
            models.Index(fields=["recipient", "read_at"], name="notif_recipient_read_idx"),
            models.Index(fields=["recipient", "-created_at"], name="notif_recipient_new_idx"),
        ]

    def __str__(self) -> str:
        return self.title
