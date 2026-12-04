"""Referrals services with in-memory fakes of their ports (P1.7): SV-05, SV-06, BR-04, BR-05,
BR-07; US-14, US-15, US-16."""

from decimal import Decimal

import pytest

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.core.testing import FakeUnitOfWork
from apps.diagnosis.application.dtos import PlanItemStatus
from apps.patients.application.dtos import AssignmentPurpose
from apps.referrals.application.dtos import ReferralStatus
from apps.referrals.application.services import AssignReferralCommand
from apps.workcards.application.facade import WorkcardsFacadeService
from apps.workcards.application.queries import WorkcardsQueries
from apps.workcards.application.services import (
    ApproveStep,
    ApproveStepCommand,
    CompleteCase,
    CompleteCaseCommand,
    CreateCaseFromReferral,
    CreateWorkCard,
    SubmitStep,
    SubmitStepCommand,
    TransferOpenCases,
)
from apps.workcards.testing import InMemoryWorkcardsStore

from .helpers import (
    ANTERIOR,
    DIAG_CLINIC,
    DIAG_SUPERVISOR,
    DIAG_SUPERVISOR_ID,
    DIAGNOSIS,
    ENDO_CLINIC,
    ENDO_SUPERVISOR,
    ENDO_SUPERVISOR_ID,
    OTHER_CLINIC,
    OTHER_STUDENT,
    OTHER_SUPERVISOR,
    OUTSIDER,
    PATIENT,
    PERIO_ITEM,
    PLAN_ITEM,
    SECOND_ITEM,
    STUDENT,
    STUDENT_ACTOR,
    SUBMITTED_DIAGNOSIS,
    SUBMITTED_ITEM,
)


def _code(error) -> str:
    return error.value.code


def _item_status(fakes, item_id) -> PlanItemStatus:
    return fakes.diagnosis.plan_items[item_id].status


# --- Create (SV-05, US-14, BR-04) ---------------------------------------------------------


def test_us14_supervisor_refers_plan_items_of_an_approved_diagnosis(fakes):
    referral = fakes.create(items=(PLAN_ITEM, SECOND_ITEM))

    assert referral.status == ReferralStatus.SENT
    assert (referral.patient_id, referral.from_clinic_id, referral.to_clinic_id) == (
        PATIENT,
        DIAG_CLINIC,
        ENDO_CLINIC,
    )
    assert referral.plan_item_ids == (PLAN_ITEM, SECOND_ITEM)
    assert (referral.referred_by_id, referral.diagnosis_id) == (DIAG_SUPERVISOR_ID, DIAGNOSIS)
    assert (referral.procedure, referral.note) == ("معالجة لبية", "عاجل")
    assert _item_status(fakes, PLAN_ITEM) == PlanItemStatus.REFERRED
    assert fakes.audit.actions() == ["create"]


def test_us14_the_receiving_clinic_is_told_at_once(fakes):
    referral = fakes.create()

    [sent] = fakes.notifier.sent
    assert (sent.type, sent.recipient_ids) == ("referral_received", (ENDO_SUPERVISOR_ID,))
    assert (sent.target.kind, sent.target.object_id) == ("referral", referral.id)
    assert fakes.queries().referrals(ENDO_SUPERVISOR, direction="in") == [referral]


def test_us14_a_plan_item_of_a_non_approved_diagnosis_is_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.create(items=(SUBMITTED_ITEM,), diagnosis=SUBMITTED_DIAGNOSIS)

    assert _code(error) == "diagnosis_not_approved"
    assert fakes.store.rows == {}


def test_a_plan_item_of_another_diagnosis_is_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.create(items=(SUBMITTED_ITEM,))

    assert _code(error) == "plan_item_not_in_diagnosis"


def test_no_plan_item_is_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.create(items=())

    assert _code(error) == "plan_items_required"


