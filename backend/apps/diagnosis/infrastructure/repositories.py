"""ORM adapters of the diagnosis repository ports."""

from collections.abc import Callable, Iterable, Mapping, Sequence
from typing import Any

from django.db import IntegrityError, transaction
from django.db.models import Count, Model, Prefetch, Q, QuerySet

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
from apps.diagnosis.models import Diagnosis, MedicalHistoryAnswer, PlanItem
from apps.diagnosis.models import IndexScore as IndexScoreRow
from apps.diagnosis.models import SoftTissueFinding as SoftTissueRow
from apps.diagnosis.models import ToothFinding as ToothRow

IN_PROGRESS_VALUES = sorted(s.value for s in IN_PROGRESS)


def _active(related: str, model: type[Model], order: Sequence[str]) -> Prefetch:
    return Prefetch(related, queryset=model.objects.order_by(*order))


def diagnosis_queryset() -> QuerySet:
    return Diagnosis.objects.prefetch_related(
        _active("history_answers", MedicalHistoryAnswer, ["item_id"]),
        _active("tooth_findings", ToothRow, ["tooth", "code_id"]),
        _active("soft_tissue_findings", SoftTissueRow, ["site_id"]),
        _active("index_scores", IndexScoreRow, ["index_definition_id"]),
        _active("plan_items", PlanItem, ["id"]),
    )


def summary_dto(row: Diagnosis) -> DiagnosisSummaryDTO:
    return DiagnosisSummaryDTO(
        id=row.pk,
        patient_id=row.patient_id,
        student_id=row.student_id,
        clinic_id=row.clinic_id,
        status=DiagnosisStatus(row.status),
        version=row.version,
        supervisor_id=row.supervisor_id,
        submitted_at=row.submitted_at,
        approved_at=row.approved_at,
    )


def plan_item_dto(row: PlanItem, patient_id: int) -> PlanItemDTO:
    return PlanItemDTO(
        id=row.pk,
        diagnosis_id=row.diagnosis_id,
        patient_id=patient_id,
        treatment_type_id=row.treatment_type_id,
        department_id=row.department_id,
        status=PlanItemStatus(row.status),
        teeth=tuple(row.teeth),
        note=row.note,
    )


def diagnosis_dto(row: Diagnosis) -> DiagnosisDTO:
    """``row`` comes from ``diagnosis_queryset()`` (its sections prefetched)."""
    return DiagnosisDTO(
        id=row.pk,
        patient_id=row.patient_id,
        student_id=row.student_id,
        clinic_id=row.clinic_id,
        status=DiagnosisStatus(row.status),
        version=row.version,
        created_at=row.created_at,
        previous_id=row.previous_id,
        supervisor_id=row.supervisor_id,
        chief_complaint=row.chief_complaint,
        soft_tissue_notes=row.soft_tissue_notes,
        xray_findings=row.xray_findings,
        xray_media_ids=tuple(row.xray_media_ids),
        diagnosis_text=row.diagnosis_text,
        return_comment=row.return_comment,
        submitted_at=row.submitted_at,
        approved_at=row.approved_at,
        returned_at=row.returned_at,
        medical_history=tuple(
            HistoryAnswer(a.item_id, a.answer, a.details) for a in row.history_answers.all()
        ),
        tooth_findings=tuple(ToothFinding(f.tooth, f.code_id) for f in row.tooth_findings.all()),
        soft_tissue_findings=tuple(
            SoftTissueFinding(f.site_id, f.is_normal, f.note)
            for f in row.soft_tissue_findings.all()
        ),
        index_scores=tuple(
            IndexScore(s.index_definition_id, s.score) for s in row.index_scores.all()
        ),
        plan_items=tuple(plan_item_dto(i, row.patient_id) for i in row.plan_items.all()),
    )


def _sync(
    model: type[Model],
    diagnosis_id: int,
    key: Callable[[Model], tuple],
    rows: Iterable[tuple[tuple, Mapping[str, Any]]],
) -> None:
    """Make the diagnosis' active rows of ``model`` exactly ``rows`` ((key, values) pairs):
    existing rows are changed or activated again, new ones created, the others deactivated.
    Nothing is deleted."""
    existing = {key(row): row for row in model.all_objects.filter(diagnosis_id=diagnosis_id)}
    wanted = set()
    for row_key, values in rows:
        wanted.add(row_key)
        row = existing.get(row_key)
        if row is None:
            model.objects.create(diagnosis_id=diagnosis_id, **values)
            continue
        changed = [name for name, value in values.items() if getattr(row, name) != value]
        if changed or not row.is_active:
            for name in changed:
                setattr(row, name, values[name])
            row.is_active = True
            row.save(update_fields=[*changed, "is_active"])
    for row_key, row in existing.items():
        if row_key not in wanted and row.is_active:
            row.deactivate()


