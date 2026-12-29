"""Media API bodies (design section 7). The upload is multipart; responses serialize
``MediaDTO`` with, on ``GET /media/{id}/``, its signed links."""

from rest_framework import serializers

from apps.core.api.serializers import UTCDateTimeField
from apps.media.application.dtos import MediaKind, OwnerKind

MEDIA_KIND_CHOICES = [k.value for k in MediaKind]
OWNER_KIND_CHOICES = [k.value for k in OwnerKind]


class UploadSerializer(serializers.Serializer):
    file = serializers.FileField(
        allow_empty_file=False,
        help_text="A JPEG or PNG image, checked by its content. Largest size: the system "
        "setting photo_max_mb (2 MB by default).",
    )
    kind = serializers.ChoiceField(choices=MEDIA_KIND_CHOICES)
    patient_id = serializers.IntegerField(
        min_value=1,
        required=False,
        allow_null=True,
        default=None,
        help_text="The patient of a clinical photo or X-ray; left out for fault photos.",
    )
    taken_at = UTCDateTimeField(required=False, allow_null=True, default=None)


class OwnerSerializer(serializers.Serializer):
    kind = serializers.ChoiceField(choices=OWNER_KIND_CHOICES)
    object_id = serializers.IntegerField()


class MediaSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    kind = serializers.ChoiceField(choices=MEDIA_KIND_CHOICES)
    patient_id = serializers.IntegerField(allow_null=True)
    uploaded_by_id = serializers.IntegerField()
    owner = OwnerSerializer(
        allow_null=True, help_text="The record it is attached to; null until it is attached."
    )
    taken_at = UTCDateTimeField(allow_null=True)
    has_thumbnail = serializers.BooleanField()


class MediaLinksSerializer(MediaSerializer):
    url = serializers.CharField(help_text="Signed link to the file.")
    thumbnail_url = serializers.CharField(
        allow_null=True, help_text="Signed link to the thumbnail; null until it is made."
    )
    expires_at = UTCDateTimeField(help_text="The links stop working at this time (10 minutes).")

    @staticmethod
    def from_links(links) -> dict:
        media, signed = links.media, links.links
        return {
            "id": media.id,
            "kind": media.kind,
            "patient_id": media.patient_id,
            "uploaded_by_id": media.uploaded_by_id,
            "owner": media.owner,
            "taken_at": media.taken_at,
            "has_thumbnail": media.has_thumbnail,
            "url": signed.url,
            "thumbnail_url": signed.thumbnail_url,
            "expires_at": signed.expires_at,
        }


class SensorUploadSerializer(serializers.Serializer):
    """What Nanopix Bridge sends (its cloud provider "rest")."""

    file = serializers.FileField(
        allow_empty_file=False, help_text="A JPEG or PNG image, 20 MB at most."
    )
    payload = serializers.JSONField(
        binary=True,
        help_text="The bridge's description of the export, as JSON text. Used: id, created_at "
        "and metadata.patient_name (the name the image was exported under).",
    )

    def validate_payload(self, value) -> dict:
        if not isinstance(value, dict):
            raise serializers.ValidationError("Send a JSON object.")
        return value


class SensorUploadedSerializer(serializers.Serializer):
    id = serializers.IntegerField()


class SensorTakenQuerySerializer(serializers.Serializer):
    since = UTCDateTimeField(
        required=False,
        default=None,
        help_text="next_since of the last answer. Left out: from the first image taken.",
    )


class SensorTakenImageSerializer(serializers.Serializer):
    export_id = serializers.CharField(help_text="The PC's own id of the export.")
    taken_at = UTCDateTimeField(help_text="When it was first attached in the app.")


class SensorTakenSerializer(serializers.Serializer):
    taken = SensorTakenImageSerializer(many=True)
    next_since = UTCDateTimeField(help_text="Send it as since the next time.")


class SensorImageSerializer(serializers.Serializer):
    id = serializers.IntegerField()
    clinic_id = serializers.IntegerField()
    label = serializers.CharField(
        allow_blank=True, help_text="The name the image was exported under."
    )
    exported_at = UTCDateTimeField()
    received_at = UTCDateTimeField()
    url = serializers.CharField(help_text="Signed link to the image.")
    thumbnail_url = serializers.CharField(help_text="Signed link to the thumbnail.")
    expires_at = UTCDateTimeField(help_text="The links stop working at this time (10 minutes).")


class TakeSensorImageSerializer(serializers.Serializer):
    patient_id = serializers.IntegerField(min_value=1)
