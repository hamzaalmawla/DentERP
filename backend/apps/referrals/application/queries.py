"""Referrals query services: reads that depend on the user apply the scope (design section 8).

Who reads a referral:

- a supervisor, the referrals sent to or from the clinics they work in
  (``AcademicsFacade.supervisor_clinic_ids``): the inbox (in) and the sent list (out);
- management and the system administrator, every referral (the referral board, DB-13);
- a student, the referrals of a patient assigned to them now, in the patient's record (ST-04);
- nobody else. Outside the scope is 404.
"""

from collections.abc import Sequence
from dataclasses import fields

from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.diagnosis.application.dtos import PlanItemStatus
from apps.referrals.domain import roles
from apps.setup.application.dtos import ClinicType

from .dtos import (
    CandidateDTO,
    NamedReferralDTO,
    PlanItemChoiceDTO,
    ReferralChoicesDTO,
    ReferralDTO,
    ReferralStatus,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    DiagnosisFacade,
    PatientsFacade,
    ReferralRepository,
    SetupFacade,
)

IN = "in"
OUT = "out"


class ReferralsQueries:
    def __init__(
        self,
        referrals: ReferralRepository,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        *,
        patients: PatientsFacade | None = None,
    ) -> None:
        self._referrals = referrals
        self._academics = academics
        self._accounts = accounts
        self._patients = patients

    def clinic_scope(self, actor: Actor) -> frozenset[int] | None:
        """The clinics whose referrals the actor reads; ``None`` for all."""
        if actor.role in roles.SEE_ALL:
            return None
        if actor.role == roles.SUPERVISOR:
            return self._academics.supervisor_clinic_ids(actor.user_id)
        raise AccessDeniedError()

    def referrals(
        self,
        actor: Actor,
        *,
        direction: str | None = None,
        status: ReferralStatus | None = None,
        clinic_id: int | None = None,
    ) -> Sequence[ReferralDTO]:
        """SV-06: ``in`` the referrals sent to my clinics, ``out`` those sent from them, both
        without a direction; ``clinic_id`` narrows to one clinic."""
        scope = self.clinic_scope(actor)
        clinics = scope
        if clinic_id is not None:
            clinics = frozenset({clinic_id}) if scope is None or clinic_id in scope else frozenset()
        statuses = [ReferralStatus(status)] if status else None
        if clinics is None:  # all: every referral is both sent and received by some clinic
            return self._referrals.find(statuses=statuses)
        ids = sorted(clinics)
        if direction == IN:
            return self._referrals.find(to_clinic_ids=ids, statuses=statuses)
        if direction == OUT:
            return self._referrals.find(from_clinic_ids=ids, statuses=statuses)
        return self._referrals.find(to_clinic_ids=ids, from_clinic_ids=ids, statuses=statuses)

    def referral(self, actor: Actor, referral_id: int) -> ReferralDTO:
        scope = self.clinic_scope(actor)
        referral = self._referrals.get(referral_id)
        if referral is None or (
            scope is not None
            and referral.to_clinic_id not in scope
            and referral.from_clinic_id not in scope
        ):
            raise NotFoundError()
        return referral

    def of_patient(self, actor: Actor, patient_id: int) -> Sequence[ReferralDTO]:
        """ST-04: every referral of a patient assigned to the student (BR-03), newest first."""
        if actor.role != roles.STUDENT:
            raise AccessDeniedError()
        if self._patients is None or not self._patients.can_read_patient(actor, patient_id):
            raise NotFoundError()
        return tuple(self._referrals.find(patient_id=patient_id))

    def with_patient_names(self, referrals: Sequence[ReferralDTO]) -> list[NamedReferralDTO]:
        """P1.17: ``referrals`` with their patients' names and file numbers, read in one call
        to the patients facade (empty strings for a patient it does not return)."""
        if not referrals:
            return []
        patients = (
            self._patients.get_patient_summaries(sorted({r.patient_id for r in referrals}))
            if self._patients is not None
            else {}
        )
        named = []
        for referral in referrals:
            patient = patients.get(referral.patient_id)
            named.append(
                NamedReferralDTO(
                    **{f.name: getattr(referral, f.name) for f in fields(ReferralDTO)},
                    patient_name=patient.full_name if patient else "",
                    patient_file_no=patient.file_no if patient else "",
                )
            )
        return named

    def eligible_students(self, actor: Actor, referral_id: int) -> Sequence[CandidateDTO]:
        """SV-06, US-15, BR-05: the students who may get the referral (enrolled this term in a
        course run in the receiving clinic), with their progress, fewest completed first. Only
        for a supervisor of the receiving clinic."""
        if actor.role != roles.SUPERVISOR:
            raise AccessDeniedError()
        referral = self._referrals.get(referral_id)
        if referral is None or referral.to_clinic_id not in self._academics.supervisor_clinic_ids(
            actor.user_id
        ):
            raise NotFoundError()
        eligible = self._academics.eligible_students(referral.to_clinic_id)
        users = self._accounts.get_users(sorted({s.student_id for s in eligible}))
        found = []
        for student in eligible:
            user = users.get(student.student_id)
            found.append(
                CandidateDTO(
                    student_id=student.student_id,
                    enrollment_id=student.enrollment_id,
                    course_id=student.course_id,
                    completed_count=student.completed_count,
                    required_count=student.required_count,
                    name_ar=user.full_name_ar if user else "",
                    name_en=user.full_name_en if user else "",
                    university_id=user.university_id if user else None,
                )
            )
        return sorted(found, key=lambda c: (c.completed_count, c.name_ar, c.student_id))


