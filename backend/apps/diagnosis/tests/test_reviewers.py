"""The supervisors a student may send a diagnosis to (ST-06, P1.19), with in-memory fakes: the
list holds exactly the supervisors submit accepts, and only the diagnosis' student reads it."""

import pytest

from apps.academics.application.dtos import SupervisorScopeDTO
from apps.accounts.application.dtos import UserSummaryDTO
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError
from apps.diagnosis.application.dtos import DiagnosisSupervisorDTO
from apps.patients.application.dtos import AssignmentPurpose

from .helpers import (
    CLINIC,
    COURSE_SUPERVISOR_ID,
    MANAGEMENT,
    OTHER_STUDENT,
    OTHER_STUDENT_ACTOR,
    OTHER_SUPERVISOR_ID,
    PATIENT,
    RECEPTION,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    SUPERVISOR_ID,
)

EVERY_USER = (
    STUDENT,
    OTHER_STUDENT,
    SUPERVISOR_ID,
    OTHER_SUPERVISOR_ID,
    COURSE_SUPERVISOR_ID,
    999,  # nobody
)


def _ids(fakes, diagnosis_id, actor=STUDENT_ACTOR):
    return [s.id for s in fakes.reviewer_queries().supervisors_for(actor, diagnosis_id)]


def _student_is_also_a_supervisor_of_the_clinic(fakes):
    fakes.accounts.add_user(
        UserSummaryDTO(
            STUDENT, str(STUDENT), "طالب", "Student", None, frozenset({"student", "supervisor"})
        )
    )
    fakes.academics.set_scope(SupervisorScopeDTO(STUDENT, clinic_ids=frozenset({CLINIC})))


def test_st06_the_student_reads_the_supervisors_of_the_clinic(fakes):
    draft = fakes.create()

    found = fakes.reviewer_queries().supervisors_for(STUDENT_ACTOR, draft.id)

    # By clinic and by course; the supervisor of the other clinic is left out.
    assert {s.id for s in found} == {SUPERVISOR_ID, COURSE_SUPERVISOR_ID}
    assert found[0] == DiagnosisSupervisorDTO(found[0].id, "د. سامي", "Dr Sami")


def test_st06_the_list_holds_exactly_the_supervisors_submit_accepts(fakes):
    _student_is_also_a_supervisor_of_the_clinic(fakes)
    filled = fakes.filled()
    listed = set(_ids(fakes, filled.id))

    accepted, refused = set(), {}
    for user_id in EVERY_USER:
        try:
            fakes.submit(filled.id, user_id)
        except DomainError as error:
            refused[user_id] = error.code
        else:
            accepted.add(user_id)
            fakes.return_(filled.id)  # editable again, for the next one

    assert listed == accepted == {SUPERVISOR_ID, COURSE_SUPERVISOR_ID}
    assert set(refused.values()) == {"supervisor_not_in_scope"}


def test_br07_a_student_who_is_also_a_supervisor_is_not_offered(fakes):
    _student_is_also_a_supervisor_of_the_clinic(fakes)

    assert STUDENT not in _ids(fakes, fakes.create().id)


def test_a_clinic_without_supervisors_gives_an_empty_list(fakes):
    draft = fakes.create()
    for user_id in (SUPERVISOR_ID, COURSE_SUPERVISOR_ID):
        fakes.academics.set_scope(SupervisorScopeDTO(user_id))

    assert _ids(fakes, draft.id) == []


def test_another_students_diagnosis_is_not_found(fakes):
    draft = fakes.create()

    with pytest.raises(NotFoundError):
        _ids(fakes, draft.id, OTHER_STUDENT_ACTOR)


def test_a_student_treating_the_patient_does_not_read_the_list(fakes):
    """They read the approved diagnosis, but it is not theirs to submit."""
    approved = fakes.approved()
    fakes.patients.ensure_assignment(PATIENT, OTHER_STUDENT, AssignmentPurpose.TREATMENT)

    with pytest.raises(NotFoundError):
        _ids(fakes, approved.id, OTHER_STUDENT_ACTOR)


def test_a_missing_diagnosis_is_not_found(fakes):
    with pytest.raises(NotFoundError):
        _ids(fakes, 999)


@pytest.mark.parametrize("actor", [SUPERVISOR, MANAGEMENT, RECEPTION])
def test_only_students(fakes, actor):
    draft = fakes.create()

    with pytest.raises(AccessDeniedError):
        _ids(fakes, draft.id, actor)
