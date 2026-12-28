"""In-memory adapters of the workcards repository ports, for this module's service tests.

One ``InMemoryWorkcardsStore`` holds every table and hands out the three repositories, with the
same rules as the ORM adapters (``infrastructure.repositories``): one card per enrollment, card
numbers per term, one case per referral, steps in order.

    store = InMemoryWorkcardsStore()
    SubmitStep(store.cases, store.steps, academics, accounts, media, referrals, ...)
"""

import itertools
from collections.abc import Mapping, Sequence
from dataclasses import dataclass, field, replace
from datetime import UTC, date, datetime
from typing import Any

from django.utils.timezone import localdate

from apps.academics.application.dtos import StepTemplateDTO
from apps.core.domain.errors import ConflictError
from apps.core.domain.i18n import _
from apps.workcards.application.dtos import (
    CaseDTO,
    CaseStatus,
    StepDTO,
    StepStatus,
    WaitingStepDTO,
    WorkCardDTO,
)
from apps.workcards.application.ports import CASE_FIELDS, STEP_FIELDS


@dataclass
class InMemoryWorkcardsStore:
    now: datetime = field(default_factory=lambda: datetime(2026, 12, 1, 9, 0, tzinfo=UTC))
    card_rows: dict[int, WorkCardDTO] = field(default_factory=dict)
    case_rows: dict[int, dict[str, Any]] = field(default_factory=dict)
    step_rows: dict[int, StepDTO] = field(default_factory=dict)
    _ids: Any = field(default_factory=lambda: itertools.count(1))

    def __post_init__(self) -> None:
        self.cards = InMemoryWorkCardRepository(self)
        self.cases = InMemoryCaseRepository(self)
        self.steps = InMemoryStepRepository(self)

    def next_id(self) -> int:
        return next(self._ids)

    def case_dto(self, case_id: int) -> CaseDTO:
        row = self.case_rows[case_id]
        card = next(c for c in self.card_rows.values() if c.id == row["work_card_id"])
        return CaseDTO(
            id=case_id,
            work_card_id=card.id,
            student_id=card.student_id,
            patient_id=row["patient_id"],
            case_type_id=row["case_type_id"],
            clinic_id=row["clinic_id"],
            status=CaseStatus(row["status"]),
            tooth=row.get("tooth"),
            referral_id=row.get("referral_id"),
            course_id=card.course_id,
            exercise_no=row.get("exercise_no", 1),
            completed_by_id=row.get("completed_by_id"),
            completed_at=row.get("completed_at"),
            created_at=row["created_at"],
        )


class InMemoryWorkCardRepository:
    def __init__(self, store: InMemoryWorkcardsStore) -> None:
        self._store = store

    def get(self, card_id: int) -> WorkCardDTO | None:
        return next((c for c in self._store.card_rows.values() if c.id == card_id), None)

    def get_for_enrollment(self, enrollment_id: int) -> WorkCardDTO | None:
        return self._store.card_rows.get(enrollment_id)

    def create(
        self, enrollment_id: int, student_id: int, course_id: int, term_id: int
    ) -> WorkCardDTO:
        if enrollment_id in self._store.card_rows:
            return self._store.card_rows[enrollment_id]
        in_term = [int(c.card_no) for c in self._store.card_rows.values() if c.term_id == term_id]
        card = WorkCardDTO(
            id=self._store.next_id(),
            enrollment_id=enrollment_id,
            student_id=student_id,
            course_id=course_id,
            card_no=str(max(in_term, default=0) + 1),
            term_id=term_id,
        )
        self._store.card_rows[enrollment_id] = card
        return card

    def find(
        self,
        *,
        term_id: int | None = None,
        student_id: int | None = None,
        course_ids: Sequence[int] | None = None,
    ) -> Sequence[WorkCardDTO]:
        return sorted(
            (
                c
                for c in self._store.card_rows.values()
                if term_id in (None, c.term_id)
                and student_id in (None, c.student_id)
                and (course_ids is None or c.course_id in course_ids)
            ),
            key=lambda c: (c.course_id, c.id),
        )


