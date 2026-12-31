"""The letters of the paper F1 (M-09-Den-F1): what the seed loads, and migration 0005, which
corrects E, U and P where the first defaults are still in place."""

from importlib import import_module

import pytest
from django.apps import apps as django_apps

from apps.setup import container
from apps.setup.infrastructure.seed import JsonSeedSource
from apps.setup.models import ToothCode

FIRST_DEFAULTS = {
    "E": ("قلع مستطب", "Extraction indicated"),
    "U": ("غير بازغ", "Unerupted"),
    "P": ("دعامة جسر (دمية)", "Pontic"),
}
PAPER = {
    "E": ("معالج لبياً", "Root canal treated"),
    "U": ("منطمر", "Impacted"),
    "P": ("لبني", "Primary tooth"),
}

migration = import_module("apps.setup.migrations.0005_tooth_letters_as_on_f1")


def migrate():
    migration.correct_letters(django_apps, None)


def meanings():
    rows = ToothCode.objects.values_list("letter", "meaning_ar", "meaning_en")
    return {letter: (ar, en) for letter, ar, en in rows}


@pytest.fixture
def first_defaults(db):
    for order, (letter, (ar, en)) in enumerate(FIRST_DEFAULTS.items(), start=1):
        ToothCode.objects.create(
            letter=letter, meaning_ar=ar, meaning_en=en, color="#c2185b", order=order
        )


def test_the_seed_has_the_meanings_of_the_paper_form():
    rows = {row["letter"]: row for row in JsonSeedSource().load()["tooth_code"]}

    assert {
        letter: (rows[letter]["meaning_ar"], rows[letter]["meaning_en"]) for letter in PAPER
    } == PAPER


def test_the_first_defaults_are_corrected_and_phones_reload_the_lists(first_defaults):
    ids = dict(ToothCode.objects.values_list("letter", "id"))
    version = container.get_lookups_version().execute()

    migrate()

    assert meanings() == PAPER
    assert dict(ToothCode.objects.values_list("letter", "id")) == ids
    assert container.get_lookups_version().execute() > version


def test_a_meaning_changed_in_the_dashboard_is_kept(first_defaults):
    ToothCode.objects.filter(letter="P").update(meaning_en="Milk tooth")

    migrate()

    assert meanings() == {**PAPER, "P": (FIRST_DEFAULTS["P"][0], "Milk tooth")}


def test_a_deactivated_letter_is_corrected_and_stays_deactivated(first_defaults):
    ToothCode.objects.filter(letter="U").update(is_active=False)

    migrate()

    code = ToothCode.all_objects.get(letter="U")
    assert (code.meaning_en, code.is_active) == ("Impacted", False)


def test_a_new_database_is_left_alone(db):
    version = container.get_lookups_version().execute()

    migrate()

    assert not ToothCode.objects.exists()
    assert container.get_lookups_version().execute() == version


def test_running_again_changes_nothing(first_defaults):
    migrate()
    version = container.get_lookups_version().execute()

    migrate()

    assert container.get_lookups_version().execute() == version
