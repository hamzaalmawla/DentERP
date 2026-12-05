from django.apps import AppConfig

from apps.core.domain.i18n import _


class DemoConfig(AppConfig):
    name = "demo"
    verbose_name = _("Demo data")
