"""Work cards use cases with in-memory fakes of every port (P1.6)."""

from datetime import UTC, datetime
from decimal import Decimal

import pytest

from apps.accounts.application.dtos import UserSummaryDTO
from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.diagnosis.application.dtos import DiagnosisStatus, DiagnosisSummaryDTO, PlanItemStatus
from apps.media.application.dtos import MediaDTO, MediaKind, MediaOwner, OwnerKind
from apps.patients.application.dtos import AssignmentPurpose, PatientSummaryDTO, Sex
from apps.referrals.application.dtos import ReferralStatus
from apps.workcards.application.dtos import CaseStatus, StepStatus

from .helpers import (
    ANTERIOR,
    COURSE_SUPERVISOR,
    COURSE_SUPERVISOR_ID,
    DIAG_SUPERVISOR_ID,
    ENDO_CLINIC,
    ENDO_COURSE,
    ENROLLMENT,
    MANAGEMENT,
    OTHER_ENROLLMENT,
    OTHER_PHOTO,
    OTHER_STUDENT,
    OTHER_STUDENT_ACTOR,
    OTHER_SUPERVISOR,
    PATIENT,
    PHOTO,
    PLAN_ITEM,
    RECEPTION,
    REFERRAL,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    SUPERVISOR_ID,
    XRAY,
)

SUBMITTED = DiagnosisStatus.SUBMITTED
NOW = datetime(2026, 12, 1, 9, 0, tzinfo=UTC)

# --- Work cards and cases -----------------------------------------------------------------------


def test_one_card_per_enrollment_numbered_in_the_term(fakes):
    first = fakes.create_card().execute(ENROLLMENT)
    again = fakes.create_card().execute(ENROLLMENT)
    second = fakes.create_card().execute(OTHER_ENROLLMENT)
    assert first == again
    assert (first.student_id, first.card_no, second.card_no) == (STUDENT, "1", "2")
    assert fakes.audit.actions().count("create") == 2


def test_case_from_referral_copies_the_templates(fakes):
    case = fakes.case()
    assert (case.patient_id, case.case_type_id, case.clinic_id, case.tooth) == (
        PATIENT,
        ANTERIOR,
        ENDO_CLINIC,
        11,
    )
    assert (case.status, case.referral_id, case.exercise_no) == (CaseStatus.OPEN, REFERRAL, 1)
    steps = fakes.steps(case.id)
    assert [(s.order, s.name_en, s.status) for s in steps] == [
        (1, "Access", StepStatus.PENDING),
        (2, "Obturation", StepStatus.PENDING),
    ]
    assert steps[0].photo_required
    assert steps[1].xray_required
    assert fakes.case() == case  # a second call returns the same case


def test_case_needs_a_card_in_a_course_of_the_clinic(fakes):
    fakes.academics.enrollments.clear()
    with pytest.raises(DomainError) as error:
        fakes.case()
    assert error.value.code == "no_work_card"


# --- Submit --------------------------------------------------------------------------------------


