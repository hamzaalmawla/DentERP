"""ORM adapters of the scheduling repository ports (P1.5b; P1.8 adds the distribution)."""

from collections.abc import Sequence
from datetime import date, datetime

from django.db import IntegrityError, connection, transaction
from django.db.models import Count, Max, Prefetch

from apps.scheduling.application.dtos import (
    BoardAccessDTO,
    ChairAssignmentDTO,
    NewOccupancy,
    OccupancyDTO,
    OccupancyEndReason,
    SavedDistributionDTO,
)
from apps.scheduling.domain.errors import ChairBusyError, StudentTwiceError
from apps.scheduling.models import (
    Attendance,
    ChairAssignment,
    ChairBoardAccess,
    ChairOccupancy,
    OccupancyStudent,
)

# Namespaces of the PostgreSQL advisory locks taken while seating.
_CHAIR_LOCK = 51_001
_STUDENT_LOCK = 51_002
_DISTRIBUTION_LOCK = 51_003
_EVERY_CLINIC = 0  # no clinic has this id


def _occupancy(row: ChairOccupancy) -> OccupancyDTO:
    return OccupancyDTO(
        id=row.pk,
        chair_id=row.chair_id,
        clinic_id=row.clinic_id,
        day=row.date,
        session_id=row.session_id,
        student_ids=tuple(s.student_id for s in row.active_students),
        seated_by_id=row.seated_by_id,
        seated_at=row.seated_at,
        ends_at=row.ends_at,
        freed_by_id=row.freed_by_id,
        freed_at=row.freed_at,
        end_reason=OccupancyEndReason(row.end_reason) if row.end_reason else None,
    )


def _rows():
    return ChairOccupancy.objects.prefetch_related(
        Prefetch(
            "students",
            queryset=OccupancyStudent.objects.order_by("pk"),
            to_attr="active_students",
        )
    )


class OrmOccupancyRepository:
    def lock_for_seating(self, chair_id: int, student_ids: Sequence[int]) -> None:
        keys = [(_CHAIR_LOCK, chair_id), *((_STUDENT_LOCK, pk) for pk in sorted(student_ids))]
        with connection.cursor() as cursor:
            for namespace, pk in keys:
                cursor.execute("SELECT pg_advisory_xact_lock(%s, %s)", [namespace, pk])

    def open_on_chair(self, chair_id: int) -> OccupancyDTO | None:
        pk = (
            ChairOccupancy.objects.select_for_update()
            .filter(chair_id=chair_id, freed_at__isnull=True)
            .values_list("pk", flat=True)
            .first()
        )
        if pk is None:
            return None
        return _occupancy(_rows().get(pk=pk))

    def open_of_students(self, student_ids: Sequence[int]) -> Sequence[OccupancyDTO]:
        rows = (
            _rows()
            .filter(freed_at__isnull=True, students__student_id__in=list(student_ids))
            .distinct()
        )
        return [_occupancy(row) for row in rows.order_by("pk")]

    def open_in_clinics(self, clinic_ids: Sequence[int] | None = None) -> Sequence[OccupancyDTO]:
        rows = _rows().filter(freed_at__isnull=True)
        if clinic_ids is not None:
            rows = rows.filter(clinic_id__in=list(clinic_ids))
        return [_occupancy(row) for row in rows.order_by("pk")]

    def create(self, occupancy: NewOccupancy) -> OccupancyDTO:
        try:
            with transaction.atomic():
                row = ChairOccupancy.objects.create(
                    chair_id=occupancy.chair_id,
                    clinic_id=occupancy.clinic_id,
                    date=occupancy.day,
                    session_id=occupancy.session_id,
                    ends_at=occupancy.ends_at,
                    seated_by_id=occupancy.seated_by_id,
                    seated_at=occupancy.seated_at,
                )
        except IntegrityError:
            raise ChairBusyError() from None
        OccupancyStudent.objects.bulk_create(
            OccupancyStudent(occupancy=row, student_id=pk) for pk in occupancy.student_ids
        )
        return _occupancy(_rows().get(pk=row.pk))

    def close(
        self,
        occupancy_id: int,
        *,
        by_user_id: int | None,
        at: datetime,
        reason: OccupancyEndReason,
    ) -> OccupancyDTO:
        row = ChairOccupancy.objects.get(pk=occupancy_id)
        row.freed_by_id = by_user_id
        row.freed_at = at
        row.end_reason = OccupancyEndReason(reason).value
        row.save(update_fields=["freed_by", "freed_at", "end_reason", "updated_at"])
        return _occupancy(_rows().get(pk=row.pk))

    def finished(self, now: datetime) -> Sequence[OccupancyDTO]:
        ids = list(
            ChairOccupancy.objects.select_for_update(skip_locked=True)
            .filter(freed_at__isnull=True, ends_at__lte=now)
            .values_list("pk", flat=True)
        )
        return [_occupancy(row) for row in _rows().filter(pk__in=ids).order_by("pk")]

    def on_day(self, clinic_id: int, day: date) -> Sequence[OccupancyDTO]:
        rows = _rows().filter(clinic_id=clinic_id, date=day).order_by("seated_at", "pk")
        return [_occupancy(row) for row in rows]

    def version(self) -> str:
        found = ChairOccupancy.all_objects.aggregate(t=Max("updated_at"), n=Count("pk"))
        newest = found["t"].isoformat() if found["t"] else "0"
        return f"{newest}/{found['n']}"


