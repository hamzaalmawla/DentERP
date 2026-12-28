"""ORM adapters of the workcards repository ports."""

from collections.abc import Mapping, Sequence
from datetime import date
from typing import Any

from django.db import IntegrityError, transaction
from django.db.models import Count, Exists, IntegerField, OuterRef, Q, QuerySet
from django.db.models.functions import Cast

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
from apps.workcards.models import Case, StepRecord, WorkCard

_CARD_NO_TRIES = 5


def card_dto(row: WorkCard) -> WorkCardDTO:
    return WorkCardDTO(
        id=row.pk,
        enrollment_id=row.enrollment_id,
        student_id=row.student_id,
        course_id=row.course_id,
        card_no=row.card_no,
        term_id=row.term_id,
    )


def case_dto(row: Case) -> CaseDTO:
    """``row`` comes with its work card (``case_queryset``)."""
    return CaseDTO(
        id=row.pk,
        work_card_id=row.work_card_id,
        student_id=row.work_card.student_id,
        patient_id=row.patient_id,
        case_type_id=row.case_type_id,
        clinic_id=row.clinic_id,
        status=CaseStatus(row.status),
        tooth=row.tooth,
        referral_id=row.referral_id,
        course_id=row.work_card.course_id,
        exercise_no=row.exercise_no,
        completed_by_id=row.completed_by_id,
        completed_at=row.completed_at,
        created_at=row.created_at,
    )


def step_dto(row: StepRecord) -> StepDTO:
    return StepDTO(
        id=row.pk,
        case_id=row.case_id,
        order=row.order,
        template_id=row.template_id,
        status=StepStatus(row.status),
        student_id=row.student_id,
        supervisor_id=row.supervisor_id,
        grade_value=row.grade_value,
        grade_code=row.grade_code or None,
        submitted_at=row.submitted_at,
        approved_at=row.approved_at,
        name_ar=row.name_ar,
        name_en=row.name_en,
        grading_scheme_id=row.grading_scheme_id,
        photo_required=row.photo_required,
        xray_required=row.xray_required,
        note=row.note,
        comment=row.comment,
        returned_at=row.returned_at,
    )


def case_queryset() -> QuerySet:
    return Case.objects.filter(work_card__is_active=True).select_related("work_card")


class OrmWorkCardRepository:
    def get(self, card_id: int) -> WorkCardDTO | None:
        row = WorkCard.objects.filter(pk=card_id).first()
        return card_dto(row) if row else None

    def get_for_enrollment(self, enrollment_id: int) -> WorkCardDTO | None:
        row = WorkCard.objects.filter(enrollment_id=enrollment_id).first()
        return card_dto(row) if row else None

    def create(
        self, enrollment_id: int, student_id: int, course_id: int, term_id: int
    ) -> WorkCardDTO:
        for _try in range(_CARD_NO_TRIES):
            existing = WorkCard.all_objects.filter(enrollment_id=enrollment_id).first()
            if existing is not None:
                return card_dto(existing)
            row = WorkCard(
                enrollment_id=enrollment_id,
                student_id=student_id,
                course_id=course_id,
                term_id=term_id,
                card_no=str(self._next_no(term_id)),
            )
            try:
                with transaction.atomic():
                    row.save()
            except IntegrityError:
                continue  # another card took the number (or the enrollment) meanwhile
            return card_dto(row)
        raise ConflictError("card_no_taken", _("Try again: the card number was just taken."))

    @staticmethod
    def _next_no(term_id: int) -> int:
        numbers = (
            WorkCard.all_objects.filter(term_id=term_id, card_no__regex=r"^[0-9]+$")
            .annotate(number=Cast("card_no", output_field=IntegerField()))
            .order_by("-number")
            .values_list("number", flat=True)
        )
        return (numbers.first() or 0) + 1

    def find(
        self,
        *,
        term_id: int | None = None,
        student_id: int | None = None,
        course_ids: Sequence[int] | None = None,
    ) -> Sequence[WorkCardDTO]:
        rows = WorkCard.objects.all()
        if term_id is not None:
            rows = rows.filter(term_id=term_id)
        if student_id is not None:
            rows = rows.filter(student_id=student_id)
        if course_ids is not None:
            rows = rows.filter(course_id__in=list(course_ids))
        return [card_dto(row) for row in rows.order_by("course_id", "id")]