def test_us14_br04_the_same_plan_item_in_two_open_referrals_is_refused(fakes):
    first = fakes.create()

    with pytest.raises(ConflictError) as error:
        fakes.create(items=(SECOND_ITEM, PLAN_ITEM))

    assert _code(error) == "plan_item_in_open_referral"
    assert error.value.details["referral_id"] == first.id
    assert len(fakes.store.rows) == 1
    assert _item_status(fakes, SECOND_ITEM) == PlanItemStatus.PLANNED


def test_br04_a_plan_item_is_free_again_once_its_referral_is_rejected(fakes):
    first = fakes.create()
    fakes.reject(first.id)

    again = fakes.create()

    assert again.id != first.id
    assert _item_status(fakes, PLAN_ITEM) == PlanItemStatus.REFERRED


def test_a_target_clinic_of_the_wrong_department_is_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.create(to_clinic=OTHER_CLINIC)

    assert _code(error) == "clinic_department_mismatch"
    assert error.value.details["field"] == "to_clinic_id"


def test_items_of_two_departments_in_one_referral_are_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.create(items=(PLAN_ITEM, PERIO_ITEM))

    assert _code(error) == "clinic_department_mismatch"


def test_only_a_treatment_clinic_receives_referrals(fakes):
    with pytest.raises(DomainError) as error:
        fakes.create(to_clinic=DIAG_CLINIC)

    assert _code(error) == "clinic_not_treatment"


def test_an_unknown_clinic_is_refused(fakes):
    with pytest.raises(DomainError) as error:
        fakes.create(to_clinic=12345)

    assert _code(error) == "clinic_not_found"


def test_a_supervisor_of_another_clinic_cannot_refer_the_diagnosis(fakes):
    with pytest.raises(NotFoundError):
        fakes.create(actor=ENDO_SUPERVISOR)


def test_only_supervisors_refer(fakes):
    with pytest.raises(AccessDeniedError):
        fakes.create(actor=STUDENT_ACTOR)


# --- Accept, reject (SV-06, BR-07) ----------------------------------------------------------


def test_accept_tells_the_referrer(fakes):
    referral = fakes.create()
    fakes.notifier.sent.clear()

    accepted = fakes.accept(referral.id)

    assert accepted.status == ReferralStatus.ACCEPTED
    assert (accepted.accepted_by_id, accepted.accepted_at) == (
        ENDO_SUPERVISOR_ID,
        fakes.clock.now(),
    )
    [sent] = fakes.notifier.sent
    assert (sent.type, sent.recipient_ids) == ("referral_accepted", (DIAG_SUPERVISOR_ID,))


def test_accept_twice_is_refused(fakes):
    referral = fakes.accepted()

    with pytest.raises(ConflictError) as error:
        fakes.accept(referral.id)

    assert _code(error) == "referral_status"


@pytest.mark.parametrize("action", ["accept", "reject", "assign"])
def test_a_supervisor_of_another_clinic_gets_not_found(fakes, action):
    referral = fakes.create()

    with pytest.raises(NotFoundError):
        getattr(fakes, action)(referral.id, actor=OTHER_SUPERVISOR)
    with pytest.raises(NotFoundError):  # the referring supervisor does not receive it either
        getattr(fakes, action)(referral.id, actor=DIAG_SUPERVISOR)

    assert fakes.store.get(referral.id).status == ReferralStatus.SENT


def test_reject_puts_the_plan_items_back_to_planned(fakes):
    referral = fakes.create(items=(PLAN_ITEM, SECOND_ITEM))
    fakes.notifier.sent.clear()

    rejected = fakes.reject(referral.id, "  لا يوجد   مكان ")

    assert rejected.status == ReferralStatus.REJECTED
    assert rejected.reject_reason == "لا يوجد مكان"
    assert {_item_status(fakes, i) for i in (PLAN_ITEM, SECOND_ITEM)} == {PlanItemStatus.PLANNED}
    [sent] = fakes.notifier.sent
    assert (sent.type, sent.recipient_ids) == ("referral_rejected", (DIAG_SUPERVISOR_ID,))
    assert sent.params["reason"] == "لا يوجد مكان"


