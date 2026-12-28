"""Scope of the patient reads (design section 8) and the patients facade, with fakes."""

from dataclasses import replace
from datetime import date, timedelta

import pytest

from apps.academics.application.dtos import EnrollmentDTO
from apps.accounts.testing import InMemoryAccountsFacade
from apps.core.domain.errors import NotFoundError
from apps.diagnosis.application.dtos import MedicalAlertDTO
from apps.patients.application.dtos import AssignmentPurpose, PatientScope, QueueStatus
from apps.patients.application.services import AssignFromQueueCommand

from .helpers import (
    ADMIN,
    DIAG_COURSE,
    DIAGNOSIS_CLINIC,
    ENDO_CLINIC,
    ENDO_STUDENT,
    LONE_STUDENT,
    MANAGEMENT,
    OTHER_DIAGNOSIS_CLINIC,
    OTHER_SUPERVISOR,
    RECEPTION,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    TECHNICIAN,
    TERM,
)

ALERT = MedicalAlertDTO(5, "يتناول مميعات الدم", "Takes anticoagulants")


class TestResolveScope:
    @pytest.mark.parametrize("actor", [ADMIN, MANAGEMENT, RECEPTION], ids=lambda a: a.role)
    def test_front_office_roles_see_every_patient(self, fakes, actor):
        assert fakes.scopes().for_actor(actor) == PatientScope(everything=True)

    def test_a_student_sees_their_own(self, fakes):
        assert fakes.scopes().for_actor(STUDENT_ACTOR) == PatientScope(student_id=STUDENT)

    def test_a_supervisor_by_clinic(self, fakes):
        scope = fakes.scopes().for_actor(SUPERVISOR)

        assert scope.clinic_ids == {DIAGNOSIS_CLINIC}
        assert scope.student_ids == {STUDENT}

    def test_a_supervisor_by_course(self, fakes):
        scope = fakes.scopes().for_actor(OTHER_SUPERVISOR)

        assert scope.clinic_ids == {ENDO_CLINIC}
        assert scope.student_ids == {ENDO_STUDENT}

    def test_a_technician_sees_no_patient(self, fakes):
        assert fakes.scopes().for_actor(TECHNICIAN).is_empty


class TestPatientQueries:
    def test_us10_a_student_sees_only_patients_assigned_to_them(self, fakes):
        mine, entry = fakes.queued()
        fakes.patient(national_id="2", phone="")
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry, STUDENT))

        page = fakes.queries().search(STUDENT_ACTOR)

        assert [p.id for p in page.items] == [mine]

    def test_a_student_gets_404_on_a_patient_not_assigned_to_them(self, fakes):
        other = fakes.patient()

        with pytest.raises(NotFoundError):
            fakes.queries().get(STUDENT_ACTOR, other)
        with pytest.raises(NotFoundError):
            fakes.queries().record(STUDENT_ACTOR, other)

    def test_a_supervisor_sees_the_patients_of_their_queue_and_students(self, fakes):
        queued, _entry = fakes.queued()
        elsewhere, _ = fakes.queued(OTHER_DIAGNOSIS_CLINIC, national_id="2", phone="")
        treated = fakes.patient(national_id="3", phone="")
        fakes.facade().ensure_assignment(treated, STUDENT, AssignmentPurpose.TREATMENT)

        ids = {p.id for p in fakes.queries().search(SUPERVISOR).items}

        assert ids == {queued, treated}
        with pytest.raises(NotFoundError):
            fakes.queries().get(SUPERVISOR, elsewhere)

    def test_reception_sees_every_patient(self, fakes):
        fakes.patient()
        fakes.patient(national_id="2", phone="")

        assert fakes.queries().search(RECEPTION).total == 2

    def test_a_technician_sees_none(self, fakes):
        fakes.patient()

        assert fakes.queries().search(TECHNICIAN).total == 0

    def test_search_by_each_key(self, fakes):
        first = fakes.patient(full_name="أسامة الحمصي", national_id="0101", phone="0944 555 666")
        fakes.patient(full_name="رنا", national_id="0202", phone="0911 000 000")
        queries = fakes.queries()

        for text in ("2026-000001", "000001", "0101", "اسامه", "الحِمصي", "555666", "٠٩٤٤"):
            assert [p.id for p in queries.search(RECEPTION, text).items] == [first], text

    def test_pages(self, fakes):
        for n in range(5):
            fakes.patient(national_id=str(n), phone="")

        page = fakes.queries().search(RECEPTION, page=2, page_size=2)

        assert page.total == 5
        assert [p.file_no for p in page.items] == ["2026-000003", "2026-000002"]

    def test_the_record_shows_the_alerts_and_assignments(self, fakes):
        patient_id, entry = fakes.queued()
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry, STUDENT))
        fakes.diagnosis.add_alert(patient_id, ALERT)

        record = fakes.queries().record(STUDENT_ACTOR, patient_id)

        assert record.alerts == (ALERT,)
        assert [a.student_id for a in record.assignments] == [STUDENT]

    def test_p1_17_the_record_names_each_assignments_student(self, fakes, monkeypatch):
        patient_id, entry = fakes.queued()
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry, STUDENT))
        reads = []
        batch = fakes.accounts.get_users

        def counted(ids):
            reads.append(sorted(ids))
            return batch(ids)

        monkeypatch.setattr(fakes.accounts, "get_users", counted)

        record = fakes.queries().record(STUDENT_ACTOR, patient_id)

        assert [
            (a.student_id, a.student_name_ar, a.student_name_en) for a in record.assignments
        ] == [(STUDENT, "سامر", "سامر")]
        assert reads == [[STUDENT]]

    def test_p1_17_a_missing_student_gives_empty_names(self, fakes):
        patient_id, entry = fakes.queued()
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry, STUDENT))
        fakes.accounts = InMemoryAccountsFacade()

        [assignment] = fakes.queries().record(STUDENT_ACTOR, patient_id).assignments

        assert (assignment.student_name_ar, assignment.student_name_en) == ("", "")

    def test_reception_never_gets_the_alerts(self, fakes):
        patient_id = fakes.patient()
        fakes.diagnosis.add_alert(patient_id, ALERT)

        assert fakes.queries().record(RECEPTION, patient_id).alerts == ()

    def test_st03_the_list_carries_each_patients_alerts(self, fakes):
        """P1.4: the alerts of a page are read in one call, for the app to show first."""
        with_alert = fakes.patient()
        without = fakes.patient(national_id="2", phone="")
        fakes.diagnosis.add_alert(with_alert, ALERT)

        page = fakes.queries().search(ADMIN)

        assert {p.id for p in page.items} == {with_alert, without}
        assert page.alerts == {with_alert: (ALERT,)}
        assert fakes.queries().search(RECEPTION).alerts == {}


