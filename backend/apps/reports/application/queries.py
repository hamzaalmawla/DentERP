"""Reports query services: read-only, every read applies the actor's scope (design section 8).

Reports has no tables. Each figure and row comes from another module's facade:

- ``ReportScope``: which clinics the actor may read (all for the system administrator and
  management, the clinics they work in for a supervisor, none for anyone else).
- ``HomeFigures``: the dashboard home cards (DB-16).
- ``DailyClinicReport``: F8, one clinic and day (DB-15).
- ``ChairStatusReport``: F6/F18, one clinic and day (DB-15).
- ``ReferralStatistics``: referrals received and sent per clinic over a period (DB-15).

A clinic outside the actor's scope is ``NotFoundError`` (404), as for any other record.
"""

from collections import Counter
from collections.abc import Sequence
from datetime import date, timedelta

from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.reports.domain import roles
from apps.reports.domain.values import CheckResult, Text

from .dtos import (
    ChairStatusReportDTO,
    ChairStatusRowDTO,
    ClinicRefDTO,
    DailyClinicReportDTO,
    DailyClinicRowDTO,
    FaultDTO,
    HomeFiguresDTO,
    ReferralStatsDTO,
    ReferralStatsRowDTO,
    RoundSummaryDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    Clock,
    DiagnosisFacade,
    MaintenanceFacade,
    PatientsFacade,
    ReferralsFacade,
    SchedulingFacade,
    SetupFacade,
    WorkcardsFacade,
)

OUT_OF_SERVICE = "out_of_service"
DIAGNOSIS = "diagnosis"
TREATMENT = "treatment"
MORNING = "morning"
AFTERNOON = "afternoon"
# The referral statuses in the order of the workflow (referrals' ``ReferralStatus`` values).
REFERRAL_STATUSES = ("sent", "accepted", "assigned", "in_treatment", "completed", "rejected")

# When no term is current, the referral statistics cover this many days up to today.
DEFAULT_PERIOD_DAYS = 30


def _clinic_ref(clinic) -> ClinicRefDTO:
    return ClinicRefDTO(
        clinic.id, clinic.number, Text(clinic.name_ar, clinic.name_en), str(clinic.type)
    )


class ReportScope:
    """The clinics an actor reads in reports and home figures."""

    def __init__(self, setup: SetupFacade, academics: AcademicsFacade) -> None:
        self._setup = setup
        self._academics = academics

    def sees_all(self, actor: Actor) -> bool:
        return actor.role in roles.SEE_ALL

    def clinic_ids(self, actor: Actor) -> frozenset[int] | None:
        """``None`` for every clinic; the supervisor's own clinics; refused for others."""
        if self.sees_all(actor):
            return None
        if actor.role == roles.SUPERVISOR:
            return frozenset(self._academics.supervisor_clinic_ids(actor.user_id))
        raise AccessDeniedError()

    def clinics(self, actor: Actor, *, types: Sequence[str] | None = None) -> list[ClinicRefDTO]:
        """The clinics in scope, by number, of the given types or all."""
        allowed = self.clinic_ids(actor)
        return [
            _clinic_ref(clinic)
            for clinic in self._setup.list_clinics()
            if (allowed is None or clinic.id in allowed)
            and (types is None or str(clinic.type) in types)
        ]

    def clinic(self, actor: Actor, clinic_id: int) -> ClinicRefDTO:
        allowed = self.clinic_ids(actor)
        if allowed is not None and clinic_id not in allowed:
            raise NotFoundError()
        return _clinic_ref(self._setup.get_clinic(clinic_id))