def test_submit_attaches_files_and_tells_the_supervisors_in_scope(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    step = fakes.submit(first.id, (PHOTO,), note="فتحت الحجرة")
    assert (step.status, step.student_id, step.note) == (
        StepStatus.SUBMITTED,
        STUDENT,
        "فتحت الحجرة",
    )
    owner = MediaOwner(OwnerKind.STEP, step.id, PATIENT)
    assert [m.id for m in fakes.media.media_of(owner)] == [PHOTO]
    assert fakes.referrals.referrals[REFERRAL].status == ReferralStatus.IN_TREATMENT
    sent = fakes.notifier.sent[-1]
    assert sent.type == "step_submitted"
    # The clinic's supervisor and the course's supervisor; not the other clinic's.
    assert set(sent.recipient_ids) == {SUPERVISOR_ID, COURSE_SUPERVISOR.user_id}


def test_submit_out_of_order_is_refused(fakes):
    case = fakes.case()
    second = fakes.steps(case.id)[1]
    with pytest.raises(DomainError) as error:
        fakes.submit(second.id, (XRAY,))
    assert (error.value.code, error.value.details["waiting_orders"]) == ("step_out_of_order", [1])


def test_any_order_course_allows_a_later_step_first(fakes):
    from .conftest import _academics

    fakes.academics = _academics(any_order=True)
    case = fakes.case()
    second = fakes.steps(case.id)[1]
    assert fakes.submit(second.id, (XRAY,)).status == StepStatus.SUBMITTED


def test_submit_without_the_required_photo_is_refused(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    with pytest.raises(DomainError) as error:
        fakes.submit(first.id, (XRAY,))
    assert (error.value.code, error.value.details["missing"]) == ("step_media_required", ["photo"])


def test_only_the_case_student_submits(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    with pytest.raises(NotFoundError):
        fakes.submit(first.id, (PHOTO,), actor=OTHER_STUDENT_ACTOR)
    with pytest.raises(AccessDeniedError):
        fakes.submit(first.id, (PHOTO,), actor=SUPERVISOR)


def test_a_submitted_step_is_not_submitted_again(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    with pytest.raises(ConflictError) as error:
        fakes.submit(first.id, (OTHER_PHOTO,))
    assert error.value.code == "step_status"


# --- Approve and return --------------------------------------------------------------------------


def test_approve_with_a_grade_locks_the_step_and_tells_the_student(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    step = fakes.approve(first.id, value=Decimal("9"))
    assert (step.status, step.grade_value, step.supervisor_id) == (
        StepStatus.APPROVED,
        Decimal("9"),
        SUPERVISOR_ID,
    )
    assert fakes.notifier.sent[-1].type == "step_approved"
    assert fakes.notifier.sent[-1].recipient_ids == (STUDENT,)
    with pytest.raises(ConflictError) as error:
        fakes.return_(first.id)
    assert error.value.code == "step_locked"
    with pytest.raises(ConflictError) as error:
        fakes.submit(first.id, (OTHER_PHOTO,))
    assert error.value.code == "step_locked"


@pytest.mark.parametrize(("value", "code"), [(Decimal("11"), None), (None, None), (None, "A")])
def test_a_grade_outside_the_scheme_is_refused(fakes, value, code):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    with pytest.raises(DomainError) as error:
        fakes.approve(first.id, value=value, code=code)
    assert (error.value.code, error.value.details["field"]) == ("invalid_grade", "grade")
    assert fakes.steps(case.id)[0].status == StepStatus.SUBMITTED


def test_approve_outside_scope_is_not_found(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    with pytest.raises(NotFoundError):
        fakes.approve(first.id, value=Decimal("8"), actor=OTHER_SUPERVISOR)


def test_a_course_supervisor_approves_too(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    assert fakes.approve(first.id, value=Decimal("8"), actor=COURSE_SUPERVISOR).status == (
        StepStatus.APPROVED
    )


def test_a_supervisor_never_approves_their_own_work(fakes):
    from apps.academics.application.dtos import SupervisorScopeDTO
    from apps.core.application.dtos import Actor

    # The student also supervises the clinic (two roles): still not on their own case.
    fakes.academics.set_scope(SupervisorScopeDTO(STUDENT, clinic_ids=frozenset({ENDO_CLINIC})))
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    with pytest.raises(AccessDeniedError) as error:
        fakes.approve(first.id, value=Decimal("8"), actor=Actor(STUDENT, "supervisor"))
    assert error.value.code == "own_work"


def test_return_needs_a_comment(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    with pytest.raises(DomainError) as error:
        fakes.return_(first.id, comment="  ")
    assert error.value.code == "comment_required"


def test_a_returned_step_is_submitted_again(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    step = fakes.return_(first.id)
    assert (step.status, step.comment) == (StepStatus.RETURNED, "أعد الصورة")
    assert fakes.notifier.sent[-1].type == "step_returned"
    # The photo sent before is still attached.
    assert fakes.submit(first.id).status == StepStatus.SUBMITTED


# --- Complete ------------------------------------------------------------------------------------


def test_complete_is_refused_while_a_step_is_not_approved(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    fakes.approve(first.id, value=Decimal("8"))
    with pytest.raises(DomainError) as error:
        fakes.complete(case.id)
    assert (error.value.code, error.value.details["waiting_orders"]) == ("steps_not_approved", [2])


def test_complete_closes_referral_plan_item_and_counts_on_the_card(fakes):
    case = fakes.all_approved()
    fakes.patients.ensure_assignment(PATIENT, STUDENT, AssignmentPurpose.TREATMENT, case_id=case.id)
    facade = fakes.facade()
    assert facade.progress_of(ENROLLMENT).completed == 0
    detail = fakes.complete(case.id)
    assert (detail.case.status, detail.case.completed_by_id) == (
        CaseStatus.COMPLETED,
        SUPERVISOR_ID,
    )
    assert fakes.referrals.referrals[REFERRAL].status == ReferralStatus.COMPLETED
    assert fakes.diagnosis.plan_items[PLAN_ITEM].status == PlanItemStatus.DONE
    assert not fakes.patients.has_active_assignment(PATIENT, STUDENT)
    progress = facade.progress_of(ENROLLMENT)
    assert [(i.case_type_id, i.completed, i.required) for i in progress.items] == [(ANTERIOR, 1, 3)]
    sent = fakes.notifier.sent[-1]
    assert sent.type == "case_completed"
    assert set(sent.recipient_ids) == {STUDENT, DIAG_SUPERVISOR_ID}  # the referring clinic
    with pytest.raises(ConflictError) as error:
        fakes.complete(case.id)
    assert error.value.code == "case_not_open"


def test_progress_counts_only_completed_cases(fakes):
    fakes.all_approved()  # every step approved, not confirmed complete
    assert fakes.facade().progress_of(ENROLLMENT).completed == 0


# --- Transfer ------------------------------------------------------------------------------------


def test_transfer_moves_open_cases_and_keeps_the_credit(fakes):
    case = fakes.case()
    first, second = fakes.steps(case.id)
    fakes.submit(first.id, (PHOTO,))
    fakes.approve(first.id, value=Decimal("8"))
    moved = fakes.facade().transfer_open_cases(PATIENT, STUDENT, OTHER_STUDENT)
    assert [(c.id, c.student_id) for c in moved] == [(case.id, OTHER_STUDENT)]
    # The approved step stays credited to the student who did it (BR-09).
    assert fakes.steps(case.id)[0].student_id == STUDENT
    # The new student does the rest; the old one no longer can.
    with pytest.raises(NotFoundError):
        fakes.submit(second.id, (XRAY,))
    fakes.media.add_media(MediaDTO(200, MediaKind.XRAY, OTHER_STUDENT, patient_id=PATIENT))
    step = fakes.submit(second.id, (200,), actor=OTHER_STUDENT_ACTOR)
    assert step.student_id == OTHER_STUDENT


# --- Queries -------------------------------------------------------------------------------------


def test_approvals_queue_shows_only_my_scope(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    queries = fakes.queries()
    assert [(i.type, i.id) for i in queries.approvals(SUPERVISOR)] == [("step", first.id)]
    assert queries.approvals(OTHER_SUPERVISOR) == []
    assert queries.approvals(SUPERVISOR, type="diagnosis") == []
    assert queries.approvals(SUPERVISOR, clinic_id=999) == []
    assert queries.steps_waiting_count(SUPERVISOR) == 1
    assert queries.steps_waiting_count(STUDENT_ACTOR) == 0
    assert queries.submitted_steps_count() == 1


def test_p1_16_approvals_carry_the_patient_and_student_names(fakes):
    case = fakes.case()
    first = fakes.steps(case.id)[0]
    fakes.submit(first.id, (PHOTO,))
    fakes.patients.add_patient(PatientSummaryDTO(PATIENT + 1, "2026-000004", "سلمى", Sex.FEMALE))
    fakes.accounts.add_user(
        UserSummaryDTO(OTHER_STUDENT, "s2", "سارة", "Sara", "2", frozenset({"student"}))
    )
    fakes.diagnosis.scope[SUPERVISOR_ID] = {ENDO_CLINIC}
    for diagnosis in (
        DiagnosisSummaryDTO(70, PATIENT + 1, OTHER_STUDENT, ENDO_CLINIC, SUBMITTED, 1, None, NOW),
        DiagnosisSummaryDTO(71, 404, 999, ENDO_CLINIC, SUBMITTED, 1, None, NOW),  # gone
    ):
        fakes.diagnosis.add_diagnosis(diagnosis)

    items = {(i.type, i.id): i for i in fakes.queries().approvals(SUPERVISOR)}

    names = {
        key: (i.patient_name, i.patient_file_no, i.student_name_ar, i.student_name_en)
        for key, i in items.items()
    }
    assert names == {
        ("step", first.id): ("مريض", "2026-000003", "طالب", "Student"),
        ("diagnosis", 70): ("سلمى", "2026-000004", "سارة", "Sara"),
        ("diagnosis", 71): ("", "", "", ""),
    }
    # The scope is unchanged: another clinic's supervisor still sees none of it.
    assert fakes.queries().approvals(OTHER_SUPERVISOR) == []


def test_case_scope(fakes):
    case = fakes.case()
    queries = fakes.queries()
    assert queries.can_read_case(STUDENT_ACTOR, case.id)
    assert queries.can_read_case(SUPERVISOR, case.id)
    assert queries.can_read_case(MANAGEMENT, case.id)
    assert not queries.can_read_case(OTHER_STUDENT_ACTOR, case.id)
    assert not queries.can_read_case(OTHER_SUPERVISOR, case.id)
    assert not queries.can_read_case(RECEPTION, case.id)
    with pytest.raises(NotFoundError):
        queries.case(OTHER_STUDENT_ACTOR, case.id)


def test_cards_show_progress_with_grades(fakes):
    case = fakes.all_approved()
    fakes.complete(case.id)
    queries = fakes.queries()
    [item] = queries.cards(STUDENT_ACTOR)
    assert (item.progress.completed, item.progress.required) == (1, 3)
    detail = queries.card(STUDENT_ACTOR, item.card.id)
    assert [(s.grade_value, s.grade_code) for s in detail.cases[0].steps] == [
        (Decimal("8"), None),
        (None, "pass"),
    ]
    assert [c.card.student_id for c in queries.cards(SUPERVISOR)] == [STUDENT]
    assert queries.cards(OTHER_SUPERVISOR) == ()
    with pytest.raises(NotFoundError):
        queries.card(OTHER_STUDENT_ACTOR, item.card.id)


def test_p1_14_readable_cases_and_steps_agree_with_can_read(fakes):
    """The batch forms media asks for a patient's photos, for every role; a step stays readable
    to the student who did it after the case moved (BR-09)."""
    case = fakes.case()
    first, second = fakes.steps(case.id)
    fakes.submit(first.id, (PHOTO,))
    facade = fakes.facade()
    everyone = (
        STUDENT_ACTOR,
        OTHER_STUDENT_ACTOR,
        SUPERVISOR,
        OTHER_SUPERVISOR,
        COURSE_SUPERVISOR,
        MANAGEMENT,
        RECEPTION,
    )

    def check():
        for actor in everyone:
            assert facade.readable_cases(actor, [case.id, 999]) == {
                pk for pk in (case.id,) if facade.can_read_case(actor, pk)
            }, actor
            assert facade.readable_steps(actor, [first.id, second.id, 999]) == {
                pk for pk in (first.id, second.id) if facade.can_read_step(actor, pk)
            }, actor

    check()
    assert facade.readable_steps(STUDENT_ACTOR, [first.id, second.id]) == {first.id, second.id}
    facade.transfer_open_cases(PATIENT, STUDENT, OTHER_STUDENT)
    check()
    assert facade.readable_steps(STUDENT_ACTOR, [first.id, second.id]) == {first.id}
    assert facade.readable_cases(STUDENT_ACTOR, []) == frozenset()
    assert facade.readable_steps(STUDENT_ACTOR, []) == frozenset()


def test_p1_14_cards_name_their_course_and_term_read_once(fakes, monkeypatch):
    fakes.facade().create_work_card(ENROLLMENT)
    fakes.facade().create_work_card(OTHER_ENROLLMENT)
    reads = []
    batch = fakes.academics.get_courses

    def counted(ids):
        reads.append(sorted(ids))
        return batch(ids)

    monkeypatch.setattr(fakes.academics, "get_courses", counted)
    queries = fakes.queries()

    cards = queries.cards(SUPERVISOR)

    names = ("لبية", "Endo", "2026-2027 Fall")
    assert [(c.card.course_name_ar, c.card.course_name_en, c.card.term_name) for c in cards] == [
        names,
        names,
    ]
    assert reads == [[ENDO_COURSE]]
    card = queries.card(STUDENT_ACTOR, cards[0].card.id).card
    assert (card.course_name_ar, card.course_name_en, card.term_name) == names


def test_p1_14_a_course_or_term_that_cannot_be_read_gives_empty_names(fakes, monkeypatch):
    fakes.facade().create_work_card(ENROLLMENT)
    monkeypatch.setattr(fakes.academics, "get_courses", lambda ids: {})
    monkeypatch.setattr(fakes.setup, "list_terms", lambda: ())

    [item] = fakes.queries().cards(STUDENT_ACTOR)

    assert (item.card.course_name_ar, item.card.course_name_en, item.card.term_name) == ("", "", "")
    assert item.card.card_no == "1"


def test_p1_14_no_card_reads_no_name(fakes, monkeypatch):
    monkeypatch.setattr(fakes.academics, "get_courses", lambda ids: pytest.fail("read"))

    assert fakes.queries().cards(STUDENT_ACTOR) == ()


# --- P1.18: supervisor names on the steps -------------------------------------------------------


def _name_the_supervisors(fakes):
    for user_id, name_ar, name_en in (
        (SUPERVISOR_ID, "د. سامي", "Dr Sami"),
        (COURSE_SUPERVISOR_ID, "د. رنا", "Dr Rana"),
    ):
        fakes.accounts.add_user(
            UserSummaryDTO(
                user_id, f"dr{user_id}", name_ar, name_en, None, frozenset({"supervisor"})
            )
        )


def _count_user_reads(fakes, monkeypatch) -> list:
    reads = []
    batch = fakes.accounts.get_users

    def counted(ids):
        reads.append(sorted(ids))
        return batch(ids)

    monkeypatch.setattr(fakes.accounts, "get_users", counted)
    return reads


def _names(steps):
    return [(s.supervisor_name_ar, s.supervisor_name_en) for s in steps]


def test_us08_decided_steps_name_each_supervisor_with_one_read(fakes, monkeypatch):
    _name_the_supervisors(fakes)
    case = fakes.case()
    first, second = fakes.steps(case.id)
    fakes.submit(first.id, (PHOTO,))
    fakes.approve(first.id, value=Decimal("8"))
    fakes.submit(second.id, (XRAY,))
    fakes.return_(second.id, actor=COURSE_SUPERVISOR)
    reads = _count_user_reads(fakes, monkeypatch)
    names = [("د. سامي", "Dr Sami"), ("د. رنا", "Dr Rana")]

    assert _names(fakes.queries().case(STUDENT_ACTOR, case.id).steps) == names
    assert reads == [[SUPERVISOR_ID, COURSE_SUPERVISOR_ID]]

    reads.clear()
    [detail] = fakes.queries().card(STUDENT_ACTOR, case.work_card_id).cases
    assert _names(detail.steps) == names
    assert reads == [[SUPERVISOR_ID, COURSE_SUPERVISOR_ID]]


def test_p1_18_steps_nobody_decided_on_have_empty_names_and_read_none(fakes, monkeypatch):
    case = fakes.case()
    monkeypatch.setattr(fakes.accounts, "get_users", lambda ids: pytest.fail("read"))

    steps = fakes.queries().case(STUDENT_ACTOR, case.id).steps

    assert _names(steps) == [("", ""), ("", "")]
    assert fakes.queries().with_supervisor_names([]) == ()


def test_p1_18_a_supervisor_that_cannot_be_read_gives_empty_names(fakes, monkeypatch):
    case = fakes.all_approved()
    monkeypatch.setattr(fakes.accounts, "get_users", lambda ids: {})

    steps = fakes.queries().case(STUDENT_ACTOR, case.id).steps

    assert _names(steps) == [("", ""), ("", "")]
    assert [s.supervisor_id for s in steps] == [SUPERVISOR_ID, SUPERVISOR_ID]
