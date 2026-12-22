from django.contrib import admin
from django.urls import include, path

from apps.core.pages import privacy
from apps.reports.admin import report_urls
from apps.scheduling.admin import live_chair_urls
from config.health import health

urlpatterns = [
    path("health/", health, name="health"),
    # The privacy policy page the app stores link to (P3.1d).
    path("privacy/", privacy, name="privacy"),
    path("api/v1/", include("config.api_v1")),
    # The live chair board (P1.5b), before the admin's own routes.
    path("dashboard/live-chairs/", include(live_chair_urls())),
    # The report pages (P1.11): reports has no models, so no admin of its own.
    path("dashboard/reports/", include(report_urls())),
    path("dashboard/", admin.site.urls),
    # The dashboard's language switch (set_language).
    path("i18n/", include("django.conf.urls.i18n")),
]
