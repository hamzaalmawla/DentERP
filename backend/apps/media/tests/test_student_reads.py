"""P1.14: the photos and X-rays in the student's record of a patient (ST-04): exactly the
attached files ``GET /media/{id}/`` lets them open."""

from dataclasses import replace

import pytest
from django.db import connection
from django.test.utils import CaptureQueriesContext
from rest_framework.test import APIClient

from apps.core.domain.errors import AccessDeniedError, NotFoundError
from apps.diagnosis.models import Diagnosis
from apps.media.application.dtos import MediaOwner, OwnerKind
from apps.media.models import MediaFile
from apps.patients.models import PatientAssignment
from apps.workcards.application.dtos import CaseDTO, CaseStatus, StepDTO, StepStatus

from .conftest import (
    CASE,
    CLINIC,
    DIAGNOSIS,
    OTHER_DIAGNOSIS,
    OTHER_PATIENT,
    OTHER_STUDENT,
    OTHER_STUDENT_ACTOR,
    PATIENT,
    RECEPTION,
    STEP,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    TECHNICIAN,
)

THEIR_CASE, THEIR_STEP = 41, 42


def _attached(fakes, kind, object_id, patient_id=PATIENT, actor=STUDENT_ACTOR):
    media = fakes.upload(actor, patient_id=patient_id).media
    fakes.facade().attach([media.id], MediaOwner(kind, object_id, patient_id))
    return media.id


@pytest.fixture
def files(fakes):
    """Files of my diagnosis, case and step, then ones that are not in my record of the
    patient: another student's case and step, another patient's, and an upload not attached."""
    fakes.workcards.cases[THEIR_CASE] = CaseDTO(
        THEIR_CASE, 2, OTHER_STUDENT, PATIENT, 1, CLINIC, CaseStatus.OPEN
    )
    fakes.workcards.steps[THEIR_STEP] = StepDTO(THEIR_STEP, THEIR_CASE, 1, 1, StepStatus.PENDING)
    mine = [
        _attached(fakes, OwnerKind.DIAGNOSIS, DIAGNOSIS),
        _attached(fakes, OwnerKind.CASE, CASE),
        _attached(fakes, OwnerKind.STEP, STEP),
    ]
    _attached(fakes, OwnerKind.CASE, THEIR_CASE)
    _attached(fakes, OwnerKind.STEP, THEIR_STEP)
    _attached(fakes, OwnerKind.DIAGNOSIS, OTHER_DIAGNOSIS, OTHER_PATIENT, actor=OTHER_STUDENT_ACTOR)
    fakes.upload()
    return mine


def _ids(fakes, actor=STUDENT_ACTOR, patient_id=PATIENT):
    return [m.id for m in fakes.queries().of_patient(actor, patient_id)]


def test_st04_the_files_of_my_records_of_the_patient_newest_first(fakes, files):
    assert _ids(fakes) == files[::-1]


def test_it_lists_exactly_the_attached_files_i_can_open(fakes, files):
    fakes.patients.ensure_assignment(PATIENT, OTHER_STUDENT, "treatment")
    queries = fakes.queries()

    for actor in (STUDENT_ACTOR, OTHER_STUDENT_ACTOR):
        openable = {
            record.id
            for record in fakes.media.rows.values()
            if record.owner is not None
            and record.patient_id == PATIENT
            and queries.can_read(actor, record)
        }
        assert openable
        assert set(_ids(fakes, actor)) == openable


def test_a_moved_case_takes_its_files_with_it(fakes, files):
    fakes.workcards.cases[CASE] = replace(fakes.workcards.cases[CASE], student_id=OTHER_STUDENT)

    assert _ids(fakes) == files[:1]


def test_br03_a_patient_who_is_not_mine_is_not_found(fakes, files):
    for actor, patient_id in (
        (OTHER_STUDENT_ACTOR, PATIENT),
        (STUDENT_ACTOR, OTHER_PATIENT),
        (STUDENT_ACTOR, 999),
    ):
        with pytest.raises(NotFoundError):
            _ids(fakes, actor, patient_id)
    fakes.patients.end_assignments(PATIENT, student_id=STUDENT)
    with pytest.raises(NotFoundError):
        _ids(fakes)


@pytest.mark.parametrize("actor", [SUPERVISOR, TECHNICIAN, RECEPTION])
def test_only_students(fakes, files, actor):
    fakes.patients.readable.add((actor.user_id, PATIENT))

    with pytest.raises(AccessDeniedError):
        _ids(fakes, actor)


# --- Against PostgreSQL ------------------------------------------------------------------------


def _url(world, patient_id=None):
    return f"/api/v1/patients/{patient_id or world.patient.pk}/media/"


