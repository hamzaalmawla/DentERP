"""The home page's cards (DB-16, design section 11): one card per key figure the role sees.

The figures come from reports' facade (``ReportsFacade.home_figures``), already narrowed to
the actor's scope; a figure outside the role is ``None`` and has no card. A card links to the
screen behind its figure when that screen opens for the role.
"""

from dataclasses import dataclass

from django.urls import NoReverseMatch, reverse
from django.utils.functional import Promise
from django.utils.translation import gettext_lazy as _

from .navigation import model_roles, screen_visible

# (figure, title, icon, screen: a model label or a page's url name)
_CARDS = (
    ("patients_today", _("Patients registered today"), "person_add", "patients.patient"),
    ("patients_this_term", _("Patients registered this term"), "groups", "patients.patient"),
    (
        "diagnosis_queue",
        _("Waiting in the diagnosis queue"),
        "queue",
        "patients.diagnosisqueueentry",
    ),
    ("open_referrals", _("Open referrals"), "move_up", "referrals.referral"),
    ("approvals_waiting", _("Approvals waiting"), "task_alt", "workcards.submittedstep"),
    (
        "chairs_out_of_service",
        _("Chairs out of service"),
        "build",
        ("admin:maintenance_board", "maintenance.ticket"),
    ),
)


@dataclass(frozen=True)
class Card:
    title: str | Promise
    value: int
    icon: str
    link: str | None = None


def _link(screen, access) -> str | None:
    for target in screen if isinstance(screen, tuple) else (screen,):
        if "." in target and ":" not in target:
            if access.active_role in model_roles(target):
                app_label, model = target.split(".")
                name = f"admin:{app_label}_{model}_changelist"
            else:
                continue
        elif screen_visible(target, access.active_role, access.user_id):
            name = target
        else:
            continue
        try:
            return reverse(name)
        except NoReverseMatch:
            continue
    return None


def home_cards(access, figures) -> list[Card]:
    return [
        Card(title, value, icon, _link(screen, access))
        for field, title, icon, screen in _CARDS
        if (value := getattr(figures, field)) is not None
    ]
