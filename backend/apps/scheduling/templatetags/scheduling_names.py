"""Template filters for the scheduling dashboard pages: names in the page language."""

from django import template
from django.utils.translation import get_language

register = template.Library()


@register.filter
def localized_name(item) -> str:
    """``name_en`` when the page is in English and the record has one, else ``name_ar``."""
    name_ar = getattr(item, "name_ar", "") or ""
    if (get_language() or "ar").startswith("en"):
        return getattr(item, "name_en", "") or name_ar
    return name_ar


@register.filter
def localized_user(user) -> str:
    """The same for a user summary (``full_name_ar`` / ``full_name_en``)."""
    if (get_language() or "ar").startswith("en"):
        return user.full_name_en or user.full_name_ar
    return user.full_name_ar
