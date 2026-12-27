"""Names and codes in the language of the page (gap G18)."""

import ast
from pathlib import Path

import pytest
from django.utils import translation

from apps.accounts.models import Role, User
from apps.core.audit_labels import ACTION_LABELS, action_label, record_type_label
from apps.core.domain.audit import AuditAction
from apps.core.names import in_language
from apps.setup.models import Clinic, Department

APPS = Path(__file__).resolve().parents[2]


@pytest.mark.parametrize(
    ("language", "name_en", "expected"),
    [("ar", "Endo", "لبية"), ("en", "Endo", "Endo"), ("en", "", "لبية"), (None, "Endo", "لبية")],
)
def test_a_name_follows_the_language(language, name_en, expected):
    with translation.override(language):
        assert in_language("لبية", name_en) == expected


def test_records_are_named_in_the_language_of_the_page():
    clinic = Clinic(number="2", name_ar="لبية", name_en="Endo")
    user = User(username="sara", full_name_ar="سارة", full_name_en="Sara")
    others = [Department(name_ar="قسم", name_en="Department"), Role(name_ar="عميد", name_en="Dean")]

    with translation.override("en"):
        assert [str(clinic), str(user)] == ["2 — Endo", "Sara"]
        assert [str(o) for o in others] == ["Department", "Dean"]
        assert str(User(username="sara", full_name_ar="سارة")) == "سارة"
        assert str(User(username="sara")) == "sara"
    with translation.override("ar"):
        assert [str(clinic), str(user)] == ["2 — لبية", "سارة"]
        assert [str(o) for o in others] == ["قسم", "عميد"]


def _logged_actions() -> set[str]:
    """Every action the services write: the first argument of ``….log(…)``, as text, as an
    ``AuditAction`` or as a constant of the module."""
    found = set()
    for path in APPS.glob("*/application/*.py"):
        tree = ast.parse(path.read_text(encoding="utf-8"))
        constants = {
            target.id: node.value
            for node in tree.body
            if isinstance(node, ast.Assign)
            for target in node.targets
            if isinstance(target, ast.Name)
        }
        for node in ast.walk(tree):
            if not (
                isinstance(node, ast.Call)
                and isinstance(node.func, ast.Attribute)
                and node.func.attr == "log"
                and node.args
            ):
                continue
            first = node.args[0]
            for value in [first.body, first.orelse] if isinstance(first, ast.IfExp) else [first]:
                value = constants.get(value.id) if isinstance(value, ast.Name) else value
                if isinstance(value, ast.Constant):
                    found.add(value.value)
                elif isinstance(value, ast.Attribute):
                    found.add(AuditAction[value.attr].value)
    return found


def test_every_action_in_the_audit_log_has_a_name():
    actions = _logged_actions()

    assert {"mark_attendance", "create", "password_reset"} <= actions
    assert actions | set(AuditAction) <= ACTION_LABELS.keys()


def test_actions_and_record_types_read_in_arabic():
    with translation.override("ar"):
        for action in ACTION_LABELS:
            assert not action_label(action).isascii(), action
        assert record_type_label("scheduling.ChairAssignment") != "scheduling.ChairAssignment"


def test_an_unknown_code_is_shown_as_it_is():
    assert action_label("something_old") == "something_old"
    assert record_type_label("gone.Model") == "gone.Model"
    assert record_type_label("nothing") == "nothing"
    assert record_type_label("") == ""
