"""nginx sends every address that checks a password to the service web-login (T-5VA6XGMK5PGDE)."""

import re
from pathlib import Path

import pytest
from django.urls import reverse

DEPLOY_DIR = Path(__file__).resolve().parent.parent.parent / "deploy"
NGINX = DEPLOY_DIR / "nginx" / "templates" / "default.conf.template"

PASSWORD_VIEWS = (
    "accounts:login",
    "accounts:me-password",
    "admin:login",
    "admin:password_change",
)


@pytest.mark.skipif(not NGINX.exists(), reason="deploy/ is not mounted in this container")
def test_nginx_sends_exactly_the_password_addresses_to_the_login_service():
    routes = re.search(r"map \$uri \$app_server \{(.+?)\}", NGINX.read_text("utf-8"), re.DOTALL)
    services = dict(re.findall(r"^\s*(\S+)\s+(\S+);", routes[1], re.MULTILINE))

    assert services.pop("default") == "web:8000"
    assert services == {reverse(view): "web-login:8000" for view in PASSWORD_VIEWS}
