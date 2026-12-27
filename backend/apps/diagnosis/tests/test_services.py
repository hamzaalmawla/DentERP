"""The diagnosis services with in-memory fakes of every port: each allowed path, each guard,
and the permission scope (P1.4)."""

import pytest

from apps.academics.application.dtos import SupervisorScopeDTO
from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.diagnosis.application.dtos import (
    DiagnosisStatus,
    F1Changes,
    HistoryAnswer,
    IndexScore,
    PlanEntry,
    PlanItemStatus,
    ToothFinding,
)
from apps.media.application.dtos import MediaDTO, MediaKind, MediaOwner, OwnerKind
from apps.patients.application.dtos import AssignmentPurpose, QueueStatus

from .conftest import complete_changes
from .helpers import (
    ANTICOAGULANT,
    CALCULUS_16,
    CARIES,
    CLINIC,
    COURSE_SUPERVISOR,
    COURSE_SUPERVISOR_ID,
    ENDO_DEPARTMENT,
    MANAGEMENT,
    MEDICATIONS,
    MISSING,
    OTHER_PATIENT,
    OTHER_STUDENT,
    OTHER_STUDENT_ACTOR,
    OTHER_SUPERVISOR,
    OTHER_SUPERVISOR_ID,
    PATIENT,
    RECEPTION,
    ROOT_CANAL,
    SMOKING,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    SUPERVISOR_ID,
)


class TestCreate:
    def test_a_draft_in_the_clinic_of_the_queue_entry(self, fakes):
        diagnosis = fakes.create()

        assert diagnosis.status == DiagnosisStatus.DRAFT
        assert (diagnosis.patient_id, diagnosis.student_id) == (PATIENT, STUDENT)
        assert (diagnosis.clinic_id, diagnosis.version, diagnosis.previous_id) == (CLINIC, 1, None)
        assert fakes.audit.actions() == ["create"]

    def test_a_patient_not_assigned_to_the_student_is_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.create(patient_id=OTHER_PATIENT)
        with pytest.raises(NotFoundError):
            fakes.create(actor=OTHER_STUDENT_ACTOR)

    def test_only_students(self, fakes):
        with pytest.raises(AccessDeniedError):
            fakes.create(actor=SUPERVISOR)

    def test_br02_a_second_diagnosis_in_progress_is_refused(self, fakes):
        first = fakes.create()

        with pytest.raises(ConflictError) as error:
            fakes.create()

        assert error.value.code == "diagnosis_in_progress"
        assert error.value.details == {"diagnosis_id": first.id}

    def test_a_patient_not_from_a_queue_is_refused(self, fakes):
        fakes.patients.ensure_assignment(OTHER_PATIENT, STUDENT, AssignmentPurpose.DIAGNOSIS)

        with pytest.raises(DomainError, match="not_in_diagnosis_queue"):
            fakes.create(patient_id=OTHER_PATIENT)

    def test_br02_the_next_diagnosis_copies_the_medical_history_forward(self, fakes):
        approved = fakes.approved()

        later = fakes.create()

        assert later.version == 2
        assert later.previous_id == approved.id
        assert later.medical_history == approved.medical_history
        assert later.chief_complaint == ""
        assert later.plan_items == ()
        assert later.clinic_id == CLINIC  # the queue entry is done: the last diagnosis' clinic

    def test_copied_history_leaves_out_questions_no_longer_asked(self, fakes):
        fakes.approved()
        fakes.setup.medical_history_items = [
            i for i in fakes.setup.medical_history_items if i.id != SMOKING
        ]

        later = fakes.create()

        assert SMOKING not in {a.item_id for a in later.medical_history}

    def test_nothing_to_revise_without_an_approved_diagnosis(self, fakes):
        with pytest.raises(DomainError, match="nothing_to_revise"):
            fakes.create(revise=True)


