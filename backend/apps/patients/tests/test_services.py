"""The patients use cases with in-memory fakes of every port: the allowed path, each guard
(by its code) and the permission scope."""

from datetime import date

import pytest

from apps.academics.application.dtos import EnrollmentDTO, SupervisorScopeDTO
from apps.core.application.dtos import NotificationTarget
from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.diagnosis.application.dtos import DiagnosisStatus, DiagnosisSummaryDTO
from apps.patients.application.dtos import AssignmentPurpose, QueueStatus
from apps.patients.application.services import (
    AssignFromQueueCommand,
    CancelQueueEntryCommand,
    EditPatientDetailsCommand,
    RegisterPatientCommand,
    SendToQueueCommand,
    TransferPatientCommand,
)
from apps.workcards.application.dtos import CaseDTO, CaseStatus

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
    details,
)

NOT_FRONT_DESK = [MANAGEMENT, SUPERVISOR, STUDENT_ACTOR]


# --- Register (US-09, DB-08) --------------------------------------------------------------------


class TestRegisterPatient:
    def test_us09_the_file_number_is_generated(self, fakes):
        patient = fakes.register().execute(RECEPTION, RegisterPatientCommand(details()))

        assert patient.file_no == "2026-000001"
        assert patient.full_name == "أحمد محمد العلي"
        assert fakes.audit.actions() == ["create"]
        assert fakes.audit.entries[0].user_id == RECEPTION.user_id
        assert fakes.uow.commits == 1

    def test_us09_file_numbers_are_unique_and_sequential(self, fakes):
        numbers = [
            fakes.register()
            .execute(RECEPTION, RegisterPatientCommand(details(national_id=str(n), phone="")))
            .file_no
            for n in range(1, 4)
        ]

        assert numbers == ["2026-000001", "2026-000002", "2026-000003"]

    def test_the_numbers_start_again_each_year(self, fakes):
        fakes.patient()
        fakes.clock.set(fakes.clock.now().replace(year=2027, month=1, day=2))

        patient = fakes.register().execute(
            RECEPTION, RegisterPatientCommand(details(national_id="9", phone=""))
        )

        assert patient.file_no == "2027-000001"

    def test_the_system_administrator_registers_too(self, fakes):
        assert fakes.register().execute(ADMIN, RegisterPatientCommand(details())).id

    @pytest.mark.parametrize("actor", NOT_FRONT_DESK, ids=lambda a: a.role)
    def test_other_roles_are_refused(self, fakes, actor):
        with pytest.raises(AccessDeniedError):
            fakes.register().execute(actor, RegisterPatientCommand(details()))

    def test_us09_a_matching_national_id_blocks_saving(self, fakes):
        fakes.patient(national_id="01020304050")

        with pytest.raises(ConflictError) as error:
            fakes.register().execute(
                RECEPTION,
                RegisterPatientCommand(
                    details(full_name="شخص آخر", national_id="٠١٠٢٠٣٠٤٠٥٠", phone=""),
                    confirm_duplicate=True,  # confirming does not help
                ),
            )

        assert error.value.code == "duplicate_national_id"
        assert error.value.details == {"field": "national_id", "file_no": "2026-000001"}
        assert len(fakes.store.patient_rows) == 1

    def test_us09_a_matching_name_and_phone_warns(self, fakes):
        fakes.patient(full_name="أحمد العلي", phone="0933 123 456", national_id=None)

        with pytest.raises(ConflictError) as error:
            fakes.register().execute(
                RECEPTION,
                RegisterPatientCommand(
                    details(full_name="احمد  العلي", phone="٠٩٣٣١٢٣٤٥٦", national_id=None)
                ),
            )

        assert error.value.code == "possible_duplicate"
        assert error.value.details["matches"] == ["2026-000001"]
        assert len(fakes.store.patient_rows) == 1

    def test_us09_the_user_confirms_the_warning(self, fakes):
        fakes.patient(full_name="أحمد العلي", national_id=None)

        patient = fakes.register().execute(
            RECEPTION,
            RegisterPatientCommand(
                details(full_name="أحمد العلي", national_id=None), confirm_duplicate=True
            ),
        )

        assert patient.file_no == "2026-000002"

    def test_the_same_name_with_another_phone_does_not_warn(self, fakes):
        fakes.patient(full_name="أحمد العلي", national_id=None)

        patient = fakes.register().execute(
            RECEPTION,
            RegisterPatientCommand(
                details(full_name="أحمد العلي", national_id=None, phone="0112223344")
            ),
        )

        assert patient.id

    def test_an_invalid_detail_is_refused_before_a_number_is_taken(self, fakes):
        with pytest.raises(DomainError) as error:
            fakes.register().execute(RECEPTION, RegisterPatientCommand(details(full_name="")))

        assert error.value.code == "full_name_required"
        assert fakes.store.counters == {}


