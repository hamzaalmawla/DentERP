"""Scheduling query services: reads that depend on the user apply the scope (design
section 8).

P1.5b: the live chair board (the dean and users the dean granted), the supervisor's chair
table for one clinic, and the students a supervisor may seat. None of them carries patient
data.
"""

import hashlib
from collections.abc import Iterable, Mapping, Sequence
from datetime import date

from apps.core.application.dtos import Actor
from apps.core.domain.errors import NotFoundError
from apps.scheduling.domain import roles
from apps.scheduling.domain.board import chair_state, local_now, session_running

from .dtos import (
    BoardChairDTO,
    BoardClinicDTO,
    BoardDTO,
    BoardStudentDTO,
    OccupancyDTO,
    SeatableStudentDTO,
)
from .ports import (
    AcademicsFacade,
    AccountsFacade,
    BoardAccessRepository,
    Clock,
    OccupancyRepository,
    SetupFacade,
)
from .services import ensure_supervisor_of

MAX_SEATABLE = 20


def can_view_board(user_id: int, accounts: AccountsFacade, access: BoardAccessRepository) -> bool:
    """The dean always; anyone else only with an active grant (DB-22, DB-24)."""
    return accounts.has_role(user_id, roles.DEAN) or access.active(user_id) is not None


class _ChairRows:
    """Builds a clinic's card: its session now and every active chair with its state."""

    def __init__(
        self,
        setup: SetupFacade,
        occupancies: OccupancyRepository,
        accounts: AccountsFacade,
        clock: Clock,
    ) -> None:
        self._setup = setup
        self._occupancies = occupancies
        self._accounts = accounts
        self._clock = clock

    def clinics(self, clinic_ids: Sequence[int] | None) -> tuple[BoardClinicDTO, ...]:
        now = self._clock.now()
        clinics = (
            [self._setup.get_clinic(pk) for pk in clinic_ids]
            if clinic_ids is not None
            else list(self._setup.list_clinics())
        )
        open_ = {o.chair_id: o for o in self._occupancies.open_in_clinics([c.id for c in clinics])}
        users = self._accounts.get_users(
            sorted({pk for o in open_.values() for pk in (*o.student_ids, o.seated_by_id)})
        )
        return tuple(self._clinic(clinic, now, open_, users) for clinic in clinics)

    def _clinic(self, clinic, now, open_: Mapping[int, OccupancyDTO], users) -> BoardClinicDTO:
        session = session_running(self._setup.list_sessions(clinic.id), now)
        reserved = (
            self._reserved_chair_ids(clinic.id, local_now(now).date(), session.id)
            if session is not None
            else frozenset()
        )
        chairs = tuple(
            self._chair(chair, open_.get(chair.id), chair.id in reserved, users)
            for chair in self._setup.list_chairs(clinic.id)
        )
        return BoardClinicDTO(
            id=clinic.id,
            number=clinic.number,
            name_ar=clinic.name_ar,
            name_en=clinic.name_en,
            layout_rows=clinic.layout_rows,
            layout_cols=clinic.layout_cols,
            session_id=session.id if session else None,
            session_name_ar=session.name_ar if session else "",
            session_name_en=session.name_en if session else "",
            chairs=chairs,
        )

    def _reserved_chair_ids(self, clinic_id: int, day: date, session_id: int) -> frozenset[int]:
        """The hook for the "reserved" state: chairs planned in the distribution for this
        session with nobody seated yet. P1.8 fills it from its chair assignments; until
        then no chair is reserved."""
        return frozenset()

    @staticmethod
    def _chair(chair, occupancy: OccupancyDTO | None, reserved: bool, users) -> BoardChairDTO:
        state = chair_state(
            in_service=chair.in_service, busy=occupancy is not None, reserved=reserved
        )
        students: tuple[BoardStudentDTO, ...] = ()
        seated_by = None
        if occupancy is not None:
            students = tuple(
                BoardStudentDTO(pk, user.full_name_ar, user.full_name_en, user.university_id)
                for pk in occupancy.student_ids
                if (user := users.get(pk)) is not None
            )
            seated_by = users.get(occupancy.seated_by_id)
        return BoardChairDTO(
            id=chair.id,
            number=chair.number,
            label=chair.label,
            display_name=chair.display_name,
            state=state,
            layout_row=chair.layout_row,
            layout_col=chair.layout_col,
            students=students,
            seated_at=occupancy.seated_at if occupancy else None,
            seated_by_name_ar=seated_by.full_name_ar if seated_by else "",
            seated_by_name_en=seated_by.full_name_en if seated_by else "",
            status_reason="" if chair.in_service else chair.status_reason,
            status_since=None if chair.in_service else chair.status_since,
        )


