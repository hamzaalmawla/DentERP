"""The notification types of Release 1 and their texts (SYS-03).

A service that notifies passes ``type`` with ``title_key="notifications.<type>.title"`` and
``body_key="notifications.<type>.body"``. The texts are marked with ``_`` so ``makemessages``
collects them; the notifications service translates them into each recipient's language and
fills their ``%(name)s`` placeholders from the ``params`` the service sent.
"""

from collections.abc import Mapping
from dataclasses import dataclass

from apps.core.domain.i18n import _


@dataclass(frozen=True, slots=True)
class EventTexts:
    title: str
    body: str


# Each type, with the title and body the recipient reads. A body uses only the params its
# service sends (see each service's ``notify`` call).
EVENT_TEXTS: Mapping[str, EventTexts] = {
    # diagnosis (P1.4): params diagnosis_id, patient_id
    "diagnosis_submitted": EventTexts(
        _("Diagnosis to review"), _("A student sent you a diagnosis to review.")
    ),
    "diagnosis_approved": EventTexts(
        _("Diagnosis approved"), _("Your supervisor approved your diagnosis.")
    ),
    "diagnosis_returned": EventTexts(
        _("Diagnosis returned"),
        _("Your supervisor returned your diagnosis. Open it to read the comment."),
    ),
    # workcards (P1.6): params case_id, step_id, patient_id, step_name_ar/_en; return adds comment
    "step_submitted": EventTexts(
        _("Step to review"), _("A student sent you the step “%(step_name)s” to review.")
    ),
    "step_approved": EventTexts(
        _("Step approved"), _("Your supervisor approved the step “%(step_name)s”.")
    ),
    "step_returned": EventTexts(
        _("Step returned"),
        _("Your supervisor returned the step “%(step_name)s”: %(comment)s"),
    ),
    "case_completed": EventTexts(
        _("Referral completed"), _("The treatment of a patient you referred is complete.")
    ),
    # referrals (P1.7): params referral_id, patient_id, clinics; reject adds reason
    "referral_received": EventTexts(_("New referral"), _("A patient was referred to your clinic.")),
    "referral_accepted": EventTexts(
        _("Referral accepted"), _("The clinic accepted your referral.")
    ),
    "referral_rejected": EventTexts(
        _("Referral rejected"), _("The clinic rejected your referral: %(reason)s")
    ),
    "referral_assigned": EventTexts(
        _("New patient for treatment"), _("A referred patient was assigned to you.")
    ),
    # patients (P1.3, wired in P1.10): params patient_id
    "patient_assigned": EventTexts(
        _("New patient"), _("A patient was assigned to you for diagnosis.")
    ),
    "patient_transferred": EventTexts(
        _("Patient transferred to you"),
        _("A patient and their open cases were transferred to you."),
    ),
    # to the student who had them; adds file_no, reason
    "patient_transferred_away": EventTexts(
        _("Patient transferred to another student"),
        _("Patient %(file_no)s was transferred to another student: %(reason)s"),
    ),
    # maintenance (P1.9): params ticket_id, clinic_id, chair_id, category_id
    "ticket_opened": EventTexts(
        _("New fault ticket"), _("A chair fault was reported and needs a technician.")
    ),
    "ticket_resolved": EventTexts(_("Fault fixed"), _("The chair fault you reported was fixed.")),
    # scheduling, when a chair goes out of service: params chair_id, clinic_id, chair,
    # clinic_name_ar/_en; the supervisor's adds students
    "chair_out_student": EventTexts(
        _("Your chair is out of service"),
        _(
            "Chair %(chair)s in %(clinic_name)s is out of service. Ask your supervisor for "
            "another chair."
        ),
    ),
    "chair_out_supervisor": EventTexts(
        _("A chair is out of service"),
        _(
            "Chair %(chair)s in %(clinic_name)s is out of service. Students to move to another "
            "chair in the next 7 days: %(students)s"
        ),
    ),
}

# SYS-03's events in Release 1, and the type each one is sent with. "Patient assigned" is
# sent from the diagnosis queue (patient_assigned) and from an accepted referral
# (referral_assigned); "referral completed" is the completion of the referred case.
RELEASE_1_EVENTS: Mapping[str, tuple[str, ...]] = {
    "diagnosis submitted": ("diagnosis_submitted",),
    "diagnosis approved": ("diagnosis_approved",),
    "diagnosis returned": ("diagnosis_returned",),
    "step submitted": ("step_submitted",),
    "step approved": ("step_approved",),
    "step returned": ("step_returned",),
    "referral received": ("referral_received",),
    "referral accepted": ("referral_accepted",),
    "referral rejected": ("referral_rejected",),
    "referral completed": ("case_completed",),
    "patient assigned": ("patient_assigned", "referral_assigned"),
    "patient transferred": ("patient_transferred", "patient_transferred_away"),
    "ticket opened": ("ticket_opened",),
    "ticket resolved": ("ticket_resolved",),
}


def texts_for(type: str, title_key: str, body_key: str) -> EventTexts | None:
    """The texts of a type, when the keys are the ones its services send."""
    texts = EVENT_TEXTS.get(type)
    if texts is None:
        return None
    if (title_key, body_key) != (f"notifications.{type}.title", f"notifications.{type}.body"):
        return None
    return texts
