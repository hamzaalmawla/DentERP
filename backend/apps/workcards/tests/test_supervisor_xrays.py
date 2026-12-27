"""SV-16: a supervisor adds X-rays to a step they review."""

from decimal import Decimal

import pytest

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.media.application.dtos import MediaDTO, MediaKind, MediaOwner, OwnerKind
from apps.workcards.application.dtos import StepStatus

from .helpers import OTHER_SUPERVISOR, PATIENT, PHOTO, STUDENT_ACTOR, SUPERVISOR_ID

NEW, NEW_PHOTO, SOMEONE_ELSES = 90, 91, 92


@pytest.fixture
def step(fakes):
    for pk, kind, user in (
        (NEW, MediaKind.XRAY, SUPERVISOR_ID),
        (NEW_PHOTO, MediaKind.PHOTO, SUPERVISOR_ID),
        (SOMEONE_ELSES, MediaKind.XRAY, 999),
    ):
        fakes.media.add_media(MediaDTO(pk, kind, user, patient_id=PATIENT))
    first = fakes.steps(fakes.case().id)[0]
    return fakes.submit(first.id, (PHOTO,))


def _files(fakes, step) -> list[int]:
    return [m.id for m in fakes.media.media_of(MediaOwner(OwnerKind.STEP, step.id, PATIENT))]


def test_sv16_added_next_to_the_students_own_and_audited(fakes, step):
    saved = fakes.add_xrays(step.id, NEW)

    assert saved.status == StepStatus.SUBMITTED
    assert sorted(_files(fakes, step)) == sorted([PHOTO, NEW])
    entry = fakes.audit.entries[-1]
    assert (entry.action, entry.user_id) == ("update", SUPERVISOR_ID)


def test_adding_it_again_changes_nothing(fakes, step):
    fakes.add_xrays(step.id, NEW)
    logged = len(fakes.audit.entries)

    fakes.add_xrays(step.id, NEW)

    assert len(fakes.audit.entries) == logged


def test_an_approved_step_is_locked(fakes, step):
    fakes.approve(step.id, value=Decimal("8"))

    with pytest.raises(ConflictError, match="step_locked"):
        fakes.add_xrays(step.id, NEW)


def test_a_step_that_is_not_submitted(fakes, step):
    fakes.return_(step.id)

    with pytest.raises(ConflictError, match="step_status"):
        fakes.add_xrays(step.id, NEW)


def test_only_x_rays_the_supervisor_has(fakes, step):
    with pytest.raises(DomainError, match="xray_only"):
        fakes.add_xrays(step.id, NEW_PHOTO)
    with pytest.raises(NotFoundError):
        fakes.add_xrays(step.id, SOMEONE_ELSES)
    assert _files(fakes, step) == [PHOTO]


def test_only_a_supervisor_in_scope(fakes, step):
    with pytest.raises(NotFoundError):
        fakes.add_xrays(step.id, NEW, actor=OTHER_SUPERVISOR)
    with pytest.raises(AccessDeniedError):
        fakes.add_xrays(step.id, NEW, actor=STUDENT_ACTOR)