class InMemoryCaseRepository:
    def __init__(self, store: InMemoryWorkcardsStore) -> None:
        self._store = store

    def _all(self) -> list[CaseDTO]:
        return [self._store.case_dto(pk) for pk in self._store.case_rows]

    def get(self, case_id: int, *, for_update: bool = False) -> CaseDTO | None:
        return self._store.case_dto(case_id) if case_id in self._store.case_rows else None

    def get_many(self, case_ids: Sequence[int]) -> Sequence[CaseDTO]:
        return [case for pk in case_ids if (case := self.get(pk)) is not None]

    def for_referral(self, referral_id: int) -> CaseDTO | None:
        return next((c for c in self._all() if c.referral_id == referral_id), None)

    def open_for(self, patient_id: int, student_id: int) -> Sequence[CaseDTO]:
        return [
            c
            for c in self._all()
            if (c.patient_id, c.student_id, c.status) == (patient_id, student_id, CaseStatus.OPEN)
        ]

    def of_cards(self, card_ids: Sequence[int]) -> Sequence[CaseDTO]:
        return sorted((c for c in self._all() if c.work_card_id in card_ids), key=lambda c: -c.id)

    def ready_to_complete(
        self, *, clinic_ids: Sequence[int], course_ids: Sequence[int]
    ) -> Sequence[CaseDTO]:
        def approved(case: CaseDTO) -> bool:
            steps = [s for s in self._store.step_rows.values() if s.case_id == case.id]
            return bool(steps) and all(s.status == StepStatus.APPROVED for s in steps)

        return [
            c
            for c in self._all()
            if c.status == CaseStatus.OPEN
            and (c.clinic_id in clinic_ids or c.course_id in course_ids)
            and approved(c)
        ]

    def create(self, values: Mapping[str, Any]) -> CaseDTO:
        referral_id = values.get("referral_id")
        if referral_id is not None and self.for_referral(referral_id) is not None:
            raise ConflictError("case_exists", _("The referral already has a case."))
        case_id = self._store.next_id()
        self._store.case_rows[case_id] = {
            **{name: values[name] for name in CASE_FIELDS if name in values},
            "created_at": self._store.now,
        }
        return self._store.case_dto(case_id)

    def update(self, case_id: int, values: Mapping[str, Any]) -> None:
        row = self._store.case_rows[case_id]
        row.update({name: values[name] for name in CASE_FIELDS if name in values})

    def count_on_card(self, card_id: int, case_type_id: int) -> int:
        return sum(
            1
            for row in self._store.case_rows.values()
            if (row["work_card_id"], row["case_type_id"]) == (card_id, case_type_id)
        )

    def completed_counts(self, card_id: int) -> Mapping[int, int]:
        counts: dict[int, int] = {}
        for row in self._store.case_rows.values():
            if row["work_card_id"] == card_id and row["status"] == CaseStatus.COMPLETED.value:
                counts[row["case_type_id"]] = counts.get(row["case_type_id"], 0) + 1
        return counts


class InMemoryStepRepository:
    def __init__(self, store: InMemoryWorkcardsStore) -> None:
        self._store = store

    def get(self, step_id: int, *, for_update: bool = False) -> StepDTO | None:
        return self._store.step_rows.get(step_id)

    def get_many(self, step_ids: Sequence[int]) -> Sequence[StepDTO]:
        return [step for pk in step_ids if (step := self.get(pk)) is not None]

    def of_case(self, case_id: int) -> Sequence[StepDTO]:
        return sorted(
            (s for s in self._store.step_rows.values() if s.case_id == case_id),
            key=lambda s: s.order,
        )

    def of_cases(self, case_ids: Sequence[int]) -> Mapping[int, Sequence[StepDTO]]:
        return {pk: self.of_case(pk) for pk in case_ids if self.of_case(pk)}

    def create_from(self, case_id: int, templates: Sequence[StepTemplateDTO]) -> Sequence[StepDTO]:
        for template in templates:
            step_id = self._store.next_id()
            self._store.step_rows[step_id] = StepDTO(
                id=step_id,
                case_id=case_id,
                order=template.order,
                template_id=template.id,
                status=StepStatus.PENDING,
                name_ar=template.name_ar,
                name_en=template.name_en,
                grading_scheme_id=template.grading_scheme_id,
                photo_required=template.photo_required,
                xray_required=template.xray_required,
            )
        return self.of_case(case_id)

    def update(self, step_id: int, values: Mapping[str, Any]) -> None:
        changes = {name: values[name] for name in STEP_FIELDS if name in values}
        if "status" in changes:
            changes["status"] = StepStatus(changes["status"])
        if "grade_code" in changes:
            changes["grade_code"] = changes["grade_code"] or None
        self._store.step_rows[step_id] = replace(self._store.step_rows[step_id], **changes)

    def waiting(
        self, *, clinic_ids: Sequence[int], course_ids: Sequence[int]
    ) -> Sequence[WaitingStepDTO]:
        found = []
        for step in self._store.step_rows.values():
            if step.status != StepStatus.SUBMITTED:
                continue
            case = self._store.case_dto(step.case_id)
            if case.status != CaseStatus.OPEN:
                continue
            if case.clinic_id in clinic_ids or case.course_id in course_ids:
                found.append(WaitingStepDTO(step, case))
        return sorted(found, key=lambda w: (w.step.submitted_at, w.step.id))

    def waiting_count(self) -> int:
        return sum(
            step.status == StepStatus.SUBMITTED
            and self._store.case_dto(step.case_id).status == CaseStatus.OPEN
            for step in self._store.step_rows.values()
        )

    def approved_on(self, clinic_id: int, day: date) -> Sequence[StepDTO]:
        found = [
            step
            for step in self._store.step_rows.values()
            if step.status == StepStatus.APPROVED
            and step.approved_at is not None
            and localdate(step.approved_at) == day
            and self._store.case_dto(step.case_id).clinic_id == clinic_id
        ]
        return sorted(found, key=lambda s: (s.approved_at, s.id))
