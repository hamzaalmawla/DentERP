"""Who a diagnosis may be sent to (ST-06): the one rule behind both the list the student
chooses from (``DiagnosisReviewerQueries``) and the check of ``SubmitDiagnosis``.

A reviewer holds the supervisor role, works in the diagnosis' clinic (``supervisor_clinic_ids``)
and is not the student who wrote it (BR-07).
"""

from apps.accounts.application.dtos import UserSummaryDTO
from apps.diagnosis.domain import roles

from .dtos import DiagnosisSummaryDTO
from .ports import AcademicsFacade, AccountsFacade


def _covers(academics: AcademicsFacade, diagnosis: DiagnosisSummaryDTO, supervisor_id: int) -> bool:
    return (
        supervisor_id != diagnosis.student_id
        and diagnosis.clinic_id in academics.supervisor_clinic_ids(supervisor_id)
    )


def may_review(
    accounts: AccountsFacade,
    academics: AcademicsFacade,
    diagnosis: DiagnosisSummaryDTO,
    user_id: int,
) -> bool:
    return accounts.has_role(user_id, roles.SUPERVISOR) and _covers(academics, diagnosis, user_id)


def reviewers_of(
    accounts: AccountsFacade, academics: AcademicsFacade, diagnosis: DiagnosisSummaryDTO
) -> tuple[UserSummaryDTO, ...]:
    """Everyone ``may_review`` accepts, by Arabic name."""
    return tuple(
        user
        for user in accounts.users_with_role(roles.SUPERVISOR)
        if _covers(academics, diagnosis, user.id)
    )