def test_reject_without_a_reason_is_refused(fakes):
    referral = fakes.create()

    with pytest.raises(DomainError) as error:
        fakes.reject(referral.id, "   ")

    assert _code(error) == "reason_required"
    assert fakes.store.get(referral.id).status == ReferralStatus.SENT
    assert _item_status(fakes, PLAN_ITEM) == PlanItemStatus.REFERRED


def test_an_accepted_referral_cannot_be_rejected(fakes):
    referral = fakes.accepted()

    with pytest.raises(ConflictError):
        fakes.reject(referral.id)


# --- Assign (SV-06, US-15, BR-05) -----------------------------------------------------------


def test_us15_assign_opens_the_case_and_lets_the_student_treat_the_patient(fakes):
    referral = fakes.accepted()
    fakes.notifier.sent.clear()

    result = fakes.assign(referral.id)

    assert result.referral.status == ReferralStatus.ASSIGNED
    assert result.referral.assigned_student_id == STUDENT
    case = fakes.workcards.cases[result.case_id]
    assert (case.student_id, case.patient_id, case.case_type_id, case.tooth) == (
        STUDENT,
        PATIENT,
        ANTERIOR,
        11,
    )
    assert fakes.patients.has_active_assignment(
        PATIENT, STUDENT, purpose=AssignmentPurpose.TREATMENT
    )
    [sent] = fakes.notifier.sent
    assert (sent.type, sent.recipient_ids, sent.params["case_id"]) == (
        "referral_assigned",
        (STUDENT,),
        result.case_id,
    )


def test_us15_br05_assign_to_an_ineligible_student_is_refused(fakes):
    referral = fakes.accepted()

    with pytest.raises(DomainError) as error:
        fakes.assign(referral.id, student_id=OUTSIDER)

    assert (_code(error), error.value.details["field"]) == ("student_not_eligible", "student_id")
    assert fakes.store.get(referral.id).status == ReferralStatus.ACCEPTED
    assert fakes.workcards.cases == {}


def test_assign_before_accepting_is_refused(fakes):
    referral = fakes.create()

    with pytest.raises(ConflictError) as error:
        fakes.assign(referral.id)

    assert _code(error) == "referral_status"


def test_us15_only_eligible_students_are_offered_with_their_progress(fakes):
    referral = fakes.accepted()

    offered = fakes.queries().eligible_students(ENDO_SUPERVISOR, referral.id)

    assert [(c.student_id, c.completed_count, c.required_count) for c in offered] == [
        (OTHER_STUDENT, 0, 3),
        (STUDENT, 2, 3),
    ]
    assert offered[1].name_ar == "أحمد"
    with pytest.raises(NotFoundError):
        fakes.queries().eligible_students(OTHER_SUPERVISOR, referral.id)


# --- The case flow moves the referral on -------------------------------------------------------


def test_mark_in_treatment_only_from_assigned(fakes):
    facade = fakes.facade()
    referral = fakes.accepted()

    with pytest.raises(ConflictError):
        facade.mark_in_treatment(referral.id)

    fakes.assign(referral.id)
    assert facade.mark_in_treatment(referral.id).status == ReferralStatus.IN_TREATMENT
    assert facade.mark_in_treatment(referral.id).status == ReferralStatus.IN_TREATMENT


def test_complete_frees_the_plan_items_for_a_new_referral(fakes):
    facade = fakes.facade()
    referral = fakes.accepted()
    fakes.assign(referral.id)

    with pytest.raises(DomainError, match="referral_not_in_treatment"):
        facade.complete_referral(fakes.create(items=(SECOND_ITEM,)).id)
    done = facade.complete_referral(referral.id)

    assert (done.status, done.completed_at) == (ReferralStatus.COMPLETED, fakes.clock.now())
    assert fakes.store.open_referral_of(PLAN_ITEM) is None
    assert facade.open_referrals_count(clinic_ids=[ENDO_CLINIC]) == 1  # SECOND_ITEM's