class TestUpdate:
    def test_all_sections_in_one_body(self, fakes):
        draft = fakes.create()

        saved = fakes.update(
            draft.id,
            complete_changes(
                tooth_findings=(ToothFinding(36, CARIES), ToothFinding(36, MISSING)),
                index_scores=(IndexScore(CALCULUS_16, 2),),
                xray_findings="آفة ذروية",
                soft_tissue_notes="طبيعي",
            ),
        )

        assert saved.chief_complaint == "ألم في الرحى"
        assert {(f.tooth, f.code_id) for f in saved.tooth_findings} == {
            (36, CARIES),
            (36, MISSING),
        }  # several codes on one tooth
        assert saved.index_scores == (IndexScore(CALCULUS_16, 2),)
        assert len(saved.medical_history) == 3
        [item] = saved.plan_items
        assert (item.treatment_type_id, item.department_id, item.teeth) == (
            ROOT_CANAL,
            ENDO_DEPARTMENT,
            (36,),
        )
        assert item.status == PlanItemStatus.PLANNED
        assert fakes.audit.entries[-1].changes["sections"]["new"] == sorted(
            {
                "chief_complaint",
                "medical_history",
                "tooth_findings",
                "soft_tissue_findings",
                "soft_tissue_notes",
                "index_scores",
                "xray_findings",
                "diagnosis_text",
                "plan_items",
            }
        )

    def test_a_section_left_out_stays(self, fakes):
        saved = fakes.filled()

        again = fakes.update(saved.id, F1Changes(diagnosis_text="نخر"))

        assert again.diagnosis_text == "نخر"
        assert again.medical_history == saved.medical_history
        assert again.plan_items == saved.plan_items

    def test_plan_items_are_kept_by_id_changed_or_removed(self, fakes):
        saved = fakes.filled()
        [item] = saved.plan_items

        kept = fakes.update(
            saved.id, F1Changes(plan_items=(PlanEntry(ROOT_CANAL, (46,), "", item.id),))
        )
        assert [(i.id, i.teeth) for i in kept.plan_items] == [(item.id, (46,))]

        emptied = fakes.update(saved.id, F1Changes(plan_items=()))
        assert emptied.plan_items == ()

    def test_a_plan_item_of_another_diagnosis_is_refused(self, fakes):
        draft = fakes.create()

        with pytest.raises(DomainError, match="plan_item_not_found"):
            fakes.update(draft.id, F1Changes(plan_items=(PlanEntry(ROOT_CANAL, (), "", 999),)))

    def test_an_unknown_treatment_type_is_refused(self, fakes):
        draft = fakes.create()

        with pytest.raises(DomainError) as error:
            fakes.update(draft.id, F1Changes(plan_items=(PlanEntry(999),)))

        assert error.value.code == "unknown_treatment_type"

    def test_index_score_out_of_range_is_refused(self, fakes):
        draft = fakes.create()

        with pytest.raises(DomainError, match="index_score_out_of_range"):
            fakes.update(draft.id, F1Changes(index_scores=(IndexScore(CALCULUS_16, 4),)))
        assert fakes.uow.rollbacks == 1

    def test_invalid_fdi_tooth_is_refused(self, fakes):
        draft = fakes.create()

        with pytest.raises(DomainError, match="invalid_tooth"):
            fakes.update(draft.id, F1Changes(tooth_findings=(ToothFinding(59, CARIES),)))

    def test_xrays_are_attached_through_the_media_module(self, fakes):
        fakes.media.add_media(
            MediaDTO(70, MediaKind.XRAY, uploaded_by_id=STUDENT, patient_id=PATIENT)
        )
        draft = fakes.create()

        saved = fakes.update(draft.id, F1Changes(xray_media_ids=(70,)))

        assert saved.xray_media_ids == (70,)
        assert fakes.media.files[70].owner == MediaOwner(OwnerKind.DIAGNOSIS, draft.id, PATIENT)

    def test_xrays_uploaded_by_another_student_are_not_found(self, fakes):
        fakes.media.add_media(
            MediaDTO(71, MediaKind.XRAY, uploaded_by_id=OTHER_STUDENT, patient_id=PATIENT)
        )
        draft = fakes.create()

        with pytest.raises(NotFoundError):
            fakes.update(draft.id, F1Changes(xray_media_ids=(71,)))
        assert fakes.media.files[71].owner is None

    def test_xrays_of_another_patient_are_refused(self, fakes):
        fakes.media.add_media(
            MediaDTO(72, MediaKind.XRAY, uploaded_by_id=STUDENT, patient_id=OTHER_PATIENT)
        )
        draft = fakes.create()

        with pytest.raises(DomainError, match="media_wrong_patient"):
            fakes.update(draft.id, F1Changes(xray_media_ids=(72,)))

    def test_another_students_diagnosis_is_not_found(self, fakes):
        draft = fakes.create()

        with pytest.raises(NotFoundError):
            fakes.update(draft.id, F1Changes(chief_complaint="x"), actor=OTHER_STUDENT_ACTOR)

    def test_a_returned_diagnosis_is_editable(self, fakes):
        returned = fakes.return_(fakes.submitted().id)

        assert fakes.update(returned.id, F1Changes(diagnosis_text="أدق")).diagnosis_text == "أدق"

    def test_a_submitted_diagnosis_is_not_editable(self, fakes):
        submitted = fakes.submitted()

        with pytest.raises(ConflictError, match="diagnosis_not_editable"):
            fakes.update(submitted.id, F1Changes(diagnosis_text="x"))

    def test_sys05_an_approved_diagnosis_is_locked(self, fakes):
        approved = fakes.approved()

        with pytest.raises(ConflictError, match="diagnosis_locked"):
            fakes.update(approved.id, F1Changes(diagnosis_text="x"))


