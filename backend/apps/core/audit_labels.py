"""The names the audit log viewer shows for the codes it stores (DB-17). A test checks that every
action a service writes has a name here; a code without one is shown as it is."""

from django.apps import apps
from django.utils.functional import Promise
from django.utils.translation import gettext_lazy as _

ACTION_LABELS: dict[str, str | Promise] = {
    "create": _("Created"),
    "update": _("Changed"),
    "deactivate": _("Deactivated"),
    "activate": _("Activated"),
    "submit": _("Submitted for approval"),
    "approve": _("Approved"),
    "return": _("Returned"),
    "reject": _("Rejected"),
    "assign": _("Assigned"),
    "transfer": _("Transferred"),
    "login": _("Login"),
    "login_failed": _("Failed login"),
    "logout": _("Logout"),
    "password_change": _("Password changed"),
    "password_reset": _("Password reset"),
    "unlock": _("Account unlocked"),
    "send_to_queue": _("Sent to the diagnosis queue"),
    "cancel": _("Cancelled"),
    "end": _("Ended"),
    "done": _("Done"),
    "attach": _("Attached"),
    "remove": _("Removed"),
    "arrange_chairs": _("Floor plan saved"),
    "chair_status": _("Chair status changed"),
    "renew_sensor_key": _("Sensor key renewed"),
    "seat": _("Student seated"),
    "free": _("Chair freed"),
    "move": _("Student moved"),
    "session_end": _("Chair freed at the end of the session"),
    "save_distribution": _("Chair distribution saved"),
    "mark_attendance": _("Attendance marked"),
    "grant": _("Access given"),
    "revoke": _("Access removed"),
}


def action_label(code: str) -> str:
    return str(ACTION_LABELS.get(code, code))


def record_type_label(model: str) -> str:
    """The name of the model ``app.Model``."""
    try:
        name = str(apps.get_model(model)._meta.verbose_name)
    except (LookupError, ValueError):
        return model
    return name[:1].upper() + name[1:]
