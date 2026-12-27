"""What a supervisor chooses from when creating a referral on the dashboard (DB-21, SV-05)."""

import pytest

from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError

from .helpers import (
    DIAG_SUPERVISOR,
    DIAGNOSIS,
    ENDO_CLINIC,
    ENDO_SUPERVISOR,
    OTHER_CLINIC,
    PATIENT,
    PERIO_ITEM,
    PLAN_ITEM,
    SECOND_ITEM,
    SUBMITTED_DIAGNOSIS,
)


def test_the_planned_items_and_the_clinics_of_their_departments(fakes):
    found = fakes.choices().of(DIAG_SUPERVISOR, DIAGNOSIS)

    assert found.patient_id == PATIENT
    assert [(i.id, i.name_en, i.teeth) for i in found.items] == [
        (PLAN_ITEM, "Root canal", (11,)),
        (SECOND_ITEM, "Root canal", (21,)),
        (PERIO_ITEM, "Scaling", (31,)),
    ]
    assert [c.id for c in found.clinics] == [ENDO_CLINIC, OTHER_CLINIC]


def test_a_referred_item_and_its_departments_clinic_are_not_offered_again(fakes):
    fakes.create(items=(PLAN_ITEM, SECOND_ITEM))

    found = fakes.choices().of(DIAG_SUPERVISOR, DIAGNOSIS)

    assert [i.id for i in found.items] == [PERIO_ITEM]
    assert [c.id for c in found.clinics] == [OTHER_CLINIC]


def test_a_diagnosis_that_is_not_approved(fakes):
    with pytest.raises(DomainError) as error:
        fakes.choices().of(DIAG_SUPERVISOR, SUBMITTED_DIAGNOSIS)

    assert error.value.code == "diagnosis_not_approved"


def test_another_clinics_supervisor_does_not_find_it(fakes):
    with pytest.raises(NotFoundError):
        fakes.choices().of(ENDO_SUPERVISOR, DIAGNOSIS)


@pytest.mark.parametrize("role", ["management", "super_admin", "student", "reception"])
def test_only_supervisors(fakes, role):
    with pytest.raises(AccessDeniedError):
        fakes.choices().of(Actor(1, role), DIAGNOSIS)