def _grant(row: ChairBoardAccess) -> BoardAccessDTO:
    return BoardAccessDTO(row.pk, row.user_id, row.granted_by_id, row.granted_at)


class OrmBoardAccessRepository:
    def active(self, user_id: int) -> BoardAccessDTO | None:
        row = ChairBoardAccess.objects.filter(user_id=user_id).first()
        return _grant(row) if row else None

    def list_active(self) -> Sequence[BoardAccessDTO]:
        return [_grant(row) for row in ChairBoardAccess.objects.order_by("-granted_at", "-pk")]

    def grant(self, user_id: int, *, by_user_id: int, at: datetime) -> BoardAccessDTO:
        row = ChairBoardAccess.objects.create(
            user_id=user_id, granted_by_id=by_user_id, granted_at=at
        )
        return _grant(row)

    def revoke(self, grant_id: int) -> None:
        ChairBoardAccess.objects.get(pk=grant_id).deactivate()

    def version(self) -> str:
        found = ChairBoardAccess.all_objects.aggregate(t=Max("updated_at"), n=Count("pk"))
        return f"{found['t'].isoformat() if found['t'] else '0'}/{found['n']}"


# --- Distribution and attendance (P1.8) -----------------------------------------------------


def _assignment(row: ChairAssignment) -> ChairAssignmentDTO:
    try:
        present = row.attendance.present
    except Attendance.DoesNotExist:
        present = None
    return ChairAssignmentDTO(
        id=row.pk,
        day=row.date,
        session_id=row.session_id,
        clinic_id=row.clinic_id,
        chair_id=row.chair_id,
        course_id=row.course_id,
        student_id=row.student_id,
        present=present,
    )


def _assignments():
    return ChairAssignment.objects.select_related("attendance").order_by(
        "date", "session__order", "session_id", "chair__number", "pk"
    )


class OrmChairAssignmentRepository:
    def lock_clinic(self, clinic_id: int) -> None:
        with connection.cursor() as cursor:
            cursor.execute("SELECT pg_advisory_xact_lock(%s, %s)", [_DISTRIBUTION_LOCK, clinic_id])

    def lock_all(self) -> None:
        self.lock_clinic(_EVERY_CLINIC)

    def get(self, assignment_id: int) -> ChairAssignmentDTO | None:
        row = _assignments().filter(pk=assignment_id).first()
        return _assignment(row) if row else None

    def in_range(self, clinic_id: int, start: date, end: date) -> Sequence[ChairAssignmentDTO]:
        rows = _assignments().filter(clinic_id=clinic_id, date__range=(start, end))
        return [_assignment(row) for row in rows]

    def of_students(
        self, student_ids: Sequence[int], start: date, end: date
    ) -> Sequence[ChairAssignmentDTO]:
        rows = _assignments().filter(student_id__in=list(student_ids), date__range=(start, end))
        return [_assignment(row) for row in rows]

    def in_clinics_on(self, clinic_ids: Sequence[int], day: date) -> Sequence[ChairAssignmentDTO]:
        rows = _assignments().filter(clinic_id__in=list(clinic_ids), date=day)
        return [_assignment(row) for row in rows]

    def for_chair(self, chair_id: int, from_day: date) -> Sequence[ChairAssignmentDTO]:
        rows = _assignments().filter(chair_id=chair_id, date__gte=from_day)
        return [_assignment(row) for row in rows]

    def replace_slot(
        self,
        clinic_id: int,
        course_id: int,
        day: date,
        session_id: int,
        placements: Sequence[tuple[int, int]],
    ) -> SavedDistributionDTO:
        wanted = {student_id: chair_id for chair_id, student_id in placements}
        current = ChairAssignment.objects.filter(
            clinic_id=clinic_id, course_id=course_id, date=day, session_id=session_id
        )
        added = removed = kept = 0
        for row in current:
            chair_id = wanted.pop(row.student_id, None)
            if chair_id is None:
                row.deactivate()
                removed += 1
                continue
            if row.chair_id != chair_id:
                row.chair_id = chair_id
                row.save(update_fields=["chair", "updated_at", "updated_by"])
            kept += 1
        for student_id, chair_id in wanted.items():
            try:
                with transaction.atomic():
                    ChairAssignment.objects.create(
                        clinic_id=clinic_id,
                        chair_id=chair_id,
                        date=day,
                        session_id=session_id,
                        course_id=course_id,
                        student_id=student_id,
                    )
            except IntegrityError:
                raise StudentTwiceError(student_id, day, session_id) from None
            added += 1
        return SavedDistributionDTO(added=added, removed=removed, kept=kept)

    def move(self, assignment_id: int, chair_id: int) -> ChairAssignmentDTO:
        row = ChairAssignment.objects.get(pk=assignment_id)
        row.chair_id = chair_id
        row.save(update_fields=["chair", "updated_at", "updated_by"])
        return _assignment(_assignments().get(pk=row.pk))

    def mark(
        self, assignment_id: int, present: bool, *, by_user_id: int, at: datetime
    ) -> ChairAssignmentDTO:
        Attendance.all_objects.update_or_create(
            chair_assignment_id=assignment_id,
            defaults={"present": present, "marked_by_id": by_user_id, "marked_at": at},
        )
        return _assignment(_assignments().get(pk=assignment_id))

    def version(self) -> str:
        found = ChairAssignment.all_objects.aggregate(t=Max("updated_at"), n=Count("pk"))
        return f"{found['t'].isoformat() if found['t'] else '0'}/{found['n']}"