class TestSubmit:
    def test_sent_to_the_supervisor_who_is_notified_after_commit(self, fakes):
        filled = fakes.filled()
        commits = fakes.uow.commits

        submitted = fakes.submit(filled.id)

        assert submitted.status == DiagnosisStatus.SUBMITTED
        assert submitted.supervisor_id == SUPERVISOR_ID
        assert submitted.submitted_at == fakes.clock.now()
        assert fakes.uow.commits == commits + 1
        [sent] = fakes.notifier.sent
        assert (sent.recipient_ids, sent.type) == ((SUPERVISOR_ID,), "diagnosis_submitted")
        assert sent.target.object_id == filled.id
        assert fakes.audit.actions()[-1] == "submit"

    def test_no_notification_when_the_transaction_fails(self, fakes):
        filled = fakes.filled()
        fakes.store.diagnoses.update = lambda *a, **k: (_ for _ in ()).throw(RuntimeError())

        with pytest.raises(RuntimeError):
            fakes.submit(filled.id)

        assert fakes.notifier.sent == []

    def test_a_supervisor_by_course_works_in_the_course_clinic(self, fakes):
        filled = fakes.filled()

        assert fakes.submit(filled.id, COURSE_SUPERVISOR_ID).supervisor_id == COURSE_SUPERVISOR_ID

    def test_missing_sections_are_refused_and_named(self, fakes):
        draft = fakes.create()
        fakes.update(draft.id, complete_changes(plan_items=(), diagnosis_text=""))

        with pytest.raises(DomainError) as error:
            fakes.submit(draft.id)

        assert error.value.code == "sections_missing"
        assert error.value.details["sections"] == ["diagnosis_text", "plan_items"]

    def test_every_history_question_must_be_answered(self, fakes):
        draft = fakes.create()
        fakes.update(draft.id, complete_changes(medical_history=(HistoryAnswer(SMOKING, "no"),)))

        with pytest.raises(DomainError) as error:
            fakes.submit(draft.id)

        assert error.value.details["sections"] == ["medical_history"]

    def test_refused_when_the_patient_is_no_longer_assigned(self, fakes):
        filled = fakes.filled()
        fakes.patients.end_assignments(PATIENT, student_id=STUDENT)

        with pytest.raises(DomainError, match="patient_not_assigned"):
            fakes.submit(filled.id)

    @pytest.mark.parametrize("supervisor_id", [OTHER_SUPERVISOR_ID, OTHER_STUDENT, 999, STUDENT])
    def test_the_supervisor_must_work_in_the_clinic(self, fakes, supervisor_id):
        filled = fakes.filled()

        with pytest.raises(DomainError) as error:
            fakes.submit(filled.id, supervisor_id)

        assert error.value.code == "supervisor_not_in_scope"
        assert error.value.details["field"] == "supervisor_id"

    def test_submitting_twice_is_refused(self, fakes):
        submitted = fakes.submitted()

        with pytest.raises(ConflictError, match="diagnosis_status"):
            fakes.submit(submitted.id)

    def test_submitting_an_approved_diagnosis_is_refused(self, fakes):
        approved = fakes.approved()

        with pytest.raises(ConflictError, match="diagnosis_status"):
            fakes.submit(approved.id)

    def test_only_the_owner(self, fakes):
        filled = fakes.filled()

        with pytest.raises(NotFoundError):
            fakes.submit(filled.id, actor=OTHER_STUDENT_ACTOR)


