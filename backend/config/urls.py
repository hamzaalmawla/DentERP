from django.contrib import admin
from django.urls import include, path

from apps.scheduling.admin import live_chair_urls
from config.health import health

urlpatterns = [
    path("health/", health, name="health"),
    path("api/v1/", include("config.api_v1")),
    # The live chair board (P1.5b), before the admin's own routes.
    path("dashboard/live-chairs/", include(live_chair_urls())),
    path("dashboard/", admin.site.urls),
    # The dashboard's language switch (set_language).
    path("i18n/", include("django.conf.urls.i18n")),
]
