"""The accounts module's public functions (P1.2, docs/contracts.md).

Other modules call these, never accounts' models or repositories. They read users as
``UserSummaryDTO`` (active users only) and import students. Roles are named by their code
(``"student"``, ``"supervisor"``, …).
"""

from collections.abc import Mapping, Sequence
from typing import TYPE_CHECKING, Protocol, runtime_checkable

from apps.core.application.dtos import Actor
from apps.core.domain.errors import NotFoundError

from .dtos import StudentImportResult, StudentRow, UserSummaryDTO

if TYPE_CHECKING:  # the facade file imports only its DTOs and core at run time (P0.5)
    from .ports import UserDirectory
    from .services import ImportPasswords, ImportStudents


@runtime_checkable
class AccountsFacade(Protocol):
    def get_user(self, user_id: int) -> UserSummaryDTO:
        """An active user. ``NotFoundError`` for a missing or deactivated user."""
        ...

    def has_role(self, user_id: int, role: str) -> bool:
        """True when the user is active and holds ``role``."""
        ...

    def users_with_role(self, role: str) -> Sequence[UserSummaryDTO]:
        """Active users holding ``role``, by Arabic name (choices on the dashboard)."""
        ...

    def find_by_university_id(self, university_id: str) -> UserSummaryDTO | None:
        """The active user with this university ID, or ``None``."""
        ...

    def get_users(self, user_ids: Sequence[int]) -> Mapping[int, UserSummaryDTO]:
        """P1.5b: the active users among the ids, by id; missing and deactivated users are
        left out (one query for many names, the live chair board)."""
        ...

    def search_users(
        self, query: str, *, role: str | None = None, limit: int = 20
    ) -> Sequence[UserSummaryDTO]:
        """P1.5b: active users whose name (Arabic or English) contains ``query`` or whose
        university ID starts with it, holding ``role`` when given; by Arabic name, at most
        ``limit``. An empty query finds nobody."""
        ...

    def import_students(
        self, actor: Actor, students: Sequence[StudentRow], *, password_key: str
    ) -> Sequence[StudentImportResult]:
        """Create or update student accounts, one result per row in order (US-03). The new
        students' temporary passwords are derived from ``password_key``, a random value the
        caller keeps for as long as ``temporary_passwords`` may show them.

        Only the system administrator may import (``permission_denied``). A refused row has
        the outcome ``rejected`` with the error's code and message; the other rows are saved.
        Safe to run twice: a university ID already there is updated, never created again.
        """
        ...

    def temporary_passwords(
        self, actor: Actor, *, password_key: str, university_ids: Sequence[str]
    ) -> Mapping[str, str]:
        """The passwords ``import_students`` gave the students it created with this key, by
        university ID (US-03). Only the system administrator (``permission_denied``). Ask only
        for students that import created: for anyone else the answer means nothing."""
        ...


class AccountsFacadeService:
    """The accounts facade the container hands out."""

    def __init__(
        self,
        *,
        directory: "UserDirectory",
        import_students: "ImportStudents",
        import_passwords: "ImportPasswords",
    ) -> None:
        self._directory = directory
        self._import_students = import_students
        self._import_passwords = import_passwords

    def get_user(self, user_id: int) -> UserSummaryDTO:
        user = self._directory.summary(user_id)
        if user is None:
            raise NotFoundError()
        return user

    def has_role(self, user_id: int, role: str) -> bool:
        user = self._directory.summary(user_id)
        return user is not None and role in user.roles

    def users_with_role(self, role: str) -> Sequence[UserSummaryDTO]:
        return tuple(self._directory.with_role(role))

    def find_by_university_id(self, university_id: str) -> UserSummaryDTO | None:
        university_id = university_id.strip()
        return self._directory.by_university_id(university_id) if university_id else None

    def get_users(self, user_ids: Sequence[int]) -> Mapping[int, UserSummaryDTO]:
        ids = sorted(set(user_ids))
        return {user.id: user for user in self._directory.summaries(ids)} if ids else {}

    def search_users(
        self, query: str, *, role: str | None = None, limit: int = 20
    ) -> Sequence[UserSummaryDTO]:
        query = query.strip()
        if not query or limit < 1:
            return ()
        return tuple(self._directory.search(query, role=role, limit=limit))

    def import_students(
        self, actor: Actor, students: Sequence[StudentRow], *, password_key: str
    ) -> Sequence[StudentImportResult]:
        return tuple(self._import_students.execute(actor, students, password_key))

    def temporary_passwords(
        self, actor: Actor, *, password_key: str, university_ids: Sequence[str]
    ) -> Mapping[str, str]:
        return self._import_passwords.execute(actor, password_key, university_ids)
