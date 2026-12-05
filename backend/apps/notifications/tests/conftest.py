import pytest

PASSWORD = "Spu-Notify-2026"


@pytest.fixture
def make_user(db):
    from apps.accounts.models import Role, User, UserRole

    def make(username: str, *roles: str, **values):
        values.setdefault("full_name_ar", f"مستخدم {username}")
        user = User.objects.create_user(username, PASSWORD, **values)
        for code in roles:
            UserRole.objects.create(user=user, role=Role.objects.get(code=code))
        return user

    return make


@pytest.fixture
def api_as():
    from apps.accounts.testing.api import bearer, login

    def make(user, language: str = "en"):
        response = login(user.username, PASSWORD)
        assert response.status_code == 200, response.json()
        return bearer(response.json()["access"], language=language)

    return make