class OrmCaseRepository:
    def get(self, case_id: int, *, for_update: bool = False) -> CaseDTO | None:
        rows = case_queryset()
        if for_update:
            rows = rows.select_for_update(of=("self",))
        row = rows.filter(pk=case_id).first()
        return case_dto(row) if row else None

    def get_many(self, case_ids: Sequence[int]) -> Sequence[CaseDTO]:
        return [case_dto(row) for row in case_queryset().filter(pk__in=list(case_ids))]

    def for_referral(self, referral_id: int) -> CaseDTO | None:
        row = case_queryset().filter(referral_id=referral_id).first()
        return case_dto(row) if row else None

    def open_for(self, patient_id: int, student_id: int) -> Sequence[CaseDTO]:
        rows = case_queryset().filter(
            patient_id=patient_id,
            work_card__student_id=student_id,
            status=CaseStatus.OPEN.value,
        )
        return [case_dto(row) for row in rows.order_by("id")]

    def of_cards(self, card_ids: Sequence[int]) -> Sequence[CaseDTO]:
        rows = case_queryset().filter(work_card_id__in=list(card_ids))
        return [case_dto(row) for row in rows.order_by("-created_at", "-id")]

    def create(self, values: Mapping[str, Any]) -> CaseDTO:
        row = Case(**{name: values[name] for name in CASE_FIELDS if name in values})
        try:
            with transaction.atomic():
                row.save()
        except IntegrityError:
            raise ConflictError("case_exists", _("The referral already has a case.")) from None
        return self.get(row.pk)

    def update(self, case_id: int, values: Mapping[str, Any]) -> None:
        row = Case.objects.get(pk=case_id)
        names = [name for name in CASE_FIELDS if name in values]
        for name in names:
            setattr(row, name, values[name])
        row.save(update_fields=names)

    def ready_to_complete(
        self, *, clinic_ids: Sequence[int], course_ids: Sequence[int]
    ) -> Sequence[CaseDTO]:
        steps = StepRecord.objects.filter(case_id=OuterRef("pk"))
        rows = (
            Case.objects.filter(status=CaseStatus.OPEN.value)
            .filter(
                Q(clinic_id__in=list(clinic_ids)) | Q(work_card__course_id__in=list(course_ids))
            )
            .filter(Exists(steps), ~Exists(steps.exclude(status=StepStatus.APPROVED.value)))
            .select_related("work_card")
            .order_by("id")
        )
        return [case_dto(row) for row in rows]

    def count_on_card(self, card_id: int, case_type_id: int) -> int:
        return Case.all_objects.filter(work_card_id=card_id, case_type_id=case_type_id).count()

    def completed_counts(self, card_id: int) -> Mapping[int, int]:
        rows = (
            Case.objects.filter(work_card_id=card_id, status=CaseStatus.COMPLETED.value)
            .values("case_type_id")
            .annotate(n=Count("id"))
        )
        return {row["case_type_id"]: row["n"] for row in rows}


class OrmStepRepository:
    def get(self, step_id: int, *, for_update: bool = False) -> StepDTO | None:
        rows = StepRecord.objects.filter(case__is_active=True)
        if for_update:
            rows = rows.select_for_update(of=("self",))
        row = rows.filter(pk=step_id).first()
        return step_dto(row) if row else None

    def get_many(self, step_ids: Sequence[int]) -> Sequence[StepDTO]:
        rows = StepRecord.objects.filter(case__is_active=True, pk__in=list(step_ids))
        return [step_dto(row) for row in rows]

    def of_case(self, case_id: int) -> Sequence[StepDTO]:
        return [
            step_dto(row) for row in StepRecord.objects.filter(case_id=case_id).order_by("order")
        ]

    def of_cases(self, case_ids: Sequence[int]) -> Mapping[int, Sequence[StepDTO]]:
        found: dict[int, list[StepDTO]] = {}
        for row in StepRecord.objects.filter(case_id__in=list(case_ids)).order_by(
            "case_id", "order"
        ):
            found.setdefault(row.case_id, []).append(step_dto(row))
        return found

    def create_from(self, case_id: int, templates: Sequence[StepTemplateDTO]) -> Sequence[StepDTO]:
        for template in templates:
            StepRecord.objects.create(
                case_id=case_id,
                template_id=template.id,
                order=template.order,
                name_ar=template.name_ar,
                name_en=template.name_en,
                grading_scheme_id=template.grading_scheme_id,
                photo_required=template.photo_required,
                xray_required=template.xray_required,
            )
        return self.of_case(case_id)

    def update(self, step_id: int, values: Mapping[str, Any]) -> None:
        row = StepRecord.objects.get(pk=step_id)
        names = [name for name in STEP_FIELDS if name in values]
        for name in names:
            setattr(row, name, values[name])
        row.save(update_fields=names)

    def waiting(
        self, *, clinic_ids: Sequence[int], course_ids: Sequence[int]
    ) -> Sequence[WaitingStepDTO]:
        rows = (
            self._waiting()
            .filter(
                Q(case__clinic_id__in=list(clinic_ids))
                | Q(case__work_card__course_id__in=list(course_ids))
            )
            .select_related("case", "case__work_card")
            .order_by("submitted_at", "id")
        )
        return [WaitingStepDTO(step_dto(row), case_dto(row.case)) for row in rows]

    def waiting_count(self) -> int:
        return self._waiting().count()

    @staticmethod
    def _waiting():
        return StepRecord.objects.filter(
            status=StepStatus.SUBMITTED.value,
            case__is_active=True,
            case__status=CaseStatus.OPEN.value,
        )

    def approved_on(self, clinic_id: int, day: date) -> Sequence[StepDTO]:
        # ``__date`` uses the current time zone (Asia/Damascus).
        rows = StepRecord.objects.filter(
            status=StepStatus.APPROVED.value,
            case__is_active=True,
            case__clinic_id=clinic_id,
            approved_at__date=day,
        ).order_by("approved_at", "id")
        return [step_dto(row) for row in rows]
