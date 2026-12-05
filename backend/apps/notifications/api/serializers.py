"""Notifications API bodies (design section 7)."""

from django.utils.translation import gettext_lazy as _
from rest_framework import serializers

from apps.core.api.serializers import UTCDateTimeField

MAX_IDS = 500


class NotificationTargetSerializer(serializers.Serializer):
    kind = serializers.CharField(help_text="What to open: diagnosis, case, referral, patient …")
    object_id = serializers.IntegerField()


class NotificationSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    type = serializers.CharField(help_text="The event, e.g. step_returned (SYS-03).")
    title = serializers.CharField(help_text="In the user's language when it was sent.")
    body = serializers.CharField()
    target = NotificationTargetSerializer(
        allow_null=True, help_text="What tapping the notification opens (ST-14)."
    )
    created_at = UTCDateTimeField()
    read_at = UTCDateTimeField(allow_null=True)


class NotificationPageSerializer(serializers.Serializer):
    count = serializers.IntegerField()
    next = serializers.CharField(allow_null=True)
    previous = serializers.CharField(allow_null=True)
    unread_count = serializers.IntegerField(help_text="The badge on the home screen (US-24).")
    results = NotificationSerializer(many=True)


class MarkReadRequestSerializer(serializers.Serializer):
    ids = serializers.ListField(
        child=serializers.IntegerField(min_value=1),
        required=False,
        max_length=MAX_IDS,
        help_text="The notifications to mark read; other users' ids are ignored.",
    )
    all = serializers.BooleanField(required=False, help_text="Mark every notification read.")

    def validate(self, attrs):
        if bool(attrs.get("all")) == ("ids" in attrs):
            raise serializers.ValidationError(_("Send either the ids or all, not both."))
        return attrs


class MarkReadResponseSerializer(serializers.Serializer):
    marked = serializers.IntegerField(help_text="How many notifications became read.")
    unread_count = serializers.IntegerField()