class TestQueueQueries:
    def test_us10_a_supervisor_sees_the_waiting_patients_of_their_clinics(self, fakes):
        mine, _ = fakes.queued()
        fakes.queued(OTHER_DIAGNOSIS_CLINIC, national_id="2", phone="")
        _assigned, entry = fakes.queued(national_id="3", phone="")
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry, STUDENT))

        waiting = fakes.queue_queries().waiting(SUPERVISOR)

        assert [e.patient.id for e in waiting] == [mine]

    def test_a_clinic_outside_scope_gives_nothing(self, fakes):
        fakes.queued(OTHER_DIAGNOSIS_CLINIC)

        assert fakes.queue_queries().waiting(SUPERVISOR, clinic_id=OTHER_DIAGNOSIS_CLINIC) == ()

    def test_reception_sees_todays_queue_with_each_status(self, fakes):
        fakes.clock.set(fakes.clock.now() - timedelta(days=1))
        fakes.queued(national_id="0", phone="")
        fakes.clock.advance(days=1)
        _first, entry = fakes.queued()
        fakes.queued(OTHER_DIAGNOSIS_CLINIC, national_id="2", phone="")
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry, STUDENT))

        today = fakes.queue_queries().today(RECEPTION)

        assert [e.status for e in today] == [QueueStatus.ASSIGNED, QueueStatus.WAITING]

    def test_a_student_sees_no_queue(self, fakes):
        fakes.queued()

        assert fakes.queue_queries().waiting(STUDENT_ACTOR) == ()

    def test_get_outside_scope_is_not_found(self, fakes):
        _patient, entry = fakes.queued(OTHER_DIAGNOSIS_CLINIC)

        with pytest.raises(NotFoundError):
            fakes.queue_queries().get(SUPERVISOR, entry)
        assert fakes.queue_queries().get(RECEPTION, entry).id == entry


