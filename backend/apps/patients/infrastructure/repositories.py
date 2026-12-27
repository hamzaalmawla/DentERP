"""ORM adapters of the patients repository ports."""

from collections.abc import Mapping, Sequence
from datetime import date, datetime
from typing import Any

from django.db.models import Exists, OuterRef, Q, QuerySet

from apps.patients.application.dtos import (
    AssignmentDTO,
    AssignmentPurpose,
    PatientDTO,
    PatientPage,
    PatientScope,
    PatientSummaryDTO,
    QueueEntryDTO,
    QueueStatus,
    Sex,
    TransferDTO,
)
from apps.patients.domain.patient import (
    format_file_no,
    normalize_name,
    normalize_national_id,
    normalize_phone,
    single_spaces,
    to_ascii_digits,
)
from apps.patients.models import (
    DiagnosisQueueEntry,
    FileNumberCounter,
    Patient,
    PatientAssignment,
    PatientTransfer,
)

PATIENT_FIELDS = (
    "file_no",
    "full_name",
    "national_id",
    "date_of_birth",
    "sex",
    "job",
    "phone",
    "address",
    "name_normalized",
    "phone_normalized",
)


def patient_dto(row: Patient) -> PatientDTO:
    return PatientDTO(
        id=row.pk,
        file_no=row.file_no,
        full_name=row.full_name,
        sex=Sex(row.sex),
        registered_at=row.created_at,
        date_of_birth=row.date_of_birth,
        national_id=row.national_id,
        phone=row.phone,
        job=row.job,
        address=row.address,
        is_active=row.is_active,
    )


def scope_filter(queryset: QuerySet, scope: PatientScope) -> QuerySet:
    """The patients of ``queryset`` the scope may see (design section 8)."""
    if scope.everything:
        return queryset
    rule = Q(pk__in=[])
    if scope.student_id is not None:
        rule |= Q(
            Exists(
                PatientAssignment.objects.filter(
                    patient=OuterRef("pk"), student_id=scope.student_id, active=True
                )
            )
        )
    if scope.clinic_ids:
        rule |= Q(
            Exists(
                DiagnosisQueueEntry.objects.filter(
                    patient=OuterRef("pk"), clinic_id__in=scope.clinic_ids
                )
            )
        )
    if scope.student_ids:
        rule |= Q(
            Exists(
                PatientAssignment.objects.filter(
                    patient=OuterRef("pk"), student_id__in=scope.student_ids, active=True
                )
            )
        )
    return queryset.filter(rule)


def search_filter(queryset: QuerySet, text: str) -> QuerySet:
    """DB-10: a file number, a national ID, a name or a phone, or part of one."""
    raw = single_spaces(to_ascii_digits(text))
    if not raw:
        return queryset
    rule = Q(file_no__contains=raw)
    name = normalize_name(raw)
    if name:
        rule |= Q(name_normalized__contains=name)
    digits = normalize_phone(raw)
    if digits:
        rule |= Q(phone_normalized__contains=digits)
        national_id = normalize_national_id(raw)
        if national_id:
            rule |= Q(national_id=national_id)
    return queryset.filter(rule)