# --- Edit details (DB-11) -------------------------------------------------------------------------


class TestEditPatientDetails:
    def test_details_change_and_the_change_is_audited(self, fakes):
        patient_id = fakes.patient()

        patient = fakes.edit().execute(
            RECEPTION, EditPatientDetailsCommand(patient_id, details(address="حلب"))
        )

        assert patient.address == "حلب"
        assert patient.file_no == "2026-000001"
        assert fakes.audit.entries[-1].action == "update"
        assert fakes.audit.entries[-1].changes == {"address": {"old": "دمشق", "new": "حلب"}}

    def test_nothing_changed_writes_nothing(self, fakes):
        patient_id = fakes.patient()

        fakes.edit().execute(RECEPTION, EditPatientDetailsCommand(patient_id, details()))

        assert fakes.audit.actions() == ["create"]

    def test_a_national_id_of_another_patient_is_refused(self, fakes):
        fakes.patient(national_id="111")
        patient_id = fakes.patient(national_id="222", phone="")

        with pytest.raises(ConflictError) as error:
            fakes.edit().execute(
                RECEPTION, EditPatientDetailsCommand(patient_id, details(national_id="111"))
            )

        assert error.value.code == "duplicate_national_id"

    def test_keeping_its_own_name_and_phone_does_not_warn(self, fakes):
        fakes.patient(national_id="111")
        second = fakes.register().execute(
            RECEPTION,
            RegisterPatientCommand(details(national_id="222"), confirm_duplicate=True),
        )

        patient = fakes.edit().execute(
            RECEPTION, EditPatientDetailsCommand(second.id, details(national_id="222", job="x"))
        )

        assert patient.job == "x"

    def test_a_new_name_matching_another_patient_warns(self, fakes):
        fakes.patient(full_name="سامر", national_id="111")
        patient_id = fakes.patient(full_name="رامي", national_id="222")

        with pytest.raises(ConflictError) as error:
            fakes.edit().execute(
                RECEPTION,
                EditPatientDetailsCommand(patient_id, details(full_name="سامر", national_id="222")),
            )

        assert error.value.code == "possible_duplicate"

    def test_a_missing_patient_is_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.edit().execute(RECEPTION, EditPatientDetailsCommand(99, details()))

    @pytest.mark.parametrize("actor", NOT_FRONT_DESK, ids=lambda a: a.role)
    def test_other_roles_are_refused(self, fakes, actor):
        patient_id = fakes.patient()

        with pytest.raises(AccessDeniedError):
            fakes.edit().execute(actor, EditPatientDetailsCommand(patient_id, details()))


# --- Send to the diagnosis queue (DB-09) ---------------------------------------------------------


