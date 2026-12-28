"""Diagnosis query services: reads that depend on the user apply the scope (design section 8).

Who reads a diagnosis:

- the student who wrote it; a student with an active assignment to the patient also reads the
  patient's approved diagnoses (the plan they treat);
- a supervisor, the diagnoses of the clinics they work in (``supervisor_clinic_ids``);
- management and the system administrator, every diagnosis (dashboard, read-only);
- nobody else (reception never sees clinical data). Outside the scope is 404.
"""

from collections.abc import Sequence

from apps.core.application.dtos import Actor
from apps.core.application.scope import ScopedQueryService
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.diagnosis.domain import roles
from apps.setup.application.dtos import ClinicType

from .dtos import (
    DiagnosisDTO,
    DiagnosisStatus,
    DiagnosisSummaryDTO,
    DiagnosisSupervisorDTO,
    DiagnosisToReferDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    DiagnosisRepository,
    PatientsFacade,
    SetupFacade,
)
from .reviewers import reviewers_of


class DiagnosisQueries(ScopedQueryService[DiagnosisDTO]):
    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        patients: PatientsFacade,
        academics: AcademicsFacade,
    ) -> None:
        self._diagnoses = diagnoses
        self._patients = patients
        self._academics = academics

    def _get_in_scope(self, actor: Actor, pk: int) -> DiagnosisDTO | None:
        diagnosis = self._diagnoses.get(pk)
        if diagnosis is None or not self.covers(actor, diagnosis.summary()):
            return None
        return diagnosis

    def covers(self, actor: Actor, diagnosis: DiagnosisSummaryDTO) -> bool:
        return diagnosis.id in self._covered(actor, [diagnosis])

    def _covered(self, actor: Actor, diagnoses: Sequence[DiagnosisSummaryDTO]) -> frozenset[int]:
        """The ids of those the actor reads. The assignment is read once per patient and the
        supervisor's clinics once, however many diagnoses there are (P1.14)."""
        if actor.role in roles.SEE_ALL:
            return frozenset(d.id for d in diagnoses)
        if actor.role == roles.STUDENT:
            mine = {d.id for d in diagnoses if d.student_id == actor.user_id}
            approved = [
                d for d in diagnoses if d.id not in mine and d.status == DiagnosisStatus.APPROVED
            ]
            treated = {
                patient_id
                for patient_id in {d.patient_id for d in approved}
                if self._patients.has_active_assignment(patient_id, actor.user_id)
            }
            return frozenset(mine | {d.id for d in approved if d.patient_id in treated})
        if actor.role == roles.SUPERVISOR and diagnoses:
            clinic_ids = self._academics.supervisor_clinic_ids(actor.user_id)
            return frozenset(d.id for d in diagnoses if d.clinic_id in clinic_ids)
        return frozenset()

    def of_patient(self, actor: Actor, patient_id: int) -> Sequence[DiagnosisDTO]:
        """ST-04: the diagnoses in the student's record of a patient assigned to them (BR-03),
        newest first with their plan: those they wrote and the approved ones."""
        if actor.role != roles.STUDENT:
            raise AccessDeniedError()
        if not self._patients.can_read_patient(actor, patient_id):
            raise NotFoundError()
        diagnoses = self._diagnoses.of_patient(patient_id)
        covered = self._covered(actor, [d.summary() for d in diagnoses])
        return tuple(d for d in diagnoses if d.id in covered)

    def dashboard_clinics(self, actor: Actor) -> frozenset[int] | None:
        """The clinics whose diagnoses the dashboard shows the actor; ``None`` for all
        (management, the system administrator). Students do not use the dashboard."""
        if actor.role in roles.SEE_ALL:
            return None
        if actor.role == roles.SUPERVISOR:
            return frozenset(self._academics.supervisor_clinic_ids(actor.user_id))
        return frozenset()

    def can_read(self, actor: Actor, diagnosis_id: int) -> bool:
        summary = self._diagnoses.get_summary(diagnosis_id)
        return summary is not None and self.covers(actor, summary)

    def readable(self, actor: Actor, diagnosis_ids: Sequence[int]) -> frozenset[int]:
        """``can_read`` for many diagnoses at once (P1.14)."""
        if not diagnosis_ids:
            return frozenset()
        return self._covered(actor, self._diagnoses.summaries(diagnosis_ids))

    def submitted_for(self, actor: Actor) -> Sequence[DiagnosisSummaryDTO]:
        """The approvals queue: submitted diagnoses of the supervisor's clinics."""
        if actor.role != roles.SUPERVISOR:
            return ()
        clinic_ids = sorted(self._academics.supervisor_clinic_ids(actor.user_id))
        return tuple(self._diagnoses.submitted_in(clinic_ids)) if clinic_ids else ()

    def submitted_count(self) -> int:
        """DB-16: diagnoses waiting for approval in every clinic. The caller checks the role."""
        return self._diagnoses.submitted_count()