class OrmPatientRepository:
    def get(self, patient_id: int) -> PatientDTO | None:
        row = Patient.objects.filter(pk=patient_id).first()
        return patient_dto(row) if row else None

    def summaries(self, patient_ids: Sequence[int]) -> Sequence[PatientSummaryDTO]:
        rows = Patient.objects.filter(pk__in=list(patient_ids)).order_by("pk")
        return [patient_dto(row).summary() for row in rows]

    def with_national_id(
        self, national_id: str, *, exclude_id: int | None = None
    ) -> PatientSummaryDTO | None:
        row = Patient.all_objects.filter(national_id=national_id).exclude(pk=exclude_id).first()
        return patient_dto(row).summary() if row else None

    def same_name_and_phone(
        self, name_normalized: str, phone_normalized: str, *, exclude_id: int | None = None
    ) -> Sequence[PatientSummaryDTO]:
        rows = Patient.objects.filter(
            name_normalized=name_normalized, phone_normalized=phone_normalized
        ).exclude(pk=exclude_id)
        return [patient_dto(row).summary() for row in rows.order_by("file_no")]

    def create(self, values: Mapping[str, Any]) -> PatientDTO:
        row = Patient(**{name: values[name] for name in PATIENT_FIELDS if name in values})
        row.save()
        return patient_dto(row)

    def update(self, patient_id: int, values: Mapping[str, Any]) -> PatientDTO:
        row = Patient.objects.get(pk=patient_id)
        for name in PATIENT_FIELDS:
            if name in values and name != "file_no":
                setattr(row, name, values[name])
        row.save()
        return patient_dto(row)

    def registered_count(self, from_day: date, to_day: date) -> int:
        # ``__date`` uses the current time zone (Asia/Damascus).
        return Patient.objects.filter(created_at__date__range=(from_day, to_day)).count()

    def search(self, scope: PatientScope, text: str, offset: int, limit: int) -> PatientPage:
        rows = search_filter(scope_filter(Patient.objects.all(), scope), text)
        total = rows.count()
        page = rows.order_by("-created_at", "-id")[offset : offset + limit]
        return PatientPage(total=total, items=tuple(patient_dto(row) for row in page))

    def get_in_scope(self, scope: PatientScope, patient_id: int) -> PatientDTO | None:
        row = scope_filter(Patient.objects.filter(pk=patient_id), scope).first()
        return patient_dto(row) if row else None


class OrmFileNumberGenerator:
    """A counter row per year, locked until the registering transaction ends."""

    def next_file_no(self, year: int) -> str:
        FileNumberCounter.all_objects.get_or_create(year=year)
        counter = FileNumberCounter.all_objects.select_for_update().get(year=year)
        counter.last_number += 1
        counter.save(update_fields=["last_number"])
        return format_file_no(year, counter.last_number)


def assignment_dto(row: PatientAssignment) -> AssignmentDTO:
    return AssignmentDTO(
        id=row.pk,
        patient_id=row.patient_id,
        student_id=row.student_id,
        purpose=AssignmentPurpose(row.purpose),
        active=row.active,
        started_at=row.started_at,
        case_id=row.case_id,
        ended_at=row.ended_at,
    )


class OrmAssignmentRepository:
    def active(
        self,
        patient_id: int,
        *,
        student_id: int | None = None,
        purpose: AssignmentPurpose | None = None,
        case_id: int | None = None,
        any_case: bool = True,
    ) -> Sequence[AssignmentDTO]:
        rows = PatientAssignment.objects.filter(patient_id=patient_id, active=True)
        if student_id is not None:
            rows = rows.filter(student_id=student_id)
        if purpose is not None:
            rows = rows.filter(purpose=AssignmentPurpose(purpose).value)
        if not any_case:
            rows = (
                rows.filter(case_id=case_id)
                if case_id is not None
                else rows.filter(case_id__isnull=True)
            )
        elif case_id is not None:
            rows = rows.filter(case_id=case_id)
        return [assignment_dto(row) for row in rows.order_by("started_at", "id")]

    def create(
        self,
        patient_id: int,
        student_id: int,
        purpose: AssignmentPurpose,
        case_id: int | None,
        at: datetime,
    ) -> AssignmentDTO:
        row = PatientAssignment(
            patient_id=patient_id,
            student_id=student_id,
            purpose=AssignmentPurpose(purpose).value,
            case_id=case_id,
            started_at=at,
        )
        row.save()
        return assignment_dto(row)

    def end(self, assignment_id: int, at: datetime) -> AssignmentDTO:
        row = PatientAssignment.objects.get(pk=assignment_id)
        row.active = False
        row.ended_at = at
        row.save(update_fields=["active", "ended_at"])
        return assignment_dto(row)


def queue_entry_dto(row: DiagnosisQueueEntry) -> QueueEntryDTO:
    return QueueEntryDTO(
        id=row.pk,
        patient=patient_dto(row.patient).summary(),
        clinic_id=row.clinic_id,
        status=QueueStatus(row.status),
        sent_at=row.sent_at,
        assigned_student_id=row.assigned_student_id,
        assigned_at=row.assigned_at,
        cancel_reason=row.cancel_reason or None,
        cancelled_at=row.cancelled_at,
    )


