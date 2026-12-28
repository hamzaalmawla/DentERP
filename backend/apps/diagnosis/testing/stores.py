"""In-memory adapters of the diagnosis repository ports, for this module's service tests.

One ``InMemoryDiagnosisStore`` holds every table and hands out both repositories, with the same
rules as the ORM adapters (``infrastructure.repositories``): only active rows are read, one
diagnosis in progress per patient, a section is replaced as a whole.

    store = InMemoryDiagnosisStore()
    CreateDiagnosis(store.diagnoses, store.plan_items, patients, setup, audit, uow)
"""

import itertools
from collections.abc import Mapping, Sequence
from dataclasses import dataclass, field, replace
from datetime import UTC, datetime
from typing import Any

from apps.core.domain.errors import ConflictError
from apps.core.domain.i18n import _
from apps.diagnosis.application.dtos import (
    DiagnosisDTO,
    DiagnosisStatus,
    DiagnosisSummaryDTO,
    HistoryAnswer,
    IndexScore,
    PlanEntry,
    PlanItemDTO,
    PlanItemStatus,
    SoftTissueFinding,
    ToothFinding,
)
from apps.diagnosis.application.ports import SCALAR_FIELDS
from apps.diagnosis.domain.workflow import IN_PROGRESS


@dataclass
class _PlanRow:
    item: PlanItemDTO
    active: bool = True
    copied_from: int | None = None


@dataclass
class InMemoryDiagnosisStore:
    now: datetime = field(default_factory=lambda: datetime(2026, 12, 1, 9, 0, tzinfo=UTC))
    rows: dict[int, DiagnosisDTO] = field(default_factory=dict)
    plan_rows: dict[int, _PlanRow] = field(default_factory=dict)
    _ids: Any = field(default_factory=lambda: itertools.count(1))

    def __post_init__(self) -> None:
        self.diagnoses = InMemoryDiagnosisRepository(self)
        self.plan_items = InMemoryPlanItemRepository(self)

    def next_id(self) -> int:
        return next(self._ids)

    def with_plan(self, diagnosis: DiagnosisDTO) -> DiagnosisDTO:
        items = tuple(
            row.item
            for row in sorted(self.plan_rows.values(), key=lambda r: r.item.id)
            if row.active and row.item.diagnosis_id == diagnosis.id
        )
        return replace(diagnosis, plan_items=items)


class InMemoryDiagnosisRepository:
    def __init__(self, store: InMemoryDiagnosisStore) -> None:
        self._store = store

    def get(self, diagnosis_id: int, *, for_update: bool = False) -> DiagnosisDTO | None:
        row = self._store.rows.get(diagnosis_id)
        return self._store.with_plan(row) if row else None

    def get_summary(self, diagnosis_id: int) -> DiagnosisSummaryDTO | None:
        row = self._store.rows.get(diagnosis_id)
        return row.summary() if row else None

    def summaries(self, diagnosis_ids: Sequence[int]) -> Sequence[DiagnosisSummaryDTO]:
        return [row for pk in diagnosis_ids if (row := self.get_summary(pk)) is not None]

    def of_patient(self, patient_id: int) -> Sequence[DiagnosisDTO]:
        rows = [r for r in self._store.rows.values() if r.patient_id == patient_id]
        rows.sort(key=lambda r: (r.version, r.id), reverse=True)
        return [self._store.with_plan(row) for row in rows]

    def in_progress_for(self, patient_id: int) -> DiagnosisSummaryDTO | None:
        for row in self._store.rows.values():
            if row.patient_id == patient_id and row.status in IN_PROGRESS:
                return row.summary()
        return None

    def latest_for(
        self, patient_id: int, *, status: DiagnosisStatus | None = None
    ) -> DiagnosisDTO | None:
        rows = [
            r
            for r in self._store.rows.values()
            if r.patient_id == patient_id and status in (None, r.status)
        ]
        if not rows:
            return None
        return self._store.with_plan(max(rows, key=lambda r: (r.version, r.id)))

    def create(self, values: Mapping[str, Any]) -> DiagnosisDTO:
        if DiagnosisStatus(values["status"]) in IN_PROGRESS and self.in_progress_for(
            values["patient_id"]
        ):
            raise ConflictError(
                "diagnosis_in_progress", _("The patient already has a diagnosis in progress.")
            )
        row = DiagnosisDTO(
            id=self._store.next_id(),
            patient_id=values["patient_id"],
            student_id=values["student_id"],
            clinic_id=values["clinic_id"],
            status=DiagnosisStatus(values["status"]),
            version=values.get("version", 1),
            created_at=self._store.now,
        )
        self._store.rows[row.id] = row
        self.update(row.id, {k: v for k, v in values.items() if k in SCALAR_FIELDS})
        return self.get(row.id)

    def update(self, diagnosis_id: int, values: Mapping[str, Any]) -> None:
        values = dict(values)
        if "status" in values:
            values["status"] = DiagnosisStatus(values["status"])
        if "xray_media_ids" in values:
            values["xray_media_ids"] = tuple(values["xray_media_ids"])
        self._store.rows[diagnosis_id] = replace(self._store.rows[diagnosis_id], **values)

    def _set(self, diagnosis_id: int, **values) -> None:
        self._store.rows[diagnosis_id] = replace(self._store.rows[diagnosis_id], **values)

    def replace_history(self, diagnosis_id: int, answers: Sequence[HistoryAnswer]) -> None:
        self._set(diagnosis_id, medical_history=tuple(sorted(answers, key=lambda a: a.item_id)))

    def replace_teeth(self, diagnosis_id: int, findings: Sequence[ToothFinding]) -> None:
        self._set(
            diagnosis_id,
            tooth_findings=tuple(sorted(findings, key=lambda f: (f.tooth, f.code_id))),
        )

    def replace_soft_tissue(self, diagnosis_id: int, findings: Sequence[SoftTissueFinding]) -> None:
        self._set(
            diagnosis_id, soft_tissue_findings=tuple(sorted(findings, key=lambda f: f.site_id))
        )

    def replace_indices(self, diagnosis_id: int, scores: Sequence[IndexScore]) -> None:
        self._set(diagnosis_id, index_scores=tuple(sorted(scores, key=lambda s: s.definition_id)))

    def latest_answers(self, patient_ids: Sequence[int]) -> Mapping[int, Sequence[HistoryAnswer]]:
        answers = {}
        for patient_id in patient_ids:
            latest = self.latest_for(patient_id)
            if latest is not None and latest.medical_history:
                answers[patient_id] = latest.medical_history
        return answers

    def submitted_in(self, clinic_ids: Sequence[int]) -> Sequence[DiagnosisSummaryDTO]:
        rows = [
            r
            for r in self._store.rows.values()
            if r.clinic_id in clinic_ids and r.status == DiagnosisStatus.SUBMITTED
        ]
        rows.sort(key=lambda r: (r.submitted_at or self._store.now, r.id))
        return [r.summary() for r in rows]

    def submitted_count(self) -> int:
        rows = self._store.rows.values()
        return sum(r.status == DiagnosisStatus.SUBMITTED for r in rows)

    def to_refer_in(
        self, clinic_ids: Sequence[int], department_ids: Sequence[int]
    ) -> Sequence[tuple[DiagnosisSummaryDTO, int]]:
        found = []
        for row in self._store.rows.values():
            if row.clinic_id not in clinic_ids or row.status != DiagnosisStatus.APPROVED:
                continue
            planned = [
                item
                for item in self._store.with_plan(row).plan_items
                if item.status == PlanItemStatus.PLANNED and item.department_id in department_ids
            ]
            if planned:
                found.append((row, len(planned)))
        found.sort(key=lambda f: (f[0].approved_at or self._store.now, f[0].id))
        return [(row.summary(), count) for row, count in found]


