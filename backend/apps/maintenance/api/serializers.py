"""Maintenance API bodies (design section 7). Requests are turned into the services' commands;
responses serialize the module's DTOs. No body carries patient data."""

from rest_framework import serializers

from apps.core.api.serializers import UTCDateTimeField
from apps.maintenance.application.dtos import RoundKind, TicketStatus
from apps.maintenance.domain.workflow import NOTE_MAX

KINDS = [k.value for k in RoundKind]
STATUSES = [s.value for s in TicketStatus]
CHAIR_STATUSES = ["in_service", "out_of_service"]


def _media_ids():
    return serializers.ListField(
        child=serializers.IntegerField(min_value=1), required=False, default=list
    )


# --- Requests ------------------------------------------------------------------------------------


class FailedCheckSerializer(serializers.Serializer):
    chair_id = serializers.IntegerField(min_value=1)
    item_id = serializers.IntegerField(
        min_value=1,
        allow_null=True,
        required=False,
        default=None,
        help_text="The checklist item; null when the checklist is empty.",
    )
    note = serializers.CharField(allow_blank=True, max_length=NOTE_MAX)
    category_id = serializers.IntegerField(
        min_value=1, allow_null=True, required=False, default=None
    )
    media_ids = _media_ids()


class RoundCreateSerializer(serializers.Serializer):
    clinic_id = serializers.IntegerField(min_value=1)
    kind = serializers.ChoiceField(choices=KINDS)
    failed = FailedCheckSerializer(
        many=True,
        required=False,
        default=list,
        help_text="Only the failed checks; every other chair and item is OK. Empty: all OK.",
    )


class TicketCreateSerializer(serializers.Serializer):
    chair_id = serializers.IntegerField(min_value=1)
    category_id = serializers.IntegerField(
        min_value=1, allow_null=True, required=False, default=None
    )
    description = serializers.CharField(allow_blank=True, max_length=NOTE_MAX)
    media_ids = _media_ids()


class TicketExternalSerializer(serializers.Serializer):
    note = serializers.CharField(allow_blank=True, max_length=NOTE_MAX)


class TicketResolveSerializer(serializers.Serializer):
    resolution = serializers.CharField(allow_blank=True, max_length=NOTE_MAX)
    media_ids = _media_ids()


class ChairStatusSerializer(serializers.Serializer):
    status = serializers.ChoiceField(choices=CHAIR_STATUSES)
    reason = serializers.CharField(allow_blank=True, max_length=500)


# --- Responses -----------------------------------------------------------------------------------


class ChairCheckSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    chair_id = serializers.IntegerField()
    item_id = serializers.IntegerField(allow_null=True)
    ok = serializers.BooleanField()
    note = serializers.CharField(allow_blank=True)
    ticket_id = serializers.IntegerField(allow_null=True)


class RoundSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    day = serializers.DateField()
    kind = serializers.ChoiceField(choices=KINDS)
    by_id = serializers.IntegerField()
    submitted_at = UTCDateTimeField()
    late = serializers.BooleanField(help_text="Sent after the hours of this round.")
    failed_checks = serializers.IntegerField()
    checks = ChairCheckSerializer(many=True)
    ticket_ids = serializers.ListField(child=serializers.IntegerField())


class TicketSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    chair_id = serializers.IntegerField()
    category_id = serializers.IntegerField()
    blocks_chair = serializers.BooleanField()
    status = serializers.ChoiceField(choices=STATUSES)
    is_external = serializers.BooleanField()
    description = serializers.CharField(allow_blank=True)
    opened_by_id = serializers.IntegerField(allow_null=True)
    opened_at = UTCDateTimeField()
    round_id = serializers.IntegerField(allow_null=True)
    chair_check_id = serializers.IntegerField(allow_null=True)
    resolved_by_id = serializers.IntegerField(allow_null=True)
    resolution = serializers.CharField(allow_blank=True)
    resolved_at = UTCDateTimeField(allow_null=True)
    age_days = serializers.IntegerField(help_text="Whole days since it was opened, until resolved.")


class TicketEventSerializer(serializers.Serializer):
    from_status = serializers.ChoiceField(choices=STATUSES, allow_null=True)
    to_status = serializers.ChoiceField(choices=STATUSES)
    by_id = serializers.IntegerField(allow_null=True)
    note = serializers.CharField(allow_blank=True)
    at = UTCDateTimeField()


class TicketWithEventsSerializer(TicketSerializer):
    events = TicketEventSerializer(many=True)


class HistoryRoundSerializer(serializers.Serializer):
    round_id = serializers.IntegerField()
    day = serializers.DateField()
    kind = serializers.ChoiceField(choices=KINDS)
    by_id = serializers.IntegerField()
    submitted_at = UTCDateTimeField()
    late = serializers.BooleanField(help_text="Sent after the hours of this round.")
    checks = ChairCheckSerializer(many=True)


class ChairHistorySerializer(serializers.Serializer):
    chair_id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    status = serializers.ChoiceField(choices=CHAIR_STATUSES)
    rounds = HistoryRoundSerializer(many=True)
    tickets = TicketWithEventsSerializer(many=True)


class ChairStatusResultSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    number = serializers.IntegerField()
    display_name = serializers.CharField()
    status = serializers.ChoiceField(choices=CHAIR_STATUSES)
    status_reason = serializers.CharField(allow_blank=True)
    status_since = UTCDateTimeField(allow_null=True)