class OrmDiagnosisRepository:
    def get(self, diagnosis_id: int, *, for_update: bool = False) -> DiagnosisDTO | None:
        rows = diagnosis_queryset()
        if for_update:
            rows = rows.select_for_update(of=("self",))
        row = rows.filter(pk=diagnosis_id).first()
        return diagnosis_dto(row) if row else None

    def get_summary(self, diagnosis_id: int) -> DiagnosisSummaryDTO | None:
        row = Diagnosis.objects.filter(pk=diagnosis_id).first()
        return summary_dto(row) if row else None

    def summaries(self, diagnosis_ids: Sequence[int]) -> Sequence[DiagnosisSummaryDTO]:
        return [summary_dto(row) for row in Diagnosis.objects.filter(pk__in=list(diagnosis_ids))]

    def of_patient(self, patient_id: int) -> Sequence[DiagnosisDTO]:
        rows = diagnosis_queryset().filter(patient_id=patient_id)
        return [diagnosis_dto(row) for row in rows.order_by("-version", "-id")]

    def in_progress_for(self, patient_id: int) -> DiagnosisSummaryDTO | None:
        row = Diagnosis.objects.filter(patient_id=patient_id, status__in=IN_PROGRESS_VALUES).first()
        return summary_dto(row) if row else None

    def latest_for(
        self, patient_id: int, *, status: DiagnosisStatus | None = None
    ) -> DiagnosisDTO | None:
        rows = diagnosis_queryset().filter(patient_id=patient_id)
        if status is not None:
            rows = rows.filter(status=DiagnosisStatus(status).value)
        row = rows.order_by("-version", "-id").first()
        return diagnosis_dto(row) if row else None

    def create(self, values: Mapping[str, Any]) -> DiagnosisDTO:
        row = Diagnosis(**{name: values[name] for name in SCALAR_FIELDS if name in values})
        try:
            with transaction.atomic():
                row.save()
        except IntegrityError:
            # Two requests started the patient's diagnosis at the same moment (BR-02).
            raise ConflictError(
                "diagnosis_in_progress", _("The patient already has a diagnosis in progress.")
            ) from None
        return self.get(row.pk)

    def update(self, diagnosis_id: int, values: Mapping[str, Any]) -> None:
        row = Diagnosis.objects.get(pk=diagnosis_id)
        names = [name for name in SCALAR_FIELDS if name in values]
        for name in names:
            value = values[name]
            setattr(row, name, list(value) if name == "xray_media_ids" else value)
        row.save(update_fields=names)

    def replace_history(self, diagnosis_id: int, answers: Sequence[HistoryAnswer]) -> None:
        _sync(
            MedicalHistoryAnswer,
            diagnosis_id,
            lambda row: (row.item_id,),
            (
                ((a.item_id,), {"item_id": a.item_id, "answer": a.answer, "details": a.details})
                for a in answers
            ),
        )

    def replace_teeth(self, diagnosis_id: int, findings: Sequence[ToothFinding]) -> None:
        _sync(
            ToothRow,
            diagnosis_id,
            lambda row: (row.tooth, row.code_id),
            (((f.tooth, f.code_id), {"tooth": f.tooth, "code_id": f.code_id}) for f in findings),
        )

    def replace_soft_tissue(self, diagnosis_id: int, findings: Sequence[SoftTissueFinding]) -> None:
        _sync(
            SoftTissueRow,
            diagnosis_id,
            lambda row: (row.site_id,),
            (
                (
                    (f.site_id,),
                    {"site_id": f.site_id, "is_normal": f.is_normal, "note": f.note},
                )
                for f in findings
            ),
        )

    def replace_indices(self, diagnosis_id: int, scores: Sequence[IndexScore]) -> None:
        _sync(
            IndexScoreRow,
            diagnosis_id,
            lambda row: (row.index_definition_id,),
            (
                (
                    (s.definition_id,),
                    {"index_definition_id": s.definition_id, "score": s.score},
                )
                for s in scores
            ),
        )

    def latest_answers(self, patient_ids: Sequence[int]) -> Mapping[int, Sequence[HistoryAnswer]]:
        latest = (
            Diagnosis.objects.filter(patient_id__in=list(patient_ids))
            .order_by("patient_id", "-version", "-id")
            .distinct("patient_id")
            .values_list("pk", "patient_id")
        )
        patient_of = dict(latest)
        answers: dict[int, list[HistoryAnswer]] = {}
        for answer in MedicalHistoryAnswer.objects.filter(diagnosis_id__in=patient_of).order_by(
            "item_id"
        ):
            answers.setdefault(patient_of[answer.diagnosis_id], []).append(
                HistoryAnswer(answer.item_id, answer.answer, answer.details)
            )
        return {patient: tuple(found) for patient, found in answers.items()}

    def submitted_in(self, clinic_ids: Sequence[int]) -> Sequence[DiagnosisSummaryDTO]:
        rows = Diagnosis.objects.filter(
            clinic_id__in=list(clinic_ids), status=DiagnosisStatus.SUBMITTED.value
        ).order_by("submitted_at", "id")
        return [summary_dto(row) for row in rows]

    def submitted_count(self) -> int:
        return Diagnosis.objects.filter(status=DiagnosisStatus.SUBMITTED.value).count()

    def to_refer_in(
        self, clinic_ids: Sequence[int], department_ids: Sequence[int]
    ) -> Sequence[tuple[DiagnosisSummaryDTO, int]]:
        planned = Q(
            plan_items__is_active=True,
            plan_items__status=PlanItemStatus.PLANNED.value,
            plan_items__department_id__in=list(department_ids),
        )
        rows = (
            Diagnosis.objects.filter(
                clinic_id__in=list(clinic_ids), status=DiagnosisStatus.APPROVED.value
            )
            .annotate(to_refer=Count("plan_items", filter=planned))
            .filter(to_refer__gt=0)
            .order_by("approved_at", "id")
        )
        return [(summary_dto(row), row.to_refer) for row in rows]