class TestApprove:
    def test_us13_approval_locks_marks_the_queue_done_and_notifies_the_student(self, fakes):
        submitted = fakes.submitted()

        approved = fakes.approve(submitted.id)

        assert approved.status == DiagnosisStatus.APPROVED
        assert approved.approved_at == fakes.clock.now()
        assert approved.supervisor_id == SUPERVISOR_ID
        assert [i.status for i in approved.plan_items] == [PlanItemStatus.PLANNED]
        assert fakes.patients.entries[0].status == QueueStatus.DONE
        assert fakes.notifier.sent[-1].type == "diagnosis_approved"
        assert fakes.notifier.sent[-1].recipient_ids == (STUDENT,)
        assert fakes.audit.actions()[-1] == "approve"
        assert fakes.audit.entries[-1].user_id == SUPERVISOR_ID

    def test_a_supervisor_by_course_may_approve(self, fakes):
        submitted = fakes.submitted()

        assert fakes.approve(submitted.id, COURSE_SUPERVISOR).status == DiagnosisStatus.APPROVED

    def test_br07_outside_the_supervisors_clinics_is_not_found(self, fakes):
        submitted = fakes.submitted()

        with pytest.raises(NotFoundError):
            fakes.approve(submitted.id, OTHER_SUPERVISOR)

    def test_br07_never_their_own_work(self, fakes):
        submitted = fakes.submitted()
        # A user who is both the student and a supervisor of the clinic.
        fakes.academics.set_scope(SupervisorScopeDTO(STUDENT, clinic_ids=frozenset({CLINIC})))

        with pytest.raises(AccessDeniedError) as error:
            fakes.approve(submitted.id, Actor(STUDENT, "supervisor"))

        assert error.value.code == "own_work"

    def test_approving_a_draft_is_refused(self, fakes):
        draft = fakes.filled()

        with pytest.raises(ConflictError, match="diagnosis_status"):
            fakes.approve(draft.id)

    def test_approving_twice_is_refused(self, fakes):
        approved = fakes.approved()

        with pytest.raises(ConflictError, match="diagnosis_status"):
            fakes.approve(approved.id)

    def test_only_supervisors(self, fakes):
        submitted = fakes.submitted()

        with pytest.raises(AccessDeniedError):
            fakes.approve(submitted.id, STUDENT_ACTOR)


class TestReturn:
    def test_us13_returned_with_the_comment_and_the_student_notified(self, fakes):
        submitted = fakes.submitted()

        returned = fakes.return_(submitted.id, "  أكمل   فحص الأنسجة ")

        assert returned.status == DiagnosisStatus.RETURNED
        assert returned.return_comment == "أكمل فحص الأنسجة"
        assert fakes.notifier.sent[-1].type == "diagnosis_returned"
        assert fakes.notifier.sent[-1].recipient_ids == (STUDENT,)
        assert fakes.audit.actions()[-1] == "return"

    def test_a_comment_is_required(self, fakes):
        submitted = fakes.submitted()

        with pytest.raises(DomainError) as error:
            fakes.return_(submitted.id, "  ")

        assert error.value.code == "comment_required"
        assert fakes.store.diagnoses.get(submitted.id).status == DiagnosisStatus.SUBMITTED

    def test_returning_a_draft_is_refused(self, fakes):
        draft = fakes.filled()

        with pytest.raises(ConflictError, match="diagnosis_status"):
            fakes.return_(draft.id)

    def test_outside_scope_is_not_found(self, fakes):
        submitted = fakes.submitted()

        with pytest.raises(NotFoundError):
            fakes.return_(submitted.id, actor=OTHER_SUPERVISOR)

    def test_resubmitted_after_a_fix(self, fakes):
        returned = fakes.return_(fakes.submitted().id)

        again = fakes.submit(returned.id)

        assert again.status == DiagnosisStatus.SUBMITTED
        assert again.return_comment == ""