class HomeFigures:
    """The key figures of the home page for the actor's role and scope (DB-16).

    - Reception: patients registered today and this term, and the diagnosis queue.
    - System administrator and management: the same for every clinic, plus open referrals and
      chairs out of service.
    - Supervisor: for their own clinics, the diagnosis queue, open referrals, chairs out of
      service and the approvals waiting for them (diagnoses and steps).
    """

    def __init__(
        self,
        scope: ReportScope,
        setup: SetupFacade,
        patients: PatientsFacade,
        referrals: ReferralsFacade,
        diagnosis: DiagnosisFacade,
        workcards: WorkcardsFacade,
        clock: Clock,
    ) -> None:
        self._scope = scope
        self._setup = setup
        self._patients = patients
        self._referrals = referrals
        self._diagnosis = diagnosis
        self._workcards = workcards
        self._clock = clock

    def figures(self, actor: Actor) -> HomeFiguresDTO:
        if actor.role == roles.RECEPTION:
            return HomeFiguresDTO(**self._patient_figures(), diagnosis_queue=self._queue(None))
        if self._scope.sees_all(actor):
            return HomeFiguresDTO(
                **self._patient_figures(),
                diagnosis_queue=self._queue(None),
                open_referrals=self._referrals.open_referrals_count(),
                approvals_waiting=self._diagnosis.submitted_count()
                + self._workcards.submitted_steps_count(),
                chairs_out_of_service=self._out_of_service(None),
            )
        if actor.role == roles.SUPERVISOR:
            clinic_ids = sorted(self._scope.clinic_ids(actor) or ())
            return HomeFiguresDTO(
                diagnosis_queue=self._queue(clinic_ids),
                open_referrals=self._referrals.open_referrals_count(clinic_ids=clinic_ids),
                approvals_waiting=self._approvals(actor),
                chairs_out_of_service=self._out_of_service(clinic_ids),
            )
        return HomeFiguresDTO()

    def _patient_figures(self) -> dict:
        today = self._clock.today()
        try:
            term_start = self._setup.current_term().start_date
        except NotFoundError:
            term = None
        else:
            term = self._patients.registered_count(from_day=min(term_start, today), to_day=today)
        return {
            "patients_today": self._patients.registered_count(from_day=today, to_day=today),
            "patients_this_term": term,
        }

    def _queue(self, clinic_ids: Sequence[int] | None) -> int:
        if clinic_ids is not None and not clinic_ids:
            return 0
        return self._patients.waiting_in_queue(clinic_ids=clinic_ids)

    def _approvals(self, actor: Actor) -> int:
        diagnoses = [
            d for d in self._diagnosis.submitted_for(actor) if d.student_id != actor.user_id
        ]
        return len(diagnoses) + self._workcards.steps_waiting_count(actor)

    def _out_of_service(self, clinic_ids: Sequence[int] | None) -> int:
        ids = [c.id for c in self._setup.list_clinics()] if clinic_ids is None else list(clinic_ids)
        return sum(
            1
            for clinic_id in ids
            for chair in self._setup.list_chairs(clinic_id)
            if str(chair.status) == OUT_OF_SERVICE
        )


class _Names:
    """Names of users and courses, read once per report."""

    def __init__(self, accounts: AccountsFacade, academics: AcademicsFacade) -> None:
        self._accounts = accounts
        self._academics = academics
        self._courses: dict[int, Text] = {}

    def users(self, user_ids) -> dict[int, tuple[Text, str]]:
        found = self._accounts.get_users(sorted(set(user_ids)))
        return {
            pk: (Text(u.full_name_ar, u.full_name_en), u.university_id or "")
            for pk, u in found.items()
        }

    def course(self, course_id: int | None) -> Text:
        if course_id is None:
            return Text("")
        if course_id not in self._courses:
            try:
                course = self._academics.get_course(course_id)
            except NotFoundError:
                self._courses[course_id] = Text(f"#{course_id}")
            else:
                self._courses[course_id] = Text(course.name_ar, course.name_en)
        return self._courses[course_id]