class TestFacade:
    def test_summary(self, fakes):
        patient_id = fakes.patient()

        summary = fakes.facade().get_patient_summary(patient_id)

        assert (summary.file_no, summary.full_name) == ("2026-000001", "أحمد محمد العلي")
        with pytest.raises(NotFoundError):
            fakes.facade().get_patient_summary(99)

    def test_summaries_by_id_skip_unknown_and_deactivated_patients(self, fakes):
        first = fakes.patient()
        second = fakes.patient(full_name="سامر حداد", national_id="2", phone="0944 000 000")
        gone = fakes.patient(full_name="ليلى", national_id="3", phone="0955 000 000")
        row = fakes.store.patient_rows[gone]
        row.dto = replace(row.dto, is_active=False)

        summaries = fakes.facade().get_patient_summaries([second, first, 99, gone, first])

        assert sorted(summaries) == [first, second]
        assert summaries[first].full_name == "أحمد محمد العلي"
        assert (summaries[second].file_no, summaries[second].full_name) == (
            "2026-000002",
            "سامر حداد",
        )

    def test_summaries_of_no_patients(self, fakes):
        fakes.patient()

        assert fakes.facade().get_patient_summaries([]) == {}

    def test_ensure_assignment_is_safe_to_call_twice(self, fakes):
        patient_id = fakes.patient()
        facade = fakes.facade()

        first = facade.ensure_assignment(
            patient_id, STUDENT, AssignmentPurpose.TREATMENT, case_id=3
        )
        second = facade.ensure_assignment(
            patient_id, STUDENT, AssignmentPurpose.TREATMENT, case_id=3
        )
        other_case = facade.ensure_assignment(
            patient_id, STUDENT, AssignmentPurpose.TREATMENT, case_id=4
        )

        assert first == second
        assert other_case.id != first.id
        assert facade.has_active_assignment(patient_id, STUDENT)
        assert facade.has_active_assignment(
            patient_id, STUDENT, purpose=AssignmentPurpose.TREATMENT
        )
        assert not facade.has_active_assignment(
            patient_id, STUDENT, purpose=AssignmentPurpose.DIAGNOSIS
        )

    def test_ensure_assignment_of_a_missing_patient(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.facade().ensure_assignment(99, STUDENT, AssignmentPurpose.DIAGNOSIS)

    def test_end_assignments_by_filter(self, fakes):
        patient_id = fakes.patient()
        facade = fakes.facade()
        facade.ensure_assignment(patient_id, STUDENT, AssignmentPurpose.DIAGNOSIS)
        facade.ensure_assignment(patient_id, STUDENT, AssignmentPurpose.TREATMENT, case_id=3)

        ended = facade.end_assignments(patient_id, purpose=AssignmentPurpose.DIAGNOSIS)

        assert [(a.purpose, a.active) for a in ended] == [(AssignmentPurpose.DIAGNOSIS, False)]
        assert ended[0].ended_at == fakes.clock.now()
        assert facade.end_assignments(patient_id, case_id=3)[0].case_id == 3
        assert not facade.has_active_assignment(patient_id, STUDENT)

    def test_can_read_patient_follows_the_scope(self, fakes):
        patient_id = fakes.patient()
        facade = fakes.facade()

        assert facade.can_read_patient(RECEPTION, patient_id)
        assert not facade.can_read_patient(STUDENT_ACTOR, patient_id)
        facade.ensure_assignment(patient_id, STUDENT, AssignmentPurpose.DIAGNOSIS)
        assert facade.can_read_patient(STUDENT_ACTOR, patient_id)
        assert facade.can_read_patient(SUPERVISOR, patient_id)  # their student's patient
        assert not facade.can_read_patient(OTHER_SUPERVISOR, patient_id)

    def test_p14_the_queue_entry_of_a_diagnosis_and_its_end(self, fakes):
        patient_id, entry_id = fakes.queued()
        facade = fakes.facade()
        assert facade.diagnosis_queue_entry(patient_id) is None  # still waiting

        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))
        entry = facade.diagnosis_queue_entry(patient_id)
        assert (entry.id, entry.clinic_id) == (entry_id, DIAGNOSIS_CLINIC)

        [done] = facade.complete_queue_entries(patient_id)

        assert (done.id, done.status) == (entry_id, QueueStatus.DONE)
        assert facade.diagnosis_queue_entry(patient_id) is None
        assert facade.complete_queue_entries(patient_id) == ()
        assert fakes.audit.entries[-1].action == "done"

    def test_counts(self, fakes):
        fakes.queued()
        fakes.queued(OTHER_DIAGNOSIS_CLINIC, national_id="2", phone="")
        facade = fakes.facade()
        today = fakes.clock.today()

        assert facade.registered_count(from_day=today, to_day=today) == 2
        assert facade.registered_count(from_day=date(2026, 1, 1), to_day=date(2026, 1, 2)) == 0
        assert facade.waiting_in_queue() == 2
        assert facade.waiting_in_queue(clinic_ids=[DIAGNOSIS_CLINIC]) == 1
        assert facade.waiting_in_queue(clinic_ids=[]) == 0


class TestStudentChoices:
    """The students a supervisor chooses from on the dashboard (DB-21)."""

    def test_for_a_queue_the_students_of_the_clinics_courses_with_their_progress(self, fakes):
        fakes.academics.progress[1] = 2

        found = fakes.student_choices().for_queue(SUPERVISOR, DIAGNOSIS_CLINIC)

        assert [(s.id, s.name_ar, s.university_id, s.completed) for s in found] == [
            (STUDENT, "سامر", str(STUDENT), 2)
        ]

    def test_none_for_another_clinic_or_role(self, fakes):
        choices = fakes.student_choices()

        assert choices.for_queue(OTHER_SUPERVISOR, DIAGNOSIS_CLINIC) == ()
        assert choices.for_queue(RECEPTION, DIAGNOSIS_CLINIC) == ()

    def test_for_a_transfer_who_has_the_patient_and_who_may_take_them(self, fakes):
        fakes.academics.add_enrollment(EnrollmentDTO(3, LONE_STUDENT, DIAG_COURSE, TERM))
        patient_id, entry_id = fakes.queued()
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        found = fakes.student_choices().for_transfer(SUPERVISOR, patient_id)

        assert [s.id for s in found.current] == [STUDENT]
        assert [s.id for s in found.others] == [LONE_STUDENT]