def test_facade_get_referral_and_missing(fakes):
    referral = fakes.create()
    assert fakes.facade().get_referral(referral.id) == referral
    with pytest.raises(NotFoundError):
        fakes.facade().get_referral(999)


# --- End to end with the real workcards services (US-14, US-15, US-16) -------------------------


class _Workcards:
    """The workcards services on an in-memory store, wired to the referrals facade."""

    def __init__(self, fakes) -> None:
        self.store = s = InMemoryWorkcardsStore()
        referrals = fakes.facade()
        create_card = CreateWorkCard(s.cards, fakes.academics, fakes.audit, FakeUnitOfWork())
        create_case = CreateCaseFromReferral(
            s.cards,
            s.cases,
            s.steps,
            referrals,
            fakes.diagnosis,
            fakes.academics,
            fakes.setup,
            create_card,
            fakes.audit,
            FakeUnitOfWork(),
        )
        self.facade = WorkcardsFacadeService(
            cases=s.cases,
            create_card=create_card,
            create_case=create_case,
            transfer=TransferOpenCases(
                s.cards, s.cases, fakes.academics, create_card, fakes.audit, FakeUnitOfWork()
            ),
            queries=WorkcardsQueries(
                s.cards,
                s.cases,
                s.steps,
                fakes.academics,
                fakes.diagnosis,
                fakes.media,
                fakes.setup,
            ),
        )
        common = (fakes.notifier, fakes.clock, fakes.audit)
        self.submit = SubmitStep(
            s.cases,
            s.steps,
            fakes.academics,
            fakes.accounts,
            fakes.media,
            referrals,
            *common,
            FakeUnitOfWork(),
        )
        self.approve = ApproveStep(s.cases, s.steps, fakes.academics, *common, FakeUnitOfWork())
        self.complete = CompleteCase(
            s.cases,
            s.steps,
            fakes.academics,
            fakes.accounts,
            referrals,
            fakes.diagnosis,
            fakes.patients,
            *common,
            FakeUnitOfWork(),
        )


def test_us16_end_to_end_referral_to_completed_case(fakes):
    workcards = _Workcards(fakes)

    referral = fakes.create()
    fakes.accept(referral.id)
    result = fakes.assign_service(workcards.facade).execute(
        ENDO_SUPERVISOR, AssignReferralCommand(referral.id, STUDENT)
    )

    case = workcards.facade.get_case(result.case_id)
    assert (case.student_id, case.patient_id, case.tooth, case.case_type_id) == (
        STUDENT,
        PATIENT,
        11,
        ANTERIOR,
    )
    assert case.referral_id == referral.id
    steps = workcards.store.steps.of_case(case.id)
    assert [s.order for s in steps] == [1, 2]

    for step in steps:
        workcards.submit.execute(STUDENT_ACTOR, SubmitStepCommand(step.id, "تم"))
        if step.order == 1:  # the first step submitted puts the referral in treatment
            assert fakes.store.get(referral.id).status == ReferralStatus.IN_TREATMENT
        workcards.approve.execute(ENDO_SUPERVISOR, ApproveStepCommand(step.id, Decimal("9")))
    fakes.notifier.sent.clear()

    workcards.complete.execute(ENDO_SUPERVISOR, CompleteCaseCommand(case.id))

    done = fakes.store.get(referral.id)
    assert (done.status, done.completed_at) == (ReferralStatus.COMPLETED, fakes.clock.now())
    assert _item_status(fakes, PLAN_ITEM) == PlanItemStatus.DONE
    [sent] = fakes.notifier.sent
    assert sent.type == "case_completed"
    assert DIAG_SUPERVISOR_ID in sent.recipient_ids  # the referring clinic is told
    assert not fakes.patients.has_active_assignment(
        PATIENT, STUDENT, purpose=AssignmentPurpose.TREATMENT
    )
    assert fakes.facade().open_referrals_count() == 0