class TestSendToDiagnosisQueue:
    def test_us09_the_patient_waits_in_the_diagnosis_clinic(self, fakes):
        patient_id = fakes.patient()

        entry = fakes.send().execute(RECEPTION, SendToQueueCommand(patient_id, DIAGNOSIS_CLINIC))

        assert entry.status == QueueStatus.WAITING
        assert entry.clinic_id == DIAGNOSIS_CLINIC
        assert entry.patient.id == patient_id
        assert fakes.audit.actions()[-1] == "send_to_queue"

    def test_only_one_waiting_entry_per_patient(self, fakes):
        patient_id, entry_id = fakes.queued()

        with pytest.raises(ConflictError) as error:
            fakes.send().execute(RECEPTION, SendToQueueCommand(patient_id, OTHER_DIAGNOSIS_CLINIC))

        assert error.value.code == "already_waiting"
        assert error.value.details["entry_id"] == entry_id

    def test_a_patient_can_wait_again_once_assigned(self, fakes):
        patient_id, entry_id = fakes.queued()
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        entry = fakes.send().execute(RECEPTION, SendToQueueCommand(patient_id, DIAGNOSIS_CLINIC))

        assert entry.id != entry_id

    def test_only_a_diagnosis_clinic_takes_patients(self, fakes):
        patient_id = fakes.patient()

        with pytest.raises(DomainError) as error:
            fakes.send().execute(RECEPTION, SendToQueueCommand(patient_id, ENDO_CLINIC))

        assert error.value.code == "not_a_diagnosis_clinic"

    def test_a_missing_clinic_or_patient_is_not_found(self, fakes):
        patient_id = fakes.patient()

        with pytest.raises(NotFoundError):
            fakes.send().execute(RECEPTION, SendToQueueCommand(patient_id, 999))
        with pytest.raises(NotFoundError):
            fakes.send().execute(RECEPTION, SendToQueueCommand(999, DIAGNOSIS_CLINIC))

    @pytest.mark.parametrize("actor", NOT_FRONT_DESK, ids=lambda a: a.role)
    def test_other_roles_are_refused(self, fakes, actor):
        patient_id = fakes.patient()

        with pytest.raises(AccessDeniedError):
            fakes.send().execute(actor, SendToQueueCommand(patient_id, DIAGNOSIS_CLINIC))


# --- Assign from the queue (US-10, SV-03) -------------------------------------------------------


class TestCancelQueueEntry:
    """DB-20: a patient who leaves before being seen is taken out of the queue."""

    @pytest.mark.parametrize("actor", [RECEPTION, ADMIN, SUPERVISOR], ids=lambda a: a.role)
    def test_the_entry_is_cancelled_with_the_reason(self, fakes, actor):
        _patient_id, entry_id = fakes.queued()

        entry = fakes.cancel().execute(actor, CancelQueueEntryCommand(entry_id, "  غادر المريض "))

        assert entry.status == QueueStatus.CANCELLED
        assert entry.cancel_reason == "غادر المريض"
        assert entry.cancelled_at == fakes.clock.now()
        assert fakes.queue_queries().waiting(RECEPTION) == ()
        logged = fakes.audit.entries[-1]
        assert (logged.action, logged.user_id) == ("cancel", actor.user_id)
        assert logged.changes["cancel_reason"] == {"old": None, "new": "غادر المريض"}

    def test_the_patient_can_be_sent_again_at_once(self, fakes):
        patient_id, entry_id = fakes.queued()
        fakes.cancel().execute(RECEPTION, CancelQueueEntryCommand(entry_id, "غادر"))

        entry = fakes.send().execute(RECEPTION, SendToQueueCommand(patient_id, DIAGNOSIS_CLINIC))

        assert entry.status == QueueStatus.WAITING
        assert entry.id != entry_id

    def test_a_supervisor_of_another_clinic_is_refused(self, fakes):
        _patient_id, entry_id = fakes.queued()

        with pytest.raises(NotFoundError):
            fakes.cancel().execute(OTHER_SUPERVISOR, CancelQueueEntryCommand(entry_id, "غادر"))

        assert fakes.store.queue.get(entry_id).status == QueueStatus.WAITING

    @pytest.mark.parametrize("actor", [MANAGEMENT, STUDENT_ACTOR, TECHNICIAN], ids=lambda a: a.role)
    def test_other_roles_are_refused(self, fakes, actor):
        _patient_id, entry_id = fakes.queued()

        with pytest.raises(AccessDeniedError):
            fakes.cancel().execute(actor, CancelQueueEntryCommand(entry_id, "غادر"))

    def test_a_missing_entry_is_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.cancel().execute(RECEPTION, CancelQueueEntryCommand(999, "غادر"))

    @pytest.mark.parametrize(
        ("reason", "code"), [("   ", "reason_required"), ("x" * 501, "reason_too_long")]
    )
    def test_the_reason_is_checked(self, fakes, reason, code):
        _patient_id, entry_id = fakes.queued()

        with pytest.raises(DomainError) as error:
            fakes.cancel().execute(RECEPTION, CancelQueueEntryCommand(entry_id, reason))

        assert error.value.code == code
        assert error.value.details["field"] == "reason"

    def test_only_a_waiting_entry_can_be_cancelled(self, fakes):
        _patient_id, assigned = fakes.queued()
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(assigned, STUDENT))
        _patient_id, cancelled = fakes.queued(national_id="2", phone="")
        fakes.cancel().execute(RECEPTION, CancelQueueEntryCommand(cancelled, "غادر"))

        for entry_id in (assigned, cancelled):
            with pytest.raises(ConflictError) as error:
                fakes.cancel().execute(RECEPTION, CancelQueueEntryCommand(entry_id, "غادر"))
            assert error.value.code == "queue_entry_not_waiting"

    def test_a_cancelled_patient_cannot_be_assigned(self, fakes):
        _patient_id, entry_id = fakes.queued()
        fakes.cancel().execute(RECEPTION, CancelQueueEntryCommand(entry_id, "غادر"))

        with pytest.raises(ConflictError):
            fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))


