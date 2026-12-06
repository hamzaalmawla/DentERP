"""docs/openapi.yaml (P1.12 step 4): the schema the mobile track builds from is the one the code
serves at /api/v1/schema/ (in English), and every endpoint documents its request and response."""

from pathlib import Path

import pytest
import yaml
from django.conf import settings
from django.core.management import call_command

EXPORT = Path(settings.BASE_DIR).parent / "docs" / "openapi.yaml"
METHODS = ("get", "post", "put", "patch", "delete")
# Actions that take no body: the URL says everything.
NO_BODY = {"approve", "accept", "complete", "free", "start"}


@pytest.fixture(scope="module")
def schema(tmp_path_factory) -> str:
    # English, whatever the active language: the export must not depend on the translations.
    path = tmp_path_factory.mktemp("schema") / "openapi.yaml"
    call_command("spectacular", "--lang", "en", "--file", str(path))
    return path.read_text(encoding="utf-8")


def test_the_exported_schema_matches_the_code(schema):
    if not EXPORT.exists():  # the dev container mounts backend/ only; CI has the whole repository
        pytest.skip("docs/openapi.yaml is not in this checkout")

    assert EXPORT.read_text(encoding="utf-8") == schema, "Export it again: make openapi"


def test_every_endpoint_documents_its_request_and_response(schema):
    undocumented = []
    for path, operations in yaml.safe_load(schema)["paths"].items():
        for method, operation in operations.items():
            if method not in METHODS:
                continue
            ok = {code: r for code, r in operation["responses"].items() if code.startswith("2")}
            if not ok or any(code != "204" and "content" not in r for code, r in ok.items()):
                undocumented.append(f"{method.upper()} {path}: response")
            action = path.rstrip("/").rsplit("/", 1)[-1]
            needs_body = method in ("post", "put", "patch") and action not in NO_BODY
            if needs_body and "requestBody" not in operation:
                undocumented.append(f"{method.upper()} {path}: request")

    assert undocumented == []
    assert sum(m in METHODS for ops in yaml.safe_load(schema)["paths"].values() for m in ops) > 50
