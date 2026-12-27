"""Patients query services: reads that depend on the user apply the scope (design section 8).

``ResolveScope`` turns an actor into the ``PatientScope`` the repositories filter by, so the
app, the dashboard and the facade (``can_read_patient``) show each user the same patients. A
patient outside the scope is reported as not found (404).
"""

from collections.abc import Sequence
from dataclasses import fields, replace

from apps.core.application.dtos import Actor
from apps.core.application.scope import ScopedQueryService, found_or_404
from apps.core.domain.errors import NotFoundError
from apps.patients.domain import roles
from apps.setup.application.dtos import ClinicDTO, ClinicType

from .dtos import (
    AssignmentDTO,
    NamedAssignmentDTO,
    PatientDTO,
    PatientPage,
    PatientRecordDTO,
    PatientScope,
    QueueEntryDTO,
    QueueStatus,
    StudentChoiceDTO,
    TransferChoicesDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    AssignmentRepository,
    Clock,
    DiagnosisFacade,
    DiagnosisQueueRepository,
    PatientRepository,
    SetupFacade,
)

MAX_PAGE_SIZE = 100


class ResolveScope:
    """The patients an actor may see (design section 8):

    - reception, management and the system administrator: every patient (reception sees the
      details only; the services and serializers never give it clinical data);
    - a student: patients with an active assignment to them (BR-03);
    - a supervisor: patients waiting or seen in their diagnosis clinics' queues, and patients
      assigned to students enrolled this term in their courses or in courses run in their
      clinics;
    - any other role: none.
    """

    def __init__(self, academics: AcademicsFacade) -> None:
        self._academics = academics

    def for_actor(self, actor: Actor) -> PatientScope:
        if actor.role in roles.SEE_ALL:
            return PatientScope(everything=True)
        if actor.role == roles.STUDENT:
            return PatientScope(student_id=actor.user_id)
        if actor.role == roles.SUPERVISOR:
            return self._supervisor(actor.user_id)
        return PatientScope()

    def _supervisor(self, user_id: int) -> PatientScope:
        scope = self._academics.supervisor_scope(user_id)
        # Their scope's clinics and the clinics where their courses run (one rule, academics).
        clinic_ids = set(self._academics.supervisor_clinic_ids(user_id))
        course_ids = set(scope.course_ids)
        students: set[int] = set()
        try:
            for clinic_id in scope.clinic_ids:  # the courses run in their clinics
                course_ids |= {c.id for c in self._academics.courses_in_clinic(clinic_id)}
            for course_id in course_ids:
                students |= {e.student_id for e in self._academics.enrollments_of_course(course_id)}
        except NotFoundError:  # no current term yet: no students in scope
            pass
        return PatientScope(clinic_ids=frozenset(clinic_ids), student_ids=frozenset(students))

    def covers_clinic(self, actor: Actor, clinic_id: int) -> bool:
        """A supervisor works in this clinic: it is in their scope, or a course of their scope
        runs in it."""
        return actor.role == roles.SUPERVISOR and clinic_id in self.for_actor(actor).clinic_ids


class PatientQueries(ScopedQueryService[PatientDTO]):
    """Search, list and read patients as the actor may see them (DB-10, ST-03)."""

    def __init__(
        self,
        patients: PatientRepository,
        assignments: AssignmentRepository,
        scopes: ResolveScope,
        diagnosis: DiagnosisFacade,
        *,
        accounts: AccountsFacade | None = None,
    ) -> None:
        self._patients = patients
        self._assignments = assignments
        self._scopes = scopes
        self._diagnosis = diagnosis
        self._accounts = accounts

    def _get_in_scope(self, actor: Actor, pk: int) -> PatientDTO | None:
        return self._patients.get_in_scope(self._scopes.for_actor(actor), pk)

    def search(
        self, actor: Actor, text: str = "", *, page: int = 1, page_size: int = 20
    ) -> PatientPage:
        """One page of the patients in scope matching ``text`` (file number, national ID, name
        or phone, or part of them), newest first."""
        scope = self._scopes.for_actor(actor)
        if scope.is_empty:
            return PatientPage(total=0)
        page_size = max(1, min(page_size, MAX_PAGE_SIZE))
        offset = (max(page, 1) - 1) * page_size
        result = self._patients.search(scope, text or "", offset, page_size)
        if actor.role not in roles.SEE_CLINICAL or not result.items:
            return result
        alerts = self._diagnosis.medical_alerts_of([p.id for p in result.items])
        return replace(result, alerts={pk: tuple(found) for pk, found in alerts.items() if found})

    def record(self, actor: Actor, patient_id: int) -> PatientRecordDTO:
        """The full record of ``GET /patients/{id}/``: details, medical alerts (never for
        reception) and active assignments with their students' names (P1.17)."""
        patient = self.get(actor, patient_id)
        alerts = (
            tuple(self._diagnosis.medical_alerts(patient_id))
            if actor.role in roles.SEE_CLINICAL
            else ()
        )
        assignments = self._with_student_names(self._assignments.active(patient_id))
        return PatientRecordDTO(patient=patient, alerts=alerts, assignments=assignments)

    def _with_student_names(
        self, assignments: Sequence[AssignmentDTO]
    ) -> tuple[NamedAssignmentDTO, ...]:
        """P1.17: the students' names, read in one call to the accounts facade."""
        if not assignments:
            return ()
        users = (
            self._accounts.get_users(sorted({a.student_id for a in assignments}))
            if self._accounts is not None
            else {}
        )
        named = []
        for assignment in assignments:
            user = users.get(assignment.student_id)
            named.append(
                NamedAssignmentDTO(
                    **{f.name: getattr(assignment, f.name) for f in fields(AssignmentDTO)},
                    student_name_ar=user.full_name_ar if user else "",
                    student_name_en=user.full_name_en if user else "",
                )
            )
        return tuple(named)

    def can_read(self, actor: Actor, patient_id: int) -> bool:
        return self._get_in_scope(actor, patient_id) is not None