def plan_queryset() -> QuerySet:
    return PlanItem.objects.filter(diagnosis__is_active=True).select_related("diagnosis")


class OrmPlanItemRepository:
    @staticmethod
    def _dto(row: PlanItem) -> PlanItemDTO:
        return plan_item_dto(row, row.diagnosis.patient_id)

    def get_many(self, plan_item_ids: Sequence[int]) -> Sequence[PlanItemDTO]:
        rows = {row.pk: row for row in plan_queryset().filter(pk__in=list(plan_item_ids))}
        return [self._dto(rows[pk]) for pk in plan_item_ids if pk in rows]

    def of_diagnosis(self, diagnosis_id: int) -> Sequence[PlanItemDTO]:
        return [self._dto(row) for row in plan_queryset().filter(diagnosis_id=diagnosis_id)]

    def set_status(
        self, plan_item_ids: Sequence[int], status: PlanItemStatus
    ) -> Sequence[PlanItemDTO]:
        for row in PlanItem.objects.select_for_update().filter(pk__in=list(plan_item_ids)):
            row.status = PlanItemStatus(status).value
            row.save(update_fields=["status"])
        return self.get_many(plan_item_ids)

    def replace(
        self, diagnosis_id: int, entries: Sequence[tuple[PlanEntry, int]]
    ) -> Sequence[PlanItemDTO]:
        existing = {row.pk: row for row in PlanItem.objects.filter(diagnosis_id=diagnosis_id)}
        kept = set()
        for entry, department_id in entries:
            values = {
                "treatment_type_id": entry.treatment_type_id,
                "department_id": department_id,
                "teeth": list(entry.teeth),
                "note": entry.note,
            }
            row = existing.get(entry.id) if entry.id is not None else None
            if row is None:
                PlanItem.objects.create(diagnosis_id=diagnosis_id, **values)
                continue
            kept.add(row.pk)
            changed = [name for name, value in values.items() if getattr(row, name) != value]
            if changed:
                for name in changed:
                    setattr(row, name, values[name])
                row.save(update_fields=changed)
        for pk, row in existing.items():
            if pk not in kept:
                row.deactivate()
        return self.of_diagnosis(diagnosis_id)

    def copy(self, from_diagnosis_id: int, to_diagnosis_id: int) -> Sequence[PlanItemDTO]:
        for row in PlanItem.objects.filter(
            diagnosis_id=from_diagnosis_id, status=PlanItemStatus.PLANNED.value
        ):
            PlanItem.objects.create(
                diagnosis_id=to_diagnosis_id,
                treatment_type_id=row.treatment_type_id,
                department_id=row.department_id,
                teeth=list(row.teeth),
                note=row.note,
                copied_from_id=row.pk,
            )
        return self.of_diagnosis(to_diagnosis_id)

    def sources(self, diagnosis_id: int) -> Mapping[int, int]:
        return dict(
            PlanItem.objects.filter(
                diagnosis_id=diagnosis_id, copied_from__isnull=False
            ).values_list("pk", "copied_from_id")
        )
