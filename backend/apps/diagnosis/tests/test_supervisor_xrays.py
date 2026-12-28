"""SV-16: a supervisor adds X-rays to a diagnosis they review."""

import pytest

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.diagnosis.application.services import F1Changes
from apps.media.application.dtos import MediaDTO, MediaKind, MediaOwner, OwnerKind

from .helpers import OTHER_SUPERVISOR, PATIENT, STUDENT, STUDENT_ACTOR, SUPERVISOR_ID

STUDENTS, NEW, PHOTO, SOMEONE_ELSES = 70, 80, 81, 82


@pytest.fixture
def submitted(fakes):
    for pk, kind, user in (
        (STUDENTS, MediaKind.XRAY, STUDENT),
        (NEW, MediaKind.XRAY, SUPERVISOR_ID),
        (PHOTO, MediaKind.PHOTO, SUPERVISOR_ID),
        (SOMEONE_ELSES, MediaKind.XRAY, 999),
    ):
        fakes.media.add_media(MediaDTO(pk, kind, user, patient_id=PATIENT))
    draft = fakes.filled()
    fakes.update(draft.id, F1Changes(xray_media_ids=(STUDENTS,)))
    return fakes.submit(draft.id)


def test_sv16_added_after_the_students_own_and_audited(fakes, submitted):
    saved = fakes.add_xrays(submitted.id, NEW)

    assert saved.xray_media_ids == (STUDENTS, NEW)
    assert saved.status == submitted.status
    owner = MediaOwner(OwnerKind.DIAGNOSIS, submitted.id, PATIENT)
    assert fakes.media.files[NEW].owner == owner
    entry = fakes.audit.entries[-1]
    assert (entry.action, entry.user_id) == ("update", SUPERVISOR_ID)


def test_adding_it_again_changes_nothing(fakes, submitted):
    fakes.add_xrays(submitted.id, NEW)
    logged = len(fakes.audit.entries)

    assert fakes.add_xrays(submitted.id, NEW).xray_media_ids == (STUDENTS, NEW)
    assert len(fakes.audit.entries) == logged


def test_only_while_it_waits_for_approval(fakes, submitted):
    fakes.approve(submitted.id)

    with pytest.raises(ConflictError, match="diagnosis_status"):
        fakes.add_xrays(submitted.id, NEW)


def test_only_x_rays_the_supervisor_has(fakes, submitted):
    with pytest.raises(DomainError, match="xray_only"):
        fakes.add_xrays(submitted.id, PHOTO)
    with pytest.raises(NotFoundError):
        fakes.add_xrays(submitted.id, SOMEONE_ELSES)
    assert fakes.store.diagnoses.get(submitted.id).xray_media_ids == (STUDENTS,)


def test_only_a_supervisor_of_the_clinic(fakes, submitted):
    with pytest.raises(NotFoundError):
        fakes.add_xrays(submitted.id, NEW, actor=OTHER_SUPERVISOR)
    with pytest.raises(AccessDeniedError):
        fakes.add_xrays(submitted.id, NEW, actor=STUDENT_ACTOR)