class TestVersions:
    def test_sys05_a_change_after_approval_is_a_new_version_with_every_section(self, fakes):
        approved = fakes.approved()

        revision = fakes.create(revise=True)

        assert revision.status == DiagnosisStatus.DRAFT
        assert (revision.version, revision.previous_id) == (2, approved.id)
        for name in (
            "chief_complaint",
            "diagnosis_text",
            "medical_history",
            "soft_tissue_findings",
            "tooth_findings",
            "index_scores",
            "xray_media_ids",
        ):
            assert getattr(revision, name) == getattr(approved, name), name
        assert [(i.treatment_type_id, i.teeth) for i in revision.plan_items] == [
            (i.treatment_type_id, i.teeth) for i in approved.plan_items
        ]
        # The approved version stays as it was.
        assert fakes.store.diagnoses.get(approved.id) == approved

    def test_approving_the_new_version_replaces_the_old_plan(self, fakes):
        approved = fakes.approved()
        revision = fakes.create(revise=True)
        fakes.submit(revision.id)

        fakes.approve(revision.id)

        old = fakes.facade().approved_plan_items(approved.id)
        new = fakes.facade().approved_plan_items(revision.id)
        assert [i.status for i in old] == [PlanItemStatus.CANCELLED]
        assert [i.status for i in new] == [PlanItemStatus.PLANNED]

    def test_an_item_referred_meanwhile_is_not_planned_twice(self, fakes):
        approved = fakes.approved()
        revision = fakes.create(revise=True)
        [old_item] = approved.plan_items
        fakes.facade().mark_plan_items([old_item.id], PlanItemStatus.REFERRED)
        fakes.submit(revision.id)

        fakes.approve(revision.id)

        assert [i.status for i in fakes.facade().approved_plan_items(approved.id)] == [
            PlanItemStatus.REFERRED
        ]
        assert [i.status for i in fakes.facade().approved_plan_items(revision.id)] == [
            PlanItemStatus.CANCELLED
        ]


class TestScope:
    def test_who_reads_a_diagnosis(self, fakes):
        draft = fakes.filled()
        queries = fakes.queries()

        assert queries.can_read(STUDENT_ACTOR, draft.id)
        assert queries.can_read(SUPERVISOR, draft.id)
        assert queries.can_read(COURSE_SUPERVISOR, draft.id)
        assert queries.can_read(MANAGEMENT, draft.id)
        assert not queries.can_read(OTHER_STUDENT_ACTOR, draft.id)
        assert not queries.can_read(OTHER_SUPERVISOR, draft.id)
        assert not queries.can_read(RECEPTION, draft.id)
        with pytest.raises(NotFoundError):
            queries.get(OTHER_SUPERVISOR, draft.id)

    def test_a_student_treating_the_patient_reads_the_approved_diagnosis(self, fakes):
        approved = fakes.approved()
        fakes.patients.ensure_assignment(PATIENT, OTHER_STUDENT, AssignmentPurpose.TREATMENT)

        assert fakes.queries().get(OTHER_STUDENT_ACTOR, approved.id).id == approved.id

    def test_the_approvals_queue(self, fakes):
        submitted = fakes.submitted()

        assert [d.id for d in fakes.facade().submitted_for(SUPERVISOR)] == [submitted.id]
        assert fakes.facade().submitted_for(OTHER_SUPERVISOR) == ()
        assert fakes.facade().submitted_for(STUDENT_ACTOR) == ()
        assert fakes.facade().submitted_count() == 1


