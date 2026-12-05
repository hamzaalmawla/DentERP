"""Every dashboard screen, per role (P1.11, design section 11, docs/dashboard-checklist.md):

- management changes nothing on any registered admin class (``ReadOnlyForManagement``);
- a role opening another role's screen by URL is refused;
- reception sees no clinical data on any screen it can open (DB-20);
- the dean opens every screen the super admin opens (ADMIN_ROLES).
"""

import pytest
from django.contrib import admin
from django.test import RequestFactory
from django.urls import NoReverseMatch, reverse

from apps.accounts.dashboard import navigation
from apps.accounts.dashboard.permissions import ReadOnlyForManagement

from .conftest import SECRET_COMMENT, SECRET_DIAGNOSIS

pytestmark = pytest.mark.django_db

ROLES = ("dean", "super_admin", "management", "reception", "supervisor")
REFUSED = (302, 403, 404)
READ_PERMISSIONS = (
    "has_view_permission",
    "has_module_permission",
    "has_view_or_change_permission",
)


def _request(user):
    request = RequestFactory().get("/dashboard/")
    request.user = user
    request.session = {}
    return request


def _registry():
    return sorted(admin.site._registry.items(), key=lambda item: item[0]._meta.label)


def _changelist(model) -> str | None:
    try:
        return reverse(f"admin:{model._meta.app_label}_{model._meta.model_name}_changelist")
    except NoReverseMatch:
        return None


def _page_screens():
    return [s for s in navigation.screens() if s.url_name is not None]


# --- Management reads, never changes ---------------------------------------------------------


def test_every_admin_class_is_read_only_for_management(world):
    request = _request(world.management)
    checked = 0
    for model, model_admin in _registry():
        assert isinstance(model_admin, ReadOnlyForManagement), model
        assert not model_admin.has_add_permission(request), model
        assert not model_admin.has_change_permission(request), model
        assert not model_admin.has_change_permission(request, None), model
        assert not model_admin.has_delete_permission(request), model
        # Custom actions (approve, return, start, resolve, amend, grant ...) check their own
        # ``has_<action>_permission``; none lets management act.
        for name in dir(model_admin):
            if (
                name.startswith("has_")
                and name.endswith("_permission")
                and name not in READ_PERMISSIONS
            ):
                assert not getattr(model_admin, name)(request), f"{model}.{name}"
        for inline in model_admin.get_inline_instances(request):
            assert not inline.has_add_permission(request, None), inline
            assert not inline.has_change_permission(request, None), inline
            assert not inline.has_delete_permission(request, None), inline
        checked += 1
    assert checked >= 20


def test_management_cannot_save_on_any_screen(dashboard_as, world):
    client = dashboard_as(world.management)
    for model, _model_admin in _registry():
        opts = model._meta
        try:
            add = reverse(f"admin:{opts.app_label}_{opts.model_name}_add")
        except NoReverseMatch:
            continue
        before = model._default_manager.count()
        response = client.post(add, {})
        assert response.status_code in REFUSED, (model, response.status_code)
        assert model._default_manager.count() == before, model
    # An existing record cannot be changed either.
    url = reverse("admin:setup_clinic_change", args=[world.clinic.pk])
    response = client.post(url, {"number": "99", "name_ar": "x", "type": "treatment"})
    assert response.status_code in REFUSED
    world.clinic.refresh_from_db()
    assert world.clinic.number == "2"


# --- Another role's screen by URL ------------------------------------------------------------


def _user_of(world, role):
    return {
        "dean": world.dean,
        "super_admin": world.admin,
        "management": world.management,
        "reception": world.reception,
        "supervisor": world.supervisor,
    }[role]


@pytest.mark.parametrize("role", ROLES)
def test_opening_another_roles_screen_by_url_is_refused(dashboard_as, world, role):
    user = _user_of(world, role)
    client = dashboard_as(user)
    for model, _model_admin in _registry():
        url = _changelist(model)
        if url is None or role in navigation.model_roles(model):
            continue
        response = client.get(url)
        assert response.status_code in REFUSED, (role, url, response.status_code)
    for screen in _page_screens():
        if navigation.screen_visible(screen.url_name, role, user.pk):
            continue
        url = screen.link()
        if url is None:
            continue
        response = client.get(url)
        assert response.status_code in REFUSED, (role, url, response.status_code)


@pytest.mark.parametrize("role", ROLES)
def test_every_sidebar_screen_opens_for_its_role(dashboard_as, world, role):
    user = _user_of(world, role)
    client = dashboard_as(user)
    for _group, items in navigation.screens_for(role, user.pk):
        for screen in items:
            url = screen.link()
            if url is None:
                continue
            response = client.get(url)
            assert response.status_code == 200, (role, url, response.status_code)


def test_the_dean_opens_every_screen_the_super_admin_opens(world):
    for screen in navigation.screens():
        if "super_admin" in screen.roles:
            assert "dean" in screen.roles, screen
    for model, _model_admin in _registry():
        if "super_admin" in navigation.model_roles(model):
            assert "dean" in navigation.model_roles(model), model


def test_only_the_dean_sees_live_chairs_without_a_grant(world):
    for role, user in (("super_admin", world.admin), ("management", world.management)):
        assert not navigation.screen_visible("scheduling_live_board", role, user.pk)
    assert navigation.screen_visible("scheduling_live_board", "dean", world.dean.pk)


# --- Reception sees no clinical data ---------------------------------------------------------


def test_reception_sees_no_clinical_data_on_any_screen(dashboard_as, world):
    client = dashboard_as(world.reception)
    pages = [reverse("admin:index")]
    for _group, items in navigation.screens_for("reception", world.reception.pk):
        pages += [link for screen in items if (link := screen.link())]
    pages.append(reverse("admin:patients_patient_change", args=[world.patient.pk]))
    opened = 0
    for url in pages:
        response = client.get(url, follow=True)
        assert response.status_code == 200, url
        page = response.content.decode()
        assert SECRET_DIAGNOSIS not in page, url
        assert SECRET_COMMENT not in page, url
        opened += 1
    assert opened >= 3
    groups = {group for group, _items in navigation.screens_for("reception", world.reception.pk)}
    assert groups == {navigation.Group.PATIENTS}


def test_reception_is_refused_every_clinical_screen(dashboard_as, world):
    client = dashboard_as(world.reception)
    for label in (
        "diagnosis.diagnosis",
        "diagnosis.submitteddiagnosis",
        "workcards.workcard",
        "workcards.case",
        "workcards.submittedstep",
        "referrals.referral",
        "maintenance.ticket",
        "scheduling.chairboardaccess",
    ):
        app_label, model_name = label.split(".")
        response = client.get(reverse(f"admin:{app_label}_{model_name}_changelist"))
        assert response.status_code in REFUSED, label