def _file(world, n, owner_kind="", owner_id=None, patient="mine", by=None, kind="xray"):
    return MediaFile.objects.create(
        kind=kind,
        uploaded_by=by or world.student,
        patient=world.patient if patient == "mine" else patient,
        owner_kind=owner_kind,
        owner_id=owner_id,
        file=f"media/{n}.jpg",
        content_type="image/jpeg",
        size=10,
        width=1,
        height=1,
        idempotency_key=f"k-{n}",
    )


def _diagnosis(world, version=1, status="approved", student=None):
    return Diagnosis.objects.create(
        patient=world.patient,
        student=student or world.student,
        clinic=world.clinic,
        status=status,
        version=version,
    )


def _case_with_steps(world, student, steps=2):
    """An open case of the patient on the student's card; its steps."""
    from apps.academics.models import Course, Enrollment, GradingScheme, StepTemplate
    from apps.setup.models import CaseType
    from apps.workcards import container
    from apps.workcards.models import Case, StepRecord

    course = Course.objects.get(code="DIAG")
    enrollment, _ = Enrollment.objects.get_or_create(
        student=student, course=course, term=course.term
    )
    card = container.facade().create_work_card(enrollment.pk)
    case = Case.objects.create(
        work_card_id=card.id,
        case_type=CaseType.objects.first(),
        patient=world.patient,
        clinic=world.clinic,
        status="open",
    )
    scheme, _ = GradingScheme.objects.get_or_create(name_ar="نجاح", type="pass_fail")
    made = []
    for order in range(1, steps + 1):
        template, _ = StepTemplate.objects.get_or_create(
            course=course, order=order, defaults={"name_ar": "خطوة", "grading_scheme": scheme}
        )
        made.append(
            StepRecord.objects.create(
                case=case, template=template, order=order, name_ar="خطوة", grading_scheme=scheme
            )
        )
    return made


@pytest.mark.django_db
class TestApi:
    def test_st04_a_student_reads_the_files_of_their_patient(self, api_as, world):
        diagnosis = _diagnosis(world)
        [mine, _] = _case_with_steps(world, world.student)
        [theirs, _] = _case_with_steps(world, world.other_student)
        xray = _file(world, 1, "diagnosis", diagnosis.pk)
        photo = _file(world, 2, "step", mine.pk, kind="photo")
        _file(world, 3, "step", theirs.pk, by=world.other_student)
        _file(world, 4)  # not attached yet
        _file(world, 5, "diagnosis", diagnosis.pk).deactivate()
        client = api_as(world.student)

        response = client.get(_url(world))

        assert response.status_code == 200, response.json()
        assert [(m["id"], m["kind"]) for m in response.json()] == [
            (photo.pk, "photo"),
            (xray.pk, "xray"),
        ]
        assert response.json()[1]["owner"] == {"kind": "diagnosis", "object_id": diagnosis.pk}
        assert "url" not in response.json()[0]  # GET /media/{id}/ gives the signed links
        for item in response.json():
            assert client.get(f"/api/v1/media/{item['id']}/").status_code == 200

    def test_a_treating_student_reads_the_xrays_of_the_approved_diagnosis(self, api_as, world):
        approved, draft = _diagnosis(world), _diagnosis(world, 2, "draft")
        xray = _file(world, 1, "diagnosis", approved.pk)
        _file(world, 2, "diagnosis", draft.pk)
        client = api_as(world.other_student)
        assert client.get(_url(world)).status_code == 404

        mine = PatientAssignment.objects.create(
            patient=world.patient, student=world.other_student, purpose="treatment"
        )
        assert [m["id"] for m in client.get(_url(world)).json()] == [xray.pk]

        mine.active = False
        mine.save()
        assert client.get(_url(world)).status_code == 404
        assert client.get(_url(world, 99999)).status_code == 404

    def test_students_only(self, api_as, world, make_user):
        assert APIClient().get(_url(world)).status_code == 401
        for user in (
            world.supervisor,
            world.reception,
            world.management,
            make_user("tech", "technician"),
        ):
            assert api_as(user).get(_url(world)).status_code == 403, user.username

    def test_the_queries_do_not_grow_with_the_files(self, api_as, world):
        steps = _case_with_steps(world, world.student, steps=4)
        client = api_as(world.student)
        _file(world, 1, "diagnosis", _diagnosis(world).pk)
        _file(world, 2, "step", steps[0].pk)
        with CaptureQueriesContext(connection) as two:
            assert len(client.get(_url(world)).json()) == 2
        for n, step in enumerate(steps[1:], start=3):
            _file(world, n, "step", step.pk)
        for version in (2, 3):
            _file(world, 10 + version, "diagnosis", _diagnosis(world, version).pk)
        with CaptureQueriesContext(connection) as seven:
            assert len(client.get(_url(world)).json()) == 7

        assert len(seven.captured_queries) == len(two.captured_queries)
