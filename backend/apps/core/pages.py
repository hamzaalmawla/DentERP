"""Public pages that are not part of the API or the dashboard: ``/privacy/`` (NFR-14)."""

from django.conf import settings
from django.shortcuts import render
from django.utils import translation
from django.views.decorators.http import require_safe


@require_safe
def privacy(request):
    """The privacy policy the app stores link to. No login.

    ``?lang=ar`` or ``?lang=en`` picks the language, so each language has its own link; without
    it the page follows the language of the request (Arabic by default).
    """
    chosen = request.GET.get("lang")
    if chosen not in dict(settings.LANGUAGES):
        chosen = translation.get_language()
    with translation.override(chosen):
        response = render(request, "privacy.html")
    # LocaleMiddleware would otherwise put the language of the request here.
    response["Content-Language"] = chosen
    return response
