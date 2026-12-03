"""The diagnosis rules without any port: FDI teeth, the state machine, the F1 sections."""

import pytest

from apps.core.domain.errors import ConflictError, DomainError
from apps.diagnosis.domain import f1
from apps.diagnosis.domain.f1 import (
    F1Filled,
    F1Lists,
    HistoryAnswer,
    IndexScore,
    PlanEntry,
    SoftTissueFinding,
    ToothFinding,
)
from apps.diagnosis.domain.teeth import FdiTooth
from apps.diagnosis.domain.values import DiagnosisStatus
from apps.diagnosis.domain.workflow import Action, check_editable, transition

LISTS = F1Lists(
    answer_types={1: f1.YES_NO, 2: f1.YES_NO_DETAILS, 3: f1.TEXT},
    tooth_code_ids=frozenset({10, 11}),
    site_ids=frozenset({20, 21}),
    index_ranges={30: (0, 3)},
)


class TestFdiTooth:
    @pytest.mark.parametrize("number", [11, 18, 28, 38, 48, 51, 55, 65, 75, 85])
    def test_permanent_and_primary_teeth(self, number):
        assert FdiTooth.parse(number).number == number

    @pytest.mark.parametrize("number", [0, 10, 19, 49, 50, 56, 86, 91, 9, 111, True, "16"])
    def test_invalid_numbers_are_refused(self, number):
        with pytest.raises(DomainError) as error:
            FdiTooth.parse(number)

        assert error.value.code == "invalid_tooth"

    def test_primary_and_quadrant(self):
        assert FdiTooth(54).is_primary
        assert FdiTooth(54).quadrant == 5
        assert not FdiTooth(36).is_primary


class TestStateMachine:
    @pytest.mark.parametrize(
        ("action", "current", "target"),
        [
            (Action.SUBMIT, DiagnosisStatus.DRAFT, DiagnosisStatus.SUBMITTED),
            (Action.SUBMIT, DiagnosisStatus.RETURNED, DiagnosisStatus.SUBMITTED),
            (Action.APPROVE, DiagnosisStatus.SUBMITTED, DiagnosisStatus.APPROVED),
            (Action.RETURN, DiagnosisStatus.SUBMITTED, DiagnosisStatus.RETURNED),
        ],
    )
    def test_allowed_transitions(self, action, current, target):
        assert transition(action, current) == target

    @pytest.mark.parametrize(
        ("action", "current"),
        [
            (Action.SUBMIT, DiagnosisStatus.SUBMITTED),
            (Action.SUBMIT, DiagnosisStatus.APPROVED),
            (Action.APPROVE, DiagnosisStatus.DRAFT),
            (Action.APPROVE, DiagnosisStatus.RETURNED),
            (Action.APPROVE, DiagnosisStatus.APPROVED),
            (Action.RETURN, DiagnosisStatus.DRAFT),
            (Action.RETURN, DiagnosisStatus.RETURNED),
            (Action.RETURN, DiagnosisStatus.APPROVED),
        ],
    )
    def test_refused_transitions(self, action, current):
        with pytest.raises(ConflictError) as error:
            transition(action, current)

        assert error.value.code == "diagnosis_status"

    def test_only_drafts_and_returned_diagnoses_are_editable(self):
        check_editable(DiagnosisStatus.DRAFT)
        check_editable(DiagnosisStatus.RETURNED)
        with pytest.raises(ConflictError, match="diagnosis_locked"):
            check_editable(DiagnosisStatus.APPROVED)
        with pytest.raises(ConflictError, match="diagnosis_not_editable"):
            check_editable(DiagnosisStatus.SUBMITTED)


