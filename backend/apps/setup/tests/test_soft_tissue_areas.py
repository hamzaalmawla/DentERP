"""The place of each soft tissue site on the 3D mouth: the seed, migration 0006 and the API."""

from importlib import import_module

import pytest
from django.apps import apps as django_apps

from apps.setup import container
from apps.setup.domain.records import Table, clean
from apps.setup.domain.values import SoftTissueArea
from apps.setup.infrastructure.seed import JsonSeedSource
from apps.setup.models import SoftTissueSite

migration = import_module("apps.setup.migrations.0006_soft_tissue_site_area")


def migrate():
    migration.place_default_sites(django_apps, None)


def test_the_seed_gives_every_site_its_own_place():
    rows = JsonSeedSource().load()["soft_tissue_site"]
    areas = [row["area"] for row in rows]

    assert set(areas) == {area.value for area in SoftTissueArea} - {"other"}
    assert len(areas) == len(set(areas))
    assert {(r["name_ar"], r["name_en"]): r["area"] for r in rows} == migration.AREAS


def test_default_sites_get_their_place_and_phones_reload_the_lists(db):
    SoftTissueSite.objects.create(name_ar="اللسان", name_en="Tongue")
    hidden = SoftTissueSite.objects.create(name_ar="الشفتان", name_en="Lips", is_active=False)
    version = container.get_lookups_version().execute()

    migrate()

    assert SoftTissueSite.objects.get().area == "tongue"
    assert SoftTissueSite.all_objects.get(pk=hidden.pk).area == "lips"
    assert container.get_lookups_version().execute() > version


def test_a_renamed_site_and_a_chosen_place_are_kept(db):
    SoftTissueSite.objects.create(name_ar="اللسان كله", name_en="Whole tongue")
    SoftTissueSite.objects.create(name_ar="الشفتان", name_en="Lips", area="cheeks")
    version = container.get_lookups_version().execute()

    migrate()

    assert sorted(SoftTissueSite.objects.values_list("area", flat=True)) == ["cheeks", "other"]
    assert container.get_lookups_version().execute() == version


@pytest.mark.parametrize(("given", "kept"), [({}, "other"), ({"area": "throat"}, "throat")])
def test_a_site_without_a_place_is_not_on_the_model(given, kept):
    values = {"name_ar": "اللسان", "name_en": "Tongue", "order": 1, **given}

    assert clean(Table.SOFT_TISSUE_SITE, values)["area"] == kept


def test_the_facade_gives_the_place(db):
    SoftTissueSite.objects.create(name_ar="اللسان", name_en="Tongue", area="tongue")

    [site] = container.facade().list_soft_tissue_sites()

    assert site.area is SoftTissueArea.TONGUE
