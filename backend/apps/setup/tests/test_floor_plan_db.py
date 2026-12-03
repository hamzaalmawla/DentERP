"""Chair labels and the floor plan against PostgreSQL (P1.5b): the constraints, the ORM
adapter, the seeded labels and the Floor plan page."""

import json
from datetime import UTC, datetime
from io import StringIO

import pytest
from django.core.management import call_command
from django.db import IntegrityError, transaction

from apps.core.models import AuditLog
from apps.setup import container
from apps.setup.application.dtos import ChairPlacement, ChairStatus
from apps.setup.infrastructure.repositories import OrmChairRepository
from apps.setup.models import Chair, ChairStatusChange, Clinic

pytestmark = pytest.mark.django_db


def make_clinic(number="5", chairs=3) -> Clinic:
    clinic = Clinic.objects.create(
        number=number, name_ar="عيادة", name_en="Clinic", type="treatment"
    )
    for n in range(1, chairs + 1):
        Chair.objects.create(clinic=clinic, number=n)
    return clinic


def refused(**values) -> None:
    with pytest.raises(IntegrityError), transaction.atomic():
        Chair.objects.create(**values)


class TestConstraints:
    def test_label_is_unique_in_the_clinic_when_set(self):
        clinic, other = make_clinic("1", 0), make_clinic("2", 0)
        Chair.objects.create(clinic=clinic, number=1, label="A1")
        Chair.objects.create(clinic=clinic, number=2)
        Chair.objects.create(clinic=clinic, number=3)  # two empty labels are fine
        Chair.objects.create(clinic=other, number=1, label="A1")
        refused(clinic=clinic, number=4, label="A1")

    def test_one_active_chair_per_cell(self):
        clinic = make_clinic("1", 0)
        old = Chair.objects.create(clinic=clinic, number=1, layout_row=1, layout_col=1)
        refused(clinic=clinic, number=2, layout_row=1, layout_col=1)
        old.deactivate()
        Chair.objects.create(clinic=clinic, number=2, layout_row=1, layout_col=1)


class TestOrmChairRepository:
    def test_arrange_swaps_cells_in_one_go(self):
        clinic = make_clinic()
        a, b, _c = Chair.objects.filter(clinic=clinic).order_by("number")
        repo = OrmChairRepository()
        repo.arrange(
            clinic.pk, 2, 6, [ChairPlacement(a.pk, "A", 1, 1), ChairPlacement(b.pk, "B", 1, 2)]
        )
        repo.arrange(
            clinic.pk, 3, 4, [ChairPlacement(a.pk, "A", 1, 2), ChairPlacement(b.pk, "B", 1, 1)]
        )

        assert [
            (c.label, c.layout_row, c.layout_col)
            for c in repo.list_for_clinic([clinic.pk], in_service_only=False)
        ] == [
            ("A", 1, 2),
            ("B", 1, 1),
            ("", None, None),
        ]
        clinic.refresh_from_db()
        assert (clinic.layout_rows, clinic.layout_cols) == (3, 4)
        assert repo.labels_in_clinic(clinic.pk) == {"A": a.pk, "B": b.pk}

    def test_status_reason_and_since_from_the_newest_change(self):
        clinic = make_clinic(chairs=1)
        chair = Chair.objects.get(clinic=clinic)
        repo = OrmChairRepository()
        repo.set_status(
            chair.pk,
            ChairStatus.OUT_OF_SERVICE,
            reason="Old",
            by_user_id=None,
            at=datetime(2026, 12, 1, 8, tzinfo=UTC),
        )
        repo.set_status(
            chair.pk,
            ChairStatus.IN_SERVICE,
            reason="New",
            by_user_id=None,
            at=datetime(2026, 12, 1, 9, tzinfo=UTC),
        )

        found = repo.get(chair.pk, for_update=True)
        assert (found.status_reason, found.status_since) == (
            "New",
            datetime(2026, 12, 1, 9, tzinfo=UTC),
        )
        assert ChairStatusChange.objects.count() == 2

    def test_layout_version_changes_with_each_kind_of_change(self):
        clinic = make_clinic()
        chair = Chair.objects.filter(clinic=clinic).first()
        repo = OrmChairRepository()
        versions = [repo.layout_version(), repo.layout_version(clinic.pk)]
        assert repo.layout_version() == versions[0]

        repo.arrange(clinic.pk, 2, 6, [ChairPlacement(chair.pk, "A", 1, 1)])
        versions.append(repo.layout_version())
        repo.set_status(
            chair.pk,
            ChairStatus.OUT_OF_SERVICE,
            reason="x",
            by_user_id=None,
            at=datetime(2030, 1, 1, tzinfo=UTC),
        )
        versions.append(repo.layout_version())
        Chair.objects.create(clinic=clinic, number=9)
        versions.append(repo.layout_version())

        assert len(set(versions[1:])) == 4
        assert len({versions[0], *versions[2:]}) == 4


