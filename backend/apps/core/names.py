"""A record's name in the language of the page (NFR-09)."""

from django.utils.translation import get_language


def in_language(name_ar: str, name_en: str) -> str:
    """The English name on an English page when the record has one, else the Arabic name."""
    english = (get_language() or "ar").startswith("en")
    return name_en if english and name_en else name_ar