class DiagnosisReviewerQueries:
    """ST-06: the supervisors a student may send their diagnosis to, by the rule submit checks
    (``reviewers``). Only the student who wrote the diagnosis reads them: a student treating the
    patient may read the approved diagnosis, but it is not theirs to submit."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        accounts: AccountsFacade,
        academics: AcademicsFacade,
    ) -> None:
        self._diagnoses = diagnoses
        self._accounts = accounts
        self._academics = academics

    def supervisors_for(self, actor: Actor, diagnosis_id: int) -> Sequence[DiagnosisSupervisorDTO]:
        if actor.role != roles.STUDENT:
            raise AccessDeniedError()
        diagnosis = self._diagnoses.get_summary(diagnosis_id)
        if diagnosis is None or diagnosis.student_id != actor.user_id:
            raise NotFoundError()
        return tuple(
            DiagnosisSupervisorDTO(user.id, user.full_name_ar, user.full_name_en)
            for user in reviewers_of(self._accounts, self._academics, diagnosis)
        )


class DiagnosesToReferQueries:
    """SV-05: what a supervisor approved and still has to refer. An approved diagnosis leaves the
    approvals queue, so without this list its patient could be forgotten."""

    def __init__(
        self,
        diagnoses: DiagnosisRepository,
        patients: PatientsFacade,
        academics: AcademicsFacade,
        setup: SetupFacade,
    ) -> None:
        self._diagnoses = diagnoses
        self._patients = patients
        self._academics = academics
        self._setup = setup

    def to_refer(self, actor: Actor) -> Sequence[DiagnosisToReferDTO]:
        """The approved diagnoses of the supervisor's clinics with items still planned, oldest
        approval first. An item counts only when a treatment clinic of its department exists:
        no other can be referred (``CreateReferral``)."""
        if actor.role != roles.SUPERVISOR:
            raise AccessDeniedError()
        clinic_ids = sorted(self._academics.supervisor_clinic_ids(actor.user_id))
        department_ids = sorted(
            {
                clinic.department_id
                for clinic in self._setup.list_clinics(type=ClinicType.TREATMENT)
                if clinic.department_id is not None
            }
        )
        if not clinic_ids or not department_ids:
            return ()
        found = self._diagnoses.to_refer_in(clinic_ids, department_ids)
        if not found:
            return ()
        patients = self._patients.get_patient_summaries(sorted({d.patient_id for d, _ in found}))
        return tuple(
            DiagnosisToReferDTO(
                id=diagnosis.id,
                patient_id=diagnosis.patient_id,
                patient_name=patient.full_name if patient else "",
                patient_file_no=patient.file_no if patient else "",
                clinic_id=diagnosis.clinic_id,
                approved_at=diagnosis.approved_at,
                items_to_refer=count,
            )
            for diagnosis, count in found
            for patient in (patients.get(diagnosis.patient_id),)
        )


class DisplayNames:
    """Names the dashboard shows next to ids: patients (patients facade), users (accounts),
    clinics and the F1 lists (setup). One per page: it remembers what it read."""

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

    def treatment_type(self, treatment_type_id: int, *, arabic: bool) -> str:
        def read():
            treatment = self._setup.get_treatment_type(treatment_type_id)
            return self._pick(arabic, treatment.name_ar, treatment.name_en)

        return self._remember(("treatment", arabic, treatment_type_id), read)

    def lists(self, *, arabic: bool) -> dict[str, dict[int, str]]:
        """The F1 lists by id: ``history``, ``codes``, ``sites``, ``indices``."""
        key = ("lists", arabic)
        if key not in self._cache:
            pick = self._pick
            self._cache[key] = {  # type: ignore[assignment]
                "history": {
                    i.id: pick(arabic, i.question_ar, i.question_en)
                    for i in self._setup.list_medical_history_items()
                },
                "codes": {
                    c.id: f"{c.letter} — {pick(arabic, c.meaning_ar, c.meaning_en)}"
                    for c in self._setup.list_tooth_codes()
                },
                "sites": {
                    s.id: pick(arabic, s.name_ar, s.name_en)
                    for s in self._setup.list_soft_tissue_sites()
                },
                "indices": {
                    d.id: f"{d.kind} {d.tooth} {d.surface}"
                    for d in self._setup.list_index_definitions()
                },
            }
        return self._cache[key]  # type: ignore[return-value]