class TestSections:
    def test_history_answers_follow_their_type(self):
        cleaned = f1.clean_history(
            [
                HistoryAnswer(1, " YES ", "dropped"),
                HistoryAnswer(2, "yes", "Warfarin"),
                HistoryAnswer(3, " insulin ", "dropped"),
            ],
            LISTS,
        )

        assert cleaned == (
            HistoryAnswer(1, "yes", ""),
            HistoryAnswer(2, "yes", "Warfarin"),
            HistoryAnswer(3, "insulin", ""),
        )

    @pytest.mark.parametrize(
        ("answer", "code"),
        [
            (HistoryAnswer(1, "maybe"), "invalid_answer"),
            (HistoryAnswer(99, "yes"), "unknown_history_item"),
        ],
    )
    def test_invalid_history_answers(self, answer, code):
        with pytest.raises(DomainError) as error:
            f1.clean_history([answer], LISTS)

        assert error.value.code == code
        assert error.value.details["field"] == "medical_history"

    def test_several_codes_per_tooth_are_allowed(self):
        cleaned = f1.clean_teeth([ToothFinding(36, 11), ToothFinding(36, 10)], LISTS)

        assert cleaned == (ToothFinding(36, 10), ToothFinding(36, 11))

    def test_the_same_code_twice_on_a_tooth_is_refused(self):
        with pytest.raises(DomainError, match="duplicate_entry"):
            f1.clean_teeth([ToothFinding(36, 10), ToothFinding(36, 10)], LISTS)

    def test_an_invalid_fdi_tooth_is_refused(self):
        with pytest.raises(DomainError) as error:
            f1.clean_teeth([ToothFinding(19, 10)], LISTS)

        assert error.value.code == "invalid_tooth"
        assert error.value.details["field"] == "tooth_findings"

    def test_an_unknown_tooth_code_is_refused(self):
        with pytest.raises(DomainError, match="unknown_tooth_code"):
            f1.clean_teeth([ToothFinding(36, 99)], LISTS)

    @pytest.mark.parametrize("score", [0, 3])
    def test_index_score_within_range(self, score):
        assert f1.clean_indices([IndexScore(30, score)], LISTS) == (IndexScore(30, score),)

    @pytest.mark.parametrize("score", [-1, 4])
    def test_index_score_out_of_range_is_refused(self, score):
        with pytest.raises(DomainError) as error:
            f1.clean_indices([IndexScore(30, score)], LISTS)

        assert error.value.code == "index_score_out_of_range"
        assert (error.value.details["min"], error.value.details["max"]) == (0, 3)

    def test_soft_tissue_site_once(self):
        with pytest.raises(DomainError, match="duplicate_entry"):
            f1.clean_soft_tissue([SoftTissueFinding(20, True), SoftTissueFinding(20, False)], LISTS)
        with pytest.raises(DomainError, match="unknown_soft_tissue_site"):
            f1.clean_soft_tissue([SoftTissueFinding(99, True)], LISTS)

    def test_plan_teeth_are_fdi_numbers_once_in_order(self):
        assert f1.clean_plan([PlanEntry(5, (37, 36, 36))]) == (PlanEntry(5, (36, 37)),)
        with pytest.raises(DomainError, match="invalid_tooth"):
            f1.clean_plan([PlanEntry(5, (99,))])

    def test_long_text_is_refused(self):
        with pytest.raises(DomainError, match="text_too_long"):
            f1.clean_text("x" * (f1.TEXT_MAX + 1), "chief_complaint")


class TestRequiredSections:
    def test_complete(self):
        filled = F1Filled("pain", frozenset({1, 2, 3}), frozenset({20, 21}), "caries", 1)

        assert f1.missing_sections(filled, LISTS) == []

    def test_every_missing_section_is_named(self):
        filled = F1Filled(" ", frozenset({1}), frozenset({20}), "", 0)

        assert f1.missing_sections(filled, LISTS) == [
            "chief_complaint",
            "medical_history",
            "soft_tissue_findings",
            "diagnosis_text",
            "plan_items",
        ]
        with pytest.raises(DomainError) as error:
            f1.require_sections(filled, LISTS)
        assert error.value.code == "sections_missing"


@pytest.mark.parametrize(
    ("answer_type", "answer", "positive"),
    [
        (f1.YES_NO, "yes", True),
        (f1.YES_NO, "no", False),
        (f1.YES_NO_DETAILS, "yes", True),
        (f1.TEXT, "aspirin", True),
        (f1.TEXT, " ", False),
    ],
)
def test_positive_answers(answer_type, answer, positive):
    assert f1.is_positive(answer_type, answer) is positive