class DailyClinicReport:
    """F8: who sat where in the clinic on the day, their attendance and the steps approved
    for them (DB-15)."""

    def __init__(
        self,
        scope: ReportScope,
        setup: SetupFacade,
        scheduling: SchedulingFacade,
        workcards: WorkcardsFacade,
        accounts: AccountsFacade,
        academics: AcademicsFacade,
    ) -> None:
        self._scope = scope
        self._setup = setup
        self._scheduling = scheduling
        self._workcards = workcards
        self._accounts = accounts
        self._academics = academics

    def report(self, actor: Actor, clinic_id: int, day: date) -> DailyClinicReportDTO:
        clinic = self._scope.clinic(actor, clinic_id)
        sessions = {s.id: s for s in self._setup.list_sessions(clinic_id)}
        chairs = {c.id: c.display_name for c in self._setup.list_chairs(clinic_id)}
        assignments = self._scheduling.assignments_on(clinic_id, day)
        steps = Counter(
            s.student_id
            for s in self._workcards.steps_done_on(clinic_id, day)
            if s.student_id is not None
        )
        names = _Names(self._accounts, self._academics)
        users = names.users([a.student_id for a in assignments] + list(steps))

        def person(student_id: int) -> tuple[Text, str]:
            return users.get(student_id, (Text(f"#{student_id}"), ""))

        rows: list[DailyClinicRowDTO] = []
        counted: set[int] = set()
        for a in sorted(
            assignments,
            key=lambda a: (_session_order(sessions.get(a.session_id)), a.chair_id, a.id),
        ):
            name, university_id = person(a.student_id)
            session = sessions.get(a.session_id)
            # A student's steps are shown once, on their first row of the day.
            done = steps.get(a.student_id, 0) if a.student_id not in counted else 0
            counted.add(a.student_id)
            rows.append(
                DailyClinicRowDTO(
                    student_id=a.student_id,
                    student=name,
                    university_id=university_id,
                    course=names.course(a.course_id),
                    session=Text(session.name_ar, session.name_en) if session else None,
                    chair=chairs.get(a.chair_id, f"#{a.chair_id}"),
                    present=a.present,
                    steps_done=done,
                )
            )
        for student_id, done in sorted(steps.items()):
            if student_id in counted:
                continue
            name, university_id = person(student_id)
            rows.append(
                DailyClinicRowDTO(
                    student_id=student_id,
                    student=name,
                    university_id=university_id,
                    course=Text(""),
                    steps_done=done,
                )
            )
        return DailyClinicReportDTO(
            clinic=clinic,
            day=day,
            rows=tuple(rows),
            students=len({r.student_id for r in rows}),
            chairs=len({a.chair_id for a in assignments}),
            sessions=len({a.session_id for a in assignments}),
            present=sum(1 for a in assignments if a.present is True),
            absent=sum(1 for a in assignments if a.present is False),
            steps_done=sum(steps.values()),
        )


def _session_order(session) -> tuple:
    return (session.order, session.start_time) if session else (10**6, None)