class ChairBoardQuery:
    """The live chair board (DB-22): every active clinic by number, its session now (or
    closed), and every active chair with its state. Only the dean and users with an active
    grant may read it; anyone else is told it does not exist."""

    def __init__(
        self,
        setup: SetupFacade,
        occupancies: OccupancyRepository,
        access: BoardAccessRepository,
        accounts: AccountsFacade,
        clock: Clock,
    ) -> None:
        self._setup = setup
        self._occupancies = occupancies
        self._access = access
        self._accounts = accounts
        self._clock = clock
        self._rows = _ChairRows(setup, occupancies, accounts, clock)

    def can_view(self, user_id: int) -> bool:
        return can_view_board(user_id, self._accounts, self._access)

    def _ensure_viewer(self, actor: Actor) -> None:
        if not self.can_view(actor.user_id):
            raise NotFoundError()

    def board(self, actor: Actor, clinic_id: int | None = None) -> BoardDTO:
        self._ensure_viewer(actor)
        clinic_ids = [clinic_id] if clinic_id is not None else None
        return BoardDTO(generated_at=self._clock.now(), clinics=self._rows.clinics(clinic_ids))

    def etag(self, actor: Actor) -> str:
        """Changes after a seat, a free, a status change, a layout change, and when a
        session starts or ends in any clinic."""
        self._ensure_viewer(actor)
        now = self._clock.now()
        sessions = [
            (
                clinic.id,
                getattr(session_running(self._setup.list_sessions(clinic.id), now), "id", None),
            )
            for clinic in self._setup.list_clinics()
        ]
        key = repr(
            (
                self._occupancies.version(),
                self._setup.chair_layout_version(),
                local_now(now).date().isoformat(),
                sessions,
            )
        )
        return hashlib.sha256(key.encode()).hexdigest()[:32]


class ChairsNowQuery:
    """The supervisor's chair table for one clinic of their scope (SV-15): the same chair rows
    as the board. Other clinics: 404."""

    def __init__(
        self,
        setup: SetupFacade,
        academics: AcademicsFacade,
        occupancies: OccupancyRepository,
        accounts: AccountsFacade,
        clock: Clock,
    ) -> None:
        self._setup = setup
        self._academics = academics
        self._rows = _ChairRows(setup, occupancies, accounts, clock)

    def chairs_now(self, actor: Actor, clinic_id: int) -> BoardClinicDTO:
        ensure_supervisor_of(actor, clinic_id, self._academics)
        return self._rows.clinics([clinic_id])[0]


class SeatableStudentsQuery:
    """Students a supervisor may seat in a clinic of their scope: first the students of
    courses that run in the clinic this term (academics), then, with a search text, other
    students by name or university ID (accounts). At most 20."""

    def __init__(
        self,
        setup: SetupFacade,
        academics: AcademicsFacade,
        accounts: AccountsFacade,
        occupancies: OccupancyRepository,
    ) -> None:
        self._setup = setup
        self._academics = academics
        self._accounts = accounts
        self._occupancies = occupancies

    def seatable(
        self, actor: Actor, clinic_id: int, query: str = ""
    ) -> Sequence[SeatableStudentDTO]:
        ensure_supervisor_of(actor, clinic_id, self._academics)
        self._setup.get_clinic(clinic_id)
        query = query.strip()
        try:
            eligible = {e.student_id for e in self._academics.eligible_students(clinic_id)}
        except NotFoundError:  # no current term
            eligible = set()
        in_course = [
            user
            for user in self._accounts.get_users(sorted(eligible)).values()
            if roles.STUDENT in user.roles and _matches(user, query)
        ]
        in_course.sort(key=lambda user: (user.full_name_ar, user.id))
        found = [(user, True) for user in in_course[:MAX_SEATABLE]]
        if query and len(found) < MAX_SEATABLE:
            seen = {user.id for user, _course in found}
            found += [
                (user, False)
                for user in self._accounts.search_users(
                    query, role=roles.STUDENT, limit=MAX_SEATABLE
                )
                if user.id not in seen
            ][: MAX_SEATABLE - len(found)]
        seated = _seated_chairs(self._occupancies.open_of_students([u.id for u, _c in found]))
        return tuple(
            SeatableStudentDTO(
                id=user.id,
                name_ar=user.full_name_ar,
                name_en=user.full_name_en,
                university_id=user.university_id,
                in_clinic_course=course,
                chair_id=seated.get(user.id),
            )
            for user, course in found
        )


def _matches(user, query: str) -> bool:
    if not query:
        return True
    q = query.casefold()
    return (
        q in user.full_name_ar.casefold()
        or q in user.full_name_en.casefold()
        or (user.university_id or "").casefold().startswith(q)
    )


def _seated_chairs(occupancies: Iterable[OccupancyDTO]) -> dict[int, int]:
    return {pk: o.chair_id for o in occupancies for pk in o.student_ids}