class ReferralChoices:
    """What a supervisor chooses from when creating a referral on the dashboard (DB-21): the
    same rules as ``CreateReferral`` (SV-05, BR-04)."""

    def __init__(
        self, diagnosis: DiagnosisFacade, setup: SetupFacade, academics: AcademicsFacade
    ) -> None:
        self._diagnosis = diagnosis
        self._setup = setup
        self._academics = academics

    def of(self, actor: Actor, diagnosis_id: int) -> ReferralChoicesDTO:
        """``NotFoundError`` for a diagnosis of a clinic the actor does not supervise,
        ``diagnosis_not_approved`` before its approval."""
        if actor.role != roles.SUPERVISOR:
            raise AccessDeniedError()
        diagnosis = self._diagnosis.get_diagnosis_summary(diagnosis_id)
        if diagnosis.clinic_id not in self._academics.supervisor_clinic_ids(actor.user_id):
            raise NotFoundError()
        items = [
            item
            for item in self._diagnosis.approved_plan_items(diagnosis.id)
            if item.status == PlanItemStatus.PLANNED
        ]
        departments = {item.department_id for item in items}
        return ReferralChoicesDTO(
            diagnosis_id=diagnosis.id,
            patient_id=diagnosis.patient_id,
            items=tuple(self._item(item) for item in items),
            clinics=tuple(
                clinic
                for clinic in self._setup.list_clinics(type=ClinicType.TREATMENT)
                if clinic.department_id in departments
            ),
        )

    def _item(self, item) -> PlanItemChoiceDTO:
        treatment = self._setup.get_treatment_type(item.treatment_type_id)
        return PlanItemChoiceDTO(
            item.id, treatment.name_ar, treatment.name_en, item.teeth, item.note
        )


class DisplayNames:
    """Names the dashboard shows next to ids: patients (patients facade), users (accounts),
    clinics and departments (setup). One per page: it remembers what it read."""

    def __init__(
        self, patients: PatientsFacade, accounts: AccountsFacade, setup: SetupFacade
    ) -> None:
        self._patients = patients
        self._accounts = accounts
        self._setup = setup
        self._cache: dict[tuple, str] = {}

    def _remember(self, key: tuple, read) -> str:
        if key not in self._cache:
            try:
                self._cache[key] = read()
            except NotFoundError:
                self._cache[key] = str(key[-1])
        return self._cache[key]

    @staticmethod
    def _pick(arabic: bool, ar: str, en: str) -> str:
        return ar if arabic or not en else en

    def patient(self, patient_id: int) -> str:
        def read():
            patient = self._patients.get_patient_summary(patient_id)
            return f"{patient.file_no} — {patient.full_name}"

        return self._remember(("patient", patient_id), read)

    def user(self, user_id: int | None, *, arabic: bool) -> str:
        if user_id is None:
            return ""

        def read():
            user = self._accounts.get_user(user_id)
            return self._pick(arabic, user.full_name_ar, user.full_name_en)

        return self._remember(("user", arabic, user_id), read)

    def clinic(self, clinic_id: int, *, arabic: bool) -> str:
        def read():
            clinic = self._setup.get_clinic(clinic_id)
            return f"{clinic.number} — {self._pick(arabic, clinic.name_ar, clinic.name_en)}"

        return self._remember(("clinic", arabic, clinic_id), read)

    def clinics(self, *, arabic: bool) -> list[tuple[int, str, int | None]]:
        """(id, name, department id) of every clinic, for the board's filters."""
        return [
            (c.id, f"{c.number} — {self._pick(arabic, c.name_ar, c.name_en)}", c.department_id)
            for c in self._setup.list_clinics()
        ]

    def departments(self, *, arabic: bool) -> list[tuple[int, str]]:
        return [
            (d.id, self._pick(arabic, d.name_ar, d.name_en)) for d in self._setup.list_departments()
        ]