class TestAssignFromQueue:
    def test_us10_the_patient_appears_in_the_students_list(self, fakes):
        patient_id, entry_id = fakes.queued()

        entry = fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        assert entry.status == QueueStatus.ASSIGNED
        assert entry.assigned_student_id == STUDENT
        assert [p.id for p in fakes.queries().search(STUDENT_ACTOR).items] == [patient_id]
        assignment = fakes.store.assignments.active(patient_id)[0]
        assert (assignment.student_id, assignment.purpose) == (STUDENT, AssignmentPurpose.DIAGNOSIS)
        assert fakes.audit.actions()[-1] == "assign"

    def test_sys03_the_student_is_notified_after_the_commit(self, fakes):
        patient_id, entry_id = fakes.queued()

        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        [sent] = fakes.notifier.sent
        assert (sent.recipient_ids, sent.type) == ((STUDENT,), "patient_assigned")
        assert sent.target == NotificationTarget("patient", patient_id)

    def test_a_refused_assignment_notifies_nobody(self, fakes):
        _patient_id, entry_id = fakes.queued()

        with pytest.raises(NotFoundError):
            fakes.assign().execute(OTHER_SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        assert fakes.notifier.sent == []

    def test_a_supervisor_by_course_works_in_the_clinic_of_the_course(self, fakes):
        _patient_id, entry_id = fakes.queued()
        fakes.academics.set_scope(
            SupervisorScopeDTO(OTHER_SUPERVISOR.user_id, course_ids=frozenset({DIAG_COURSE}))
        )

        entry = fakes.assign().execute(OTHER_SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        assert entry.assigned_student_id == STUDENT

    def test_a_supervisor_outside_the_diagnosis_clinic_is_refused(self, fakes):
        _patient_id, entry_id = fakes.queued()

        with pytest.raises(NotFoundError):
            fakes.assign().execute(OTHER_SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        assert fakes.store.assignment_rows == {}

    def test_a_queue_of_another_diagnosis_clinic_is_out_of_scope(self, fakes):
        _patient_id, entry_id = fakes.queued(OTHER_DIAGNOSIS_CLINIC)

        with pytest.raises(NotFoundError):
            fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

    @pytest.mark.parametrize("actor", [ADMIN, RECEPTION, MANAGEMENT, STUDENT_ACTOR])
    def test_only_a_supervisor_assigns(self, fakes, actor):
        _patient_id, entry_id = fakes.queued()

        with pytest.raises(AccessDeniedError):
            fakes.assign().execute(actor, AssignFromQueueCommand(entry_id, STUDENT))

    def test_an_entry_already_assigned_is_refused(self, fakes):
        _patient_id, entry_id = fakes.queued()
        fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        with pytest.raises(ConflictError) as error:
            fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))

        assert error.value.code == "queue_entry_not_waiting"

    def test_the_student_must_be_enrolled_in_a_course_of_the_clinic(self, fakes):
        _patient_id, entry_id = fakes.queued()

        for student in (ENDO_STUDENT, LONE_STUDENT):
            with pytest.raises(DomainError) as error:
                fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, student))
            assert error.value.code == "student_not_in_clinic"

    def test_the_student_must_be_a_student(self, fakes):
        _patient_id, entry_id = fakes.queued()

        with pytest.raises(DomainError) as error:
            fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, SUPERVISOR.user_id))

        assert error.value.code == "not_a_student"

    def test_a_missing_entry_is_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(999, STUDENT))


