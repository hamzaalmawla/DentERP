"""The ``localized_name`` filter of the scheduling dashboard pages (P1.8)."""

from types import SimpleNamespace

from django.utils import translation

from apps.scheduling.templatetags.scheduling_names import localized_name

CLINIC = SimpleNamespace(name_ar="عيادة المداواة اللبية", name_en="Endodontics clinic")


def test_arabic_page_shows_the_arabic_name():
    with translation.override("ar"):
        assert localized_name(CLINIC) == "عيادة المداواة اللبية"


def test_english_page_shows_the_english_name():
    with translation.override("en"):
        assert localized_name(CLINIC) == "Endodontics clinic"


def test_english_page_falls_back_to_arabic_without_an_english_name():
    with translation.override("en"):
        assert localized_name(SimpleNamespace(name_ar="أحمد", name_en="")) == "أحمد"