class QueueQueries:
    """The diagnosis waiting queue (DB-09, DB-20, SV-03)."""

    def __init__(self, queue: DiagnosisQueueRepository, scopes: ResolveScope, clock: Clock) -> None:
        self._queue = queue
        self._scopes = scopes
        self._clock = clock

    def _clinics(self, actor: Actor) -> Sequence[int] | None:
        """The clinics whose queue the actor sees; ``None`` for every clinic."""
        if actor.role in roles.SEE_ALL:
            return None
        if actor.role == roles.SUPERVISOR:
            return sorted(self._scopes.for_actor(actor).clinic_ids)
        return []

    def waiting(self, actor: Actor, *, clinic_id: int | None = None) -> Sequence[QueueEntryDTO]:
        """Patients waiting in the actor's diagnosis clinics, oldest first (US-10)."""
        return self._entries(actor, clinic_id, status=QueueStatus.WAITING)

    def today(self, actor: Actor, *, clinic_id: int | None = None) -> Sequence[QueueEntryDTO]:
        """Every entry sent today with its status (reception's view of the day, DB-20)."""
        return self._entries(actor, clinic_id, sent_on=self._clock.today())

    def get(self, actor: Actor, entry_id: int) -> QueueEntryDTO:
        entry = self._queue.get(entry_id)
        clinics = self._clinics(actor)
        if entry is not None and clinics is not None and entry.clinic_id not in clinics:
            entry = None
        return found_or_404(entry)

    def _entries(self, actor, clinic_id, **filters) -> Sequence[QueueEntryDTO]:
        clinics = self._clinics(actor)
        if clinic_id is not None:
            if clinics is not None and clinic_id not in clinics:
                return ()
            clinics = [clinic_id]
        if clinics is not None and not clinics:
            return ()
        return tuple(self._queue.entries(clinic_ids=clinics, **filters))


class DiagnosisClinics:
    """The diagnosis clinics a patient can be sent to (setup data, by clinic type only)."""

    def __init__(self, setup: SetupFacade) -> None:
        self._setup = setup

    def list(self) -> Sequence[ClinicDTO]:
        return tuple(self._setup.list_clinics(type=ClinicType.DIAGNOSIS))


class StudentChoices:
    """The students a supervisor chooses from on the dashboard (DB-21): those the services
    ``AssignFromQueue`` and ``TransferPatient`` accept, by Arabic name."""

    def __init__(
        self,
        assignments: AssignmentRepository,
        scopes: ResolveScope,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
    ) -> None:
        self._assignments = assignments
        self._scopes = scopes
        self._academics = academics
        self._accounts = accounts

    def for_queue(self, actor: Actor, clinic_id: int) -> tuple[StudentChoiceDTO, ...]:
        """The students enrolled this term in a course that runs in the clinic (BR-05), with
        their progress; none for a clinic the actor does not supervise."""
        if not self._scopes.covers_clinic(actor, clinic_id):
            return ()
        progress: dict[int, tuple[int, int]] = {}
        for e in self._academics.eligible_students(clinic_id):
            done, required = progress.get(e.student_id, (0, 0))
            progress[e.student_id] = (done + e.completed_count, required + e.required_count)
        return self._named(progress)

    def for_transfer(self, actor: Actor, patient_id: int) -> TransferChoicesDTO:
        """The students who have the patient, and the other students in the actor's scope."""
        current = {a.student_id for a in self._assignments.active(patient_id)}
        others = set(self._scopes.for_actor(actor).student_ids)
        if len(current) == 1:
            others -= current
        return TransferChoicesDTO(
            current=self._named(dict.fromkeys(current, (0, 0))),
            others=self._named(dict.fromkeys(others, (0, 0))),
        )

    def _named(self, progress: dict[int, tuple[int, int]]) -> tuple[StudentChoiceDTO, ...]:
        users = self._accounts.get_users(sorted(progress))
        students = [
            StudentChoiceDTO(
                user.id,
                user.full_name_ar,
                user.full_name_en,
                user.university_id,
                *progress[user.id],
            )
            for user in users.values()
        ]
        return tuple(sorted(students, key=lambda s: (s.name_ar, s.id)))


class UserNames:
    """Users' names for the dashboard lists (accounts data, through its facade)."""

    def __init__(self, accounts: AccountsFacade) -> None:
        self._accounts = accounts
        self._names: dict[int, tuple[str, str]] = {}

    def name(self, user_id: int | None, *, arabic: bool) -> str:
        if user_id is None:
            return ""
        if user_id not in self._names:
            try:
                user = self._accounts.get_user(user_id)
                self._names[user_id] = (user.full_name_ar, user.full_name_en or user.full_name_ar)
            except NotFoundError:
                self._names[user_id] = (str(user_id), str(user_id))
        ar, en = self._names[user_id]
        return ar if arabic else en
