"""SeedAcademics with in-memory ports and the real data file (build-prompts section 1)."""

from decimal import Decimal

import pytest

from apps.academics.domain.records import Table
from apps.academics.infrastructure.seed import JsonSeedSource
from apps.core.domain.errors import NotFoundError
from apps.setup.application.dtos import CaseKind, CaseTypeDTO

from .helpers import DIAGNOSIS_CLINIC, ENDO_CLINIC, TERM

SEED = JsonSeedSource().load()


@pytest.fixture
def seeded_setup(fakes):
    """Setup holds the records the academic defaults name (as seed_defaults loads them)."""
    for number, name in enumerate(("Premolar root canal", "Retreatment"), start=32):
        fakes.setup.add_case_type(CaseTypeDTO(number, name, name, CaseKind.CLINICAL))
    return fakes


def test_seeds_the_two_courses_in_the_current_term(seeded_setup):
    fakes = seeded_setup

    report = fakes.seed(SEED).execute()

    courses = {c.code: c for c in fakes.store.courses.list()}
    assert set(courses) == {"DIAG", "ENDO"}
    endo, diagnosis = courses["ENDO"], courses["DIAG"]
    assert (endo.term_id, endo.clinic_ids, endo.students_per_chair, endo.any_step_order) == (
        TERM,
        (ENDO_CLINIC,),
        1,
        False,
    )
    assert diagnosis.clinic_ids == (DIAGNOSIS_CLINIC,)
    assert report.created == {
        "grading_scheme": 1,
        "course": 2,
        "course_clinic": 2,
        "case_requirement": 4,
        "step_template": 7,
    }


def test_the_endodontics_steps_and_grading(seeded_setup):
    fakes = seeded_setup
    fakes.seed(SEED).execute()
    academics = fakes.facade()
    endo = next(c for c in fakes.store.courses.list() if c.code == "ENDO")

    steps = academics.step_templates(endo.id, 30)

    assert [s.order for s in steps] == [1, 2, 3, 4, 5, 6, 7]
    assert [s.order for s in steps if s.xray_required] == [1, 3, 5, 6, 7]
    assert [s.order for s in steps if s.photo_required] == [2]
    scheme = academics.get_grading_scheme(steps[0].grading_scheme_id)
    assert (scheme.min_value, scheme.max_value) == (Decimal(0), Decimal(100))
    assert len(academics.case_requirements(endo.id)) == 4


def test_the_diagnosis_course_has_no_requirements_or_steps(seeded_setup):
    fakes = seeded_setup
    fakes.seed(SEED).execute()
    diagnosis = next(c for c in fakes.store.courses.list() if c.code == "DIAG")

    assert fakes.facade().case_requirements(diagnosis.id) == ()
    assert fakes.facade().step_templates(diagnosis.id, 30) == ()


def test_safe_to_run_twice(seeded_setup):
    fakes = seeded_setup
    fakes.seed(SEED).execute()
    entries = len(fakes.audit.entries)

    report = fakes.seed(SEED).execute()

    assert report.created == {}
    assert report.existing["step_template"] == 7
    assert len(fakes.audit.entries) == entries


def test_a_deactivated_default_stays_deactivated(seeded_setup):
    fakes = seeded_setup
    fakes.seed(SEED).execute()
    endo = next(c for c in fakes.store.courses.list() if c.code == "ENDO")
    fakes.store.records.set_active(Table.COURSE, endo.id, False)

    fakes.seed(SEED).execute()

    assert fakes.store.courses.get(endo.id) is None


def test_needs_the_setup_defaults_first(fakes):
    fakes.setup.term = None

    with pytest.raises(NotFoundError):
        fakes.seed(SEED).execute()


def test_names_the_missing_setup_record(fakes):
    """Without the Premolar and Retreatment case types of seed_defaults."""
    with pytest.raises(NotFoundError) as error:
        fakes.seed(SEED).execute()

    assert error.value.details["table"] == "case_type"


def test_seeding_new_schemes_bumps_the_lookups_version(seeded_setup):
    """P1.15: the seeded schemes reach the app's cached lookups; a second run changes nothing."""
    fakes = seeded_setup
    version = fakes.setup.lookups_version

    fakes.seed(SEED).execute()
    seeded = fakes.setup.lookups_version
    assert seeded > version
    assert len(fakes.facade().list_grading_schemes()) == len(SEED["grading_schemes"])

    fakes.seed(SEED).execute()

    assert fakes.setup.lookups_version == seeded