class InMemoryPlanItemRepository:
    def __init__(self, store: InMemoryDiagnosisStore) -> None:
        self._store = store

    def _active(self) -> dict[int, _PlanRow]:
        return {pk: row for pk, row in self._store.plan_rows.items() if row.active}

    def get_many(self, plan_item_ids: Sequence[int]) -> Sequence[PlanItemDTO]:
        rows = self._active()
        return [rows[pk].item for pk in plan_item_ids if pk in rows]

    def of_diagnosis(self, diagnosis_id: int) -> Sequence[PlanItemDTO]:
        return [
            row.item
            for pk, row in sorted(self._active().items())
            if row.item.diagnosis_id == diagnosis_id
        ]

    def set_status(
        self, plan_item_ids: Sequence[int], status: PlanItemStatus
    ) -> Sequence[PlanItemDTO]:
        for pk in plan_item_ids:
            row = self._store.plan_rows[pk]
            row.item = replace(row.item, status=PlanItemStatus(status))
        return self.get_many(plan_item_ids)

    def _add(self, diagnosis_id: int, entry: PlanEntry, department_id: int, **extra) -> int:
        patient_id = self._store.rows[diagnosis_id].patient_id
        item = PlanItemDTO(
            id=self._store.next_id(),
            diagnosis_id=diagnosis_id,
            patient_id=patient_id,
            treatment_type_id=entry.treatment_type_id,
            department_id=department_id,
            status=PlanItemStatus.PLANNED,
            teeth=tuple(entry.teeth),
            note=entry.note,
        )
        self._store.plan_rows[item.id] = _PlanRow(item, **extra)
        return item.id

    def replace(
        self, diagnosis_id: int, entries: Sequence[tuple[PlanEntry, int]]
    ) -> Sequence[PlanItemDTO]:
        kept = set()
        for entry, department_id in entries:
            row = self._active().get(entry.id) if entry.id is not None else None
            if row is None or row.item.diagnosis_id != diagnosis_id:
                kept.add(self._add(diagnosis_id, entry, department_id))
                continue
            kept.add(row.item.id)
            row.item = replace(
                row.item,
                treatment_type_id=entry.treatment_type_id,
                department_id=department_id,
                teeth=tuple(entry.teeth),
                note=entry.note,
            )
        for row in self._active().values():
            if row.item.diagnosis_id == diagnosis_id and row.item.id not in kept:
                row.active = False
        return self.of_diagnosis(diagnosis_id)

    def copy(self, from_diagnosis_id: int, to_diagnosis_id: int) -> Sequence[PlanItemDTO]:
        for item in self.of_diagnosis(from_diagnosis_id):
            if item.status == PlanItemStatus.PLANNED:
                entry = PlanEntry(item.treatment_type_id, item.teeth, item.note)
                self._add(to_diagnosis_id, entry, item.department_id, copied_from=item.id)
        return self.of_diagnosis(to_diagnosis_id)

    def sources(self, diagnosis_id: int) -> Mapping[int, int]:
        return {
            row.item.id: row.copied_from
            for row in self._active().values()
            if row.item.diagnosis_id == diagnosis_id and row.copied_from is not None
        }