def queue_queryset() -> QuerySet:
    return DiagnosisQueueEntry.objects.filter(patient__is_active=True).select_related("patient")


class OrmDiagnosisQueueRepository:
    def get(self, entry_id: int, *, for_update: bool = False) -> QueueEntryDTO | None:
        rows = queue_queryset()
        if for_update:
            rows = rows.select_for_update(of=("self",))
        row = rows.filter(pk=entry_id).first()
        return queue_entry_dto(row) if row else None

    def waiting_entry(self, patient_id: int) -> QueueEntryDTO | None:
        row = queue_queryset().filter(patient_id=patient_id, status=QueueStatus.WAITING).first()
        return queue_entry_dto(row) if row else None

    def create(self, patient_id: int, clinic_id: int, at: datetime) -> QueueEntryDTO:
        row = DiagnosisQueueEntry(patient_id=patient_id, clinic_id=clinic_id, sent_at=at)
        row.save()
        return queue_entry_dto(queue_queryset().get(pk=row.pk))

    def mark_assigned(
        self, entry_id: int, student_id: int, by_id: int, at: datetime
    ) -> QueueEntryDTO:
        row = queue_queryset().get(pk=entry_id)
        row.status = QueueStatus.ASSIGNED.value
        row.assigned_student_id = student_id
        row.assigned_by_id = by_id
        row.assigned_at = at
        row.save(update_fields=["status", "assigned_student", "assigned_by", "assigned_at"])
        return queue_entry_dto(row)

    def assigned_entries(self, patient_id: int) -> Sequence[QueueEntryDTO]:
        rows = queue_queryset().filter(patient_id=patient_id, status=QueueStatus.ASSIGNED)
        return [queue_entry_dto(row) for row in rows.order_by("-sent_at", "-id")]

    def mark_done(self, entry_id: int) -> QueueEntryDTO:
        row = queue_queryset().get(pk=entry_id)
        row.status = QueueStatus.DONE.value
        row.save(update_fields=["status"])
        return queue_entry_dto(row)

    def mark_cancelled(self, entry_id: int, reason: str, by_id: int, at: datetime) -> QueueEntryDTO:
        row = queue_queryset().get(pk=entry_id)
        row.status = QueueStatus.CANCELLED.value
        row.cancel_reason = reason
        row.cancelled_by_id = by_id
        row.cancelled_at = at
        row.save(update_fields=["status", "cancel_reason", "cancelled_by", "cancelled_at"])
        return queue_entry_dto(row)

    def waiting_count(self, clinic_ids: Sequence[int] | None) -> int:
        rows = queue_queryset().filter(status=QueueStatus.WAITING)
        if clinic_ids is not None:
            rows = rows.filter(clinic_id__in=clinic_ids)
        return rows.count()

    def entries(
        self,
        *,
        clinic_ids: Sequence[int] | None = None,
        status: QueueStatus | None = None,
        sent_on: date | None = None,
    ) -> Sequence[QueueEntryDTO]:
        rows = queue_queryset()
        if clinic_ids is not None:
            rows = rows.filter(clinic_id__in=clinic_ids)
        if status is not None:
            rows = rows.filter(status=QueueStatus(status).value)
        if sent_on is not None:
            rows = rows.filter(sent_at__date=sent_on)
        return [queue_entry_dto(row) for row in rows.order_by("sent_at", "id")]


class OrmTransferRepository:
    def create(
        self,
        patient_id: int,
        from_student_id: int,
        to_student_id: int,
        reason: str,
        by_id: int,
        at: datetime,
        moved_case_ids: Sequence[int],
    ) -> TransferDTO:
        row = PatientTransfer(
            patient_id=patient_id,
            from_student_id=from_student_id,
            to_student_id=to_student_id,
            reason=reason,
            by_id=by_id,
            at=at,
            moved_case_ids=list(moved_case_ids),
        )
        row.save()
        return TransferDTO(
            id=row.pk,
            patient_id=patient_id,
            from_student_id=from_student_id,
            to_student_id=to_student_id,
            reason=reason,
            by_id=by_id,
            at=at,
            moved_case_ids=tuple(moved_case_ids),
        )