class TestArrangeChairsService:
    def test_saves_and_audits(self):
        clinic = make_clinic()
        a = Chair.objects.filter(clinic=clinic).first()
        from apps.core.application.dtos import Actor
        from apps.setup.application.dtos import ArrangeChairsCommand

        container.arrange_chairs().execute(
            Actor(1, "super_admin"),
            ArrangeChairsCommand(clinic.pk, 2, 6, (ChairPlacement(a.pk, "Endo 1", 1, 1),)),
        )

        a.refresh_from_db()
        assert (a.label, a.layout_row, a.layout_col) == ("Endo 1", 1, 1)
        assert AuditLog.objects.get(action="arrange_chairs").object_id == str(clinic.pk)


class TestSeed:
    def test_seeded_chairs_get_labels_1_to_12_in_2_by_6(self):
        call_command("seed_defaults", stdout=StringIO())
        call_command("seed_defaults", stdout=StringIO())

        for clinic in Clinic.objects.all():
            chairs = list(Chair.objects.filter(clinic=clinic).order_by("number"))
            assert [c.label for c in chairs] == [str(n) for n in range(1, 13)]
            assert [(c.layout_row, c.layout_col) for c in chairs][:7] == [
                (1, 1),
                (1, 2),
                (1, 3),
                (1, 4),
                (1, 5),
                (1, 6),
                (2, 1),
            ]
            assert (clinic.layout_rows, clinic.layout_cols) == (2, 6)

    def test_a_chair_already_named_keeps_its_label(self):
        call_command("seed_defaults", stdout=StringIO())
        chair = Chair.objects.order_by("pk").first()
        chair.label = "VIP"
        chair.save()

        call_command("seed_defaults", stdout=StringIO())

        chair.refresh_from_db()
        assert chair.label == "VIP"


class TestFloorPlanPage:
    def url(self, clinic):
        return f"/dashboard/setup/clinic/{clinic.pk}/floor-plan/"

    @pytest.mark.parametrize("role", ["super_admin", "dean"])
    def test_admins_save_the_plan(self, dashboard, role):
        clinic = make_clinic()
        a, b, _c = Chair.objects.filter(clinic=clinic).order_by("number")
        client = dashboard(role)

        page = client.get(self.url(clinic))
        assert page.status_code == 200
        assert page.context["plan"]["rows"] == 2

        response = client.post(
            self.url(clinic),
            {
                "rows": "2",
                "cols": "3",
                "placements": json.dumps(
                    [
                        {"id": a.pk, "label": "A1", "row": 1, "col": 3},
                        {"id": b.pk, "label": "", "row": 2, "col": 1},
                    ]
                ),
            },
        )
        assert response.status_code == 302
        a.refresh_from_db()
        assert (a.label, a.layout_col) == ("A1", 3)

    def test_an_error_is_shown_on_the_page(self, dashboard):
        clinic = make_clinic()
        a, b, _c = Chair.objects.filter(clinic=clinic).order_by("number")

        response = dashboard().post(
            self.url(clinic),
            {
                "rows": "2",
                "cols": "6",
                "placements": json.dumps(
                    [{"id": a.pk, "row": 1, "col": 1}, {"id": b.pk, "row": 1, "col": 1}]
                ),
            },
        )

        assert response.status_code == 200
        assert response.context["error"] == "Two chairs are placed in the same cell."

    @pytest.mark.parametrize("role", ["management", "reception", "supervisor"])
    def test_other_roles_are_refused(self, dashboard, role):
        assert dashboard(role).get(self.url(make_clinic())).status_code == 403

    def test_the_clinic_list_links_to_it(self, dashboard):
        clinic = make_clinic()
        assert self.url(clinic) in dashboard().get("/dashboard/setup/clinic/").content.decode()