class TestFacade:
    def test_us12_medical_alerts_of_the_latest_diagnosis(self, fakes):
        draft = fakes.filled(
            medical_history=(
                HistoryAnswer(SMOKING, "yes"),  # not an alert question
                HistoryAnswer(ANTICOAGULANT, "yes", "Warfarin"),
                HistoryAnswer(MEDICATIONS, "insulin"),
            )
        )

        alerts = fakes.facade().medical_alerts(PATIENT)

        assert [(a.item_id, a.question_en, a.details) for a in alerts] == [
            (ANTICOAGULANT, "Anticoagulants", "Warfarin"),
            (MEDICATIONS, "Medications", "insulin"),
        ]
        assert draft.id

    def test_alerts_of_many_patients_at_once(self, fakes):
        fakes.filled()

        alerts = fakes.facade().medical_alerts_of([PATIENT, OTHER_PATIENT])

        assert list(alerts) == [PATIENT]
        assert fakes.facade().medical_alerts(OTHER_PATIENT) == ()

    def test_a_no_answer_is_not_an_alert(self, fakes):
        fakes.filled(
            medical_history=(
                HistoryAnswer(SMOKING, "no"),
                HistoryAnswer(ANTICOAGULANT, "no"),
                HistoryAnswer(MEDICATIONS, ""),
            )
        )

        assert fakes.facade().medical_alerts(PATIENT) == ()

    def test_br04_plan_items_only_of_an_approved_diagnosis(self, fakes):
        draft = fakes.filled()

        with pytest.raises(DomainError, match="diagnosis_not_approved"):
            fakes.facade().approved_plan_items(draft.id)

    @pytest.mark.parametrize(
        ("moves", "allowed"),
        [
            ([PlanItemStatus.REFERRED], True),
            ([PlanItemStatus.REFERRED, PlanItemStatus.PLANNED], True),
            ([PlanItemStatus.REFERRED, PlanItemStatus.DONE], True),
            ([PlanItemStatus.CANCELLED], True),
            ([PlanItemStatus.DONE], False),
            ([PlanItemStatus.REFERRED, PlanItemStatus.REFERRED], False),
            ([PlanItemStatus.REFERRED, PlanItemStatus.DONE, PlanItemStatus.PLANNED], False),
        ],
    )
    def test_mark_plan_items(self, fakes, moves, allowed):
        [item] = fakes.approved().plan_items
        facade = fakes.facade()
        *before, last = moves
        for status in before:
            facade.mark_plan_items([item.id], status)

        if allowed:
            assert facade.mark_plan_items([item.id], last)[0].status == last
        else:
            with pytest.raises(DomainError, match="plan_item_status"):
                facade.mark_plan_items([item.id], last)

    @pytest.mark.parametrize("state", ["draft", "submitted", "returned"])
    def test_sv09_a_diagnosis_in_progress_moves_to_the_new_student(self, fakes, state):
        diagnosis = fakes.filled()
        if state != "draft":
            diagnosis = fakes.submit(diagnosis.id)
        if state == "returned":
            diagnosis = fakes.return_(diagnosis.id)

        moved = fakes.facade().transfer_in_progress(
            PATIENT, STUDENT, OTHER_STUDENT, by_user_id=SUPERVISOR_ID
        )

        assert (moved.id, moved.student_id, moved.status) == (
            diagnosis.id,
            OTHER_STUDENT,
            diagnosis.status,
        )
        assert moved.supervisor_id == diagnosis.supervisor_id
        entry = fakes.audit.entries[-1]
        assert (entry.action, entry.object_id, entry.user_id) == (
            "transfer",
            str(diagnosis.id),
            SUPERVISOR_ID,
        )

    def test_sv09_the_new_student_edits_the_moved_draft_and_the_old_one_cannot(self, fakes):
        draft = fakes.filled()
        fakes.facade().transfer_in_progress(
            PATIENT, STUDENT, OTHER_STUDENT, by_user_id=SUPERVISOR_ID
        )

        edited = fakes.update(
            draft.id, F1Changes(chief_complaint="ألم ليلي"), actor=OTHER_STUDENT_ACTOR
        )

        assert edited.chief_complaint == "ألم ليلي"
        assert edited.plan_items == draft.plan_items
        with pytest.raises(NotFoundError):
            fakes.update(draft.id, F1Changes(chief_complaint="x"))

    def test_an_approved_diagnosis_stays_with_its_writer(self, fakes):
        approved = fakes.approved()

        moved = fakes.facade().transfer_in_progress(
            PATIENT, STUDENT, OTHER_STUDENT, by_user_id=SUPERVISOR_ID
        )

        assert moved is None
        assert fakes.facade().get_diagnosis_summary(approved.id).student_id == STUDENT

    def test_a_diagnosis_written_by_another_student_is_not_moved(self, fakes):
        draft = fakes.filled()

        moved = fakes.facade().transfer_in_progress(
            PATIENT, OTHER_STUDENT, STUDENT, by_user_id=SUPERVISOR_ID
        )

        assert moved is None
        assert fakes.facade().get_diagnosis_summary(draft.id).student_id == STUDENT
        assert "transfer" not in fakes.audit.actions()

    def test_a_patient_without_a_diagnosis_moves_nothing(self, fakes):
        assert (
            fakes.facade().transfer_in_progress(
                PATIENT, STUDENT, OTHER_STUDENT, by_user_id=SUPERVISOR_ID
            )
            is None
        )

    def test_missing_rows_are_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.facade().get_diagnosis_summary(999)
        with pytest.raises(NotFoundError):
            fakes.facade().get_plan_items([999])
