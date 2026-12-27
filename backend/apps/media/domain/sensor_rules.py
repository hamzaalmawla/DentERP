"""The rules of X-ray sensor images on the server (ST-16, SV-16, BR-16).

A clinic's PC sends every image exported from the sensor. Nobody has said yet whose it is, so
it is kept for a short time only; the student who takes it makes an X-ray of their patient.
"""

from datetime import UTC, datetime, timedelta

from apps.core.domain.errors import DomainError
from apps.core.domain.i18n import _

# How long an image waits to be taken, then it is deleted. To be confirmed by the clinic.
KEEP_FOR = timedelta(hours=24)
# The PC sends the file as the sensor's software saved it, larger than a phone's compressed
# photo. nginx accepts 21 MB.
MAX_MB = 20
EXPORT_ID_MAX = 64
LABEL_MAX = 150
LIST_MAX = 200


def clean_export_id(value: object) -> str:
    """The PC's own id of the export: sent again, it is the same image."""
    export_id = value.strip() if isinstance(value, str) else ""
    if not export_id or len(export_id) > EXPORT_ID_MAX or not export_id.isprintable():
        raise DomainError("sensor_export_invalid", _("The sensor image has no valid export id."))
    return export_id


def clean_label(value: object) -> str:
    """The name the image was exported under, so the student finds theirs in the list."""
    text = value if isinstance(value, str) else ""
    return "".join(c for c in text if c.isprintable()).strip()[:LABEL_MAX]


def exported_at(value: object, now: datetime) -> datetime:
    """When the PC exported the image; the server's time when the PC's clock cannot be right."""
    try:
        when = datetime.fromisoformat(value) if isinstance(value, str) else now
    except ValueError:
        return now
    if when.tzinfo is None:
        when = when.replace(tzinfo=UTC)
    return min(when, now)