# --- Transfer (SV-09, US-17) ---------------------------------------------------------------------


@pytest.fixture
def assigned(fakes):
    """A patient assigned to STUDENT for diagnosis, with an open case of theirs."""
    patient_id, entry_id = fakes.queued()
    fakes.assign().execute(SUPERVISOR, AssignFromQueueCommand(entry_id, STUDENT))
    fakes.workcards.cases[7] = CaseDTO(7, 1, STUDENT, patient_id, 30, ENDO_CLINIC, CaseStatus.OPEN)
    fakes.academics.add_enrollment(EnrollmentDTO(3, LONE_STUDENT, DIAG_COURSE, TERM))
    return patient_id


class TestTransferPatient:
    def test_sv09_the_old_assignment_ends_and_the_reason_is_recorded(self, fakes, assigned):
        transfer = fakes.transfer().execute(
            SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "  الطالب مريض ")
        )

        assert (transfer.from_student_id, transfer.to_student_id) == (STUDENT, LONE_STUDENT)
        assert transfer.reason == "الطالب مريض"
        assert transfer.moved_case_ids == (7,)
        assert transfer.at == fakes.clock.now()
        active = fakes.store.assignments.active(assigned)
        assert [(a.student_id, a.purpose) for a in active] == [
            (LONE_STUDENT, AssignmentPurpose.DIAGNOSIS)
        ]
        assert fakes.workcards.transfers == [(assigned, STUDENT, LONE_STUDENT)]
        assert fakes.audit.actions()[-1] == "transfer"

    def test_sv09_the_diagnosis_in_progress_moves_with_the_patient(self, fakes, assigned):
        fakes.diagnosis.add_diagnosis(
            DiagnosisSummaryDTO(4, assigned, STUDENT, 1, DiagnosisStatus.DRAFT, 1)
        )

        fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "r"))

        assert fakes.diagnosis.diagnoses[4].student_id == LONE_STUDENT
        assert fakes.diagnosis.transfers == [(4, STUDENT, LONE_STUDENT, SUPERVISOR.user_id)]
        assert fakes.audit.entries[-1].changes["moved_diagnosis_id"] == {"old": None, "new": 4}

    def test_an_approved_diagnosis_does_not_move(self, fakes, assigned):
        fakes.diagnosis.add_diagnosis(
            DiagnosisSummaryDTO(4, assigned, STUDENT, 1, DiagnosisStatus.APPROVED, 1)
        )

        fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "r"))

        assert fakes.diagnosis.diagnoses[4].student_id == STUDENT
        assert fakes.diagnosis.transfers == []

    def test_sys03_the_new_student_is_notified(self, fakes, assigned):
        fakes.notifier.sent.clear()  # the assignment's own notification

        fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "r"))

        [sent] = [n for n in fakes.notifier.sent if n.type == "patient_transferred"]
        assert sent.recipient_ids == (LONE_STUDENT,)
        assert sent.target == NotificationTarget("patient", assigned)

    def test_sys03_the_old_student_is_told_why(self, fakes, assigned):
        fakes.notifier.sent.clear()
        file_no = fakes.queries().get(SUPERVISOR, assigned).file_no

        fakes.transfer().execute(
            SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, " الطالب  مريض ")
        )

        [sent] = [n for n in fakes.notifier.sent if n.type == "patient_transferred_away"]
        assert sent.recipient_ids == (STUDENT,)
        assert sent.params == {
            "patient_id": assigned,
            "file_no": file_no,
            "reason": "الطالب مريض",
        }
        # They may no longer open the patient, so there is nothing to open.
        assert sent.target is None

    def test_sys03_a_refused_transfer_tells_nobody(self, fakes, assigned):
        fakes.notifier.sent.clear()

        with pytest.raises(DomainError):
            fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(assigned, STUDENT, "r"))

        assert fakes.notifier.sent == []

    def test_the_old_student_loses_access(self, fakes, assigned):
        fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "r"))

        assert fakes.queries().search(STUDENT_ACTOR).total == 0
        with pytest.raises(NotFoundError):
            fakes.queries().get(STUDENT_ACTOR, assigned)

    def test_a_reason_is_required(self, fakes, assigned):
        with pytest.raises(DomainError) as error:
            fakes.transfer().execute(
                SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, " ")
            )

        assert error.value.code == "reason_required"

    def test_the_same_student_is_refused(self, fakes, assigned):
        with pytest.raises(DomainError) as error:
            fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(assigned, STUDENT, "r"))

        assert error.value.code == "same_student"

    def test_the_new_student_must_be_in_the_supervisors_scope(self, fakes, assigned):
        with pytest.raises(DomainError) as error:
            fakes.transfer().execute(
                SUPERVISOR, TransferPatientCommand(assigned, ENDO_STUDENT, "r")
            )

        assert error.value.code == "student_not_in_scope"

    def test_the_new_student_must_be_a_student(self, fakes, assigned):
        with pytest.raises(DomainError) as error:
            fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(assigned, 999, "r"))

        assert error.value.code == "not_a_student"

    def test_a_patient_with_no_student_cannot_be_transferred(self, fakes):
        patient_id, _entry = fakes.queued()

        with pytest.raises(ConflictError) as error:
            fakes.transfer().execute(SUPERVISOR, TransferPatientCommand(patient_id, STUDENT, "r"))

        assert error.value.code == "no_active_assignment"

    def test_with_several_students_the_one_to_move_from_is_named(self, fakes, assigned):
        fakes.facade().ensure_assignment(assigned, ENDO_STUDENT, AssignmentPurpose.TREATMENT)

        with pytest.raises(DomainError) as error:
            fakes.transfer().execute(
                SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "r")
            )
        assert error.value.code == "from_student_required"

        transfer = fakes.transfer().execute(
            SUPERVISOR,
            TransferPatientCommand(assigned, LONE_STUDENT, "r", from_student_id=STUDENT),
        )
        assert transfer.from_student_id == STUDENT
        students = {a.student_id for a in fakes.store.assignments.active(assigned)}
        assert students == {ENDO_STUDENT, LONE_STUDENT}

    def test_a_named_student_without_the_patient_is_refused(self, fakes, assigned):
        with pytest.raises(DomainError) as error:
            fakes.transfer().execute(
                SUPERVISOR,
                TransferPatientCommand(assigned, LONE_STUDENT, "r", from_student_id=ENDO_STUDENT),
            )

        assert error.value.code == "no_active_assignment"

    def test_a_patient_outside_the_supervisors_scope_is_not_found(self, fakes, assigned):
        with pytest.raises(NotFoundError):
            fakes.transfer().execute(
                OTHER_SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "r")
            )

    @pytest.mark.parametrize("actor", [ADMIN, RECEPTION, MANAGEMENT, STUDENT_ACTOR])
    def test_only_a_supervisor_transfers(self, fakes, assigned, actor):
        with pytest.raises(AccessDeniedError):
            fakes.transfer().execute(actor, TransferPatientCommand(assigned, LONE_STUDENT, "r"))

    def test_nothing_is_kept_when_workcards_is_not_built(self, fakes, assigned):
        class NotBuilt:
            def transfer_open_cases(self, *args):
                raise NotImplementedError

        fakes.workcards = NotBuilt()

        with pytest.raises(NotImplementedError):
            fakes.transfer().execute(
                SUPERVISOR, TransferPatientCommand(assigned, LONE_STUDENT, "r")
            )

        assert fakes.uow.rollbacks == 1
        assert fakes.store.transfer_rows == []
        assert [n.type for n in fakes.notifier.sent] == ["patient_assigned"]


def test_dates_are_checked_against_the_clinics_today(fakes):
    fakes.clock.set(fakes.clock.now().replace(hour=23))  # already 2 Dec in Damascus

    patient = fakes.register().execute(
        RECEPTION, RegisterPatientCommand(details(date_of_birth=date(2026, 12, 2)))
    )

    assert patient.date_of_birth == date(2026, 12, 2)