class ChairStatusReport:
    """F6/F18: each chair of the clinic on the day, what the morning and afternoon rounds
    found and the faults reported (DB-15)."""

    def __init__(
        self,
        scope: ReportScope,
        setup: SetupFacade,
        maintenance: MaintenanceFacade,
        accounts: AccountsFacade,
    ) -> None:
        self._scope = scope
        self._setup = setup
        self._maintenance = maintenance
        self._accounts = accounts

    def report(self, actor: Actor, clinic_id: int, day: date) -> ChairStatusReportDTO:
        clinic = self._scope.clinic(actor, clinic_id)
        chairs = self._setup.list_chairs(clinic_id)
        rounds = {str(r.kind): r for r in self._maintenance.rounds_on(clinic_id, day)}
        tickets = self._maintenance.tickets_opened_on(clinic_id, day)
        categories: dict[int, Text] = {}

        def category(category_id: int) -> Text:
            if category_id not in categories:
                try:
                    found = self._setup.get_fault_category(category_id)
                except NotFoundError:
                    categories[category_id] = Text(f"#{category_id}")
                else:
                    categories[category_id] = Text(found.name_ar, found.name_en)
            return categories[category_id]

        rows = []
        for chair in chairs:
            notes = [
                check.note
                for kind in (MORNING, AFTERNOON)
                if kind in rounds
                for check in rounds[kind].checks
                if check.chair_id == chair.id and not check.ok and check.note
            ]
            rows.append(
                ChairStatusRowDTO(
                    chair_id=chair.id,
                    chair=chair.display_name,
                    morning=_result(rounds.get(MORNING), chair.id),
                    afternoon=_result(rounds.get(AFTERNOON), chair.id),
                    notes="; ".join(notes),
                    faults=tuple(
                        FaultDTO(t.id, category(t.category_id), str(t.status), t.blocks_chair)
                        for t in tickets
                        if t.chair_id == chair.id
                    ),
                    in_service=str(chair.status) != OUT_OF_SERVICE,
                    status_reason=chair.status_reason,
                )
            )
        technicians = self._accounts.get_users(sorted({r.by_id for r in rounds.values()}))
        summaries = tuple(
            RoundSummaryDTO(
                kind=kind,
                technician=(
                    Text(technicians[r.by_id].full_name_ar, technicians[r.by_id].full_name_en)
                    if r.by_id in technicians
                    else Text(f"#{r.by_id}")
                ),
                submitted_at=r.submitted_at,
                failed_checks=r.failed_checks,
                late=r.late,
            )
            for kind in (MORNING, AFTERNOON)
            if (r := rounds.get(kind)) is not None
        )
        return ChairStatusReportDTO(
            clinic=clinic,
            day=day,
            rounds=summaries,
            rows=tuple(rows),
            faults_reported=len(tickets),
            out_of_service=sum(1 for row in rows if not row.in_service),
        )


def _result(round_, chair_id: int) -> CheckResult:
    if round_ is None:
        return CheckResult.NOT_CHECKED
    checks = [c for c in round_.checks if c.chair_id == chair_id]
    if not checks:
        return CheckResult.NOT_CHECKED
    return CheckResult.OK if all(c.ok for c in checks) else CheckResult.FAULT


class ReferralStatistics:
    """Referrals received and sent per diagnosis and treatment clinic over a period, by
    status, with the average days to accept (DB-15)."""

    def __init__(
        self, scope: ReportScope, setup: SetupFacade, referrals: ReferralsFacade, clock: Clock
    ) -> None:
        self._scope = scope
        self._setup = setup
        self._referrals = referrals
        self._clock = clock

    def default_period(self) -> tuple[date, date]:
        """The current term up to today, or the last 30 days when no term is current."""
        today = self._clock.today()
        try:
            start = self._setup.current_term().start_date
        except NotFoundError:
            start = today - timedelta(days=DEFAULT_PERIOD_DAYS)
        return min(start, today), today

    def statistics(
        self, actor: Actor, from_day: date, to_day: date, *, clinic_id: int | None = None
    ) -> ReferralStatsDTO:
        clinics = (
            [self._scope.clinic(actor, clinic_id)]
            if clinic_id is not None
            else self._scope.clinics(actor, types=(DIAGNOSIS, TREATMENT))
        )
        ids = [c.id for c in clinics]
        found = (
            self._referrals.referrals_sent_between(from_day=from_day, to_day=to_day, clinic_ids=ids)
            if ids
            else ()
        )
        rows = []
        for clinic in clinics:
            received = [r for r in found if r.to_clinic_id == clinic.id]
            counts = Counter(str(r.status) for r in received)
            waits = [
                (r.accepted_at - r.sent_at).total_seconds() / 86400
                for r in received
                if r.accepted_at is not None
            ]
            rows.append(
                ReferralStatsRowDTO(
                    clinic=clinic,
                    received=len(received),
                    sent=sum(1 for r in found if r.from_clinic_id == clinic.id),
                    by_status=tuple((s, counts.get(s, 0)) for s in REFERRAL_STATUSES),
                    average_days_to_accept=round(sum(waits) / len(waits), 1) if waits else None,
                )
            )
        return ReferralStatsDTO(from_day, to_day, REFERRAL_STATUSES, tuple(rows))
