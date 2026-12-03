"""Chair labels and the clinic's floor plan (P1.5b, DB-23): ArrangeChairs, the new ChairDTO
fields, chair_layout_version, the seeded labels and the Floor plan page."""

from datetime import UTC, datetime, timedelta

import pytest

from apps.core.application.dtos import Actor
from apps.core.domain.errors import AccessDeniedError, DomainError, NotFoundError
from apps.setup.application.dtos import (
    ArrangeChairsCommand,
    ChairDTO,
    ChairPlacement,
    ChairStatus,
    SetChairStatusCommand,
)
from apps.setup.application.services import AddChairsCommand, ArrangeChairs
from apps.setup.domain.records import Table

from .helpers import ADMIN, NOT_ADMINS, clinic

DEAN = Actor(user_id=9, role="dean")


@pytest.fixture
def clinic_id(fakes) -> int:
    clinic_id = fakes.save(Table.CLINIC, **clinic())
    fakes.add_chairs().execute(ADMIN, AddChairsCommand(clinic_id, 3))
    fakes.audit.entries.clear()
    return clinic_id


def arrange(fakes, clinic_id, rows=2, cols=6, placements=(), actor=ADMIN):
    service = ArrangeChairs(fakes.store.clinics, fakes.store.chairs, fakes.audit, fakes.uow)
    service.execute(actor, ArrangeChairsCommand(clinic_id, rows, cols, tuple(placements)))


def chairs(fakes, clinic_id) -> list[ChairDTO]:
    return list(fakes.store.chairs.list_for_clinic([clinic_id], in_service_only=False))


def ids(fakes, clinic_id) -> list[int]:
    return [c.id for c in chairs(fakes, clinic_id)]


class TestArrangeChairs:
    def test_a_valid_save_is_one_audited_change(self, fakes, clinic_id):
        a, b, c = ids(fakes, clinic_id)

        arrange(
            fakes,
            clinic_id,
            rows=3,
            cols=4,
            placements=[ChairPlacement(a, " A1 ", 1, 1), ChairPlacement(b, "A2", 1, 2)],
        )

        found = {chair.id: chair for chair in chairs(fakes, clinic_id)}
        assert (found[a].label, found[a].layout_row, found[a].layout_col) == ("A1", 1, 1)
        assert (found[b].display_name, found[b].layout_col) == ("A2", 2)
        assert (found[c].label, found[c].layout_row, found[c].display_name) == ("", None, "3")
        assert fakes.facade().get_clinic(clinic_id).layout_rows == 3
        [entry] = fakes.audit.entries
        assert entry.action == "arrange_chairs"
        assert entry.changes["layout_rows"] == {"old": 2, "new": 3}
        assert entry.changes[f"chair_{a}"]["new"] == {"label": "A1", "cell": [1, 1]}
        assert f"chair_{c}" not in entry.changes

    def test_saving_the_same_plan_again_changes_nothing(self, fakes, clinic_id):
        a, *_ = ids(fakes, clinic_id)
        arrange(fakes, clinic_id, placements=[ChairPlacement(a, "A1", 1, 1)])
        arrange(fakes, clinic_id, placements=[ChairPlacement(a, "A1", 1, 1)])

        assert len(fakes.audit.entries) == 1

    def test_two_chairs_can_swap_cells(self, fakes, clinic_id):
        a, b, _c = ids(fakes, clinic_id)
        arrange(
            fakes, clinic_id, placements=[ChairPlacement(a, "", 1, 1), ChairPlacement(b, "", 1, 2)]
        )
        arrange(
            fakes, clinic_id, placements=[ChairPlacement(a, "", 1, 2), ChairPlacement(b, "", 1, 1)]
        )

        found = {chair.id: chair for chair in chairs(fakes, clinic_id)}
        assert (found[a].layout_col, found[b].layout_col) == (2, 1)

    def test_cell_outside_the_grid(self, fakes, clinic_id):
        a, *_ = ids(fakes, clinic_id)
        with pytest.raises(DomainError) as error:
            arrange(fakes, clinic_id, rows=2, cols=2, placements=[ChairPlacement(a, "", 3, 1)])
        assert error.value.code == "cell_outside_layout"

    def test_a_chair_left_out_must_fit_the_smaller_grid(self, fakes, clinic_id):
        a, *_ = ids(fakes, clinic_id)
        arrange(fakes, clinic_id, placements=[ChairPlacement(a, "", 2, 6)])

        with pytest.raises(DomainError, match="cell_outside_layout"):
            arrange(fakes, clinic_id, rows=2, cols=2)

    def test_two_chairs_in_one_cell(self, fakes, clinic_id):
        a, b, _c = ids(fakes, clinic_id)
        with pytest.raises(DomainError) as error:
            arrange(
                fakes,
                clinic_id,
                placements=[ChairPlacement(a, "", 1, 1), ChairPlacement(b, "", 1, 1)],
            )
        assert error.value.code == "cell_taken"
        assert error.value.details["chair_id"] == b

    def test_duplicate_label(self, fakes, clinic_id):
        a, b, _c = ids(fakes, clinic_id)
        with pytest.raises(DomainError) as error:
            arrange(fakes, clinic_id, placements=[ChairPlacement(a, "A1"), ChairPlacement(b, "a1")])
        assert error.value.code == "label_taken"

    def test_a_deactivated_chairs_label_stays_taken(self, fakes, clinic_id):
        a, b, _c = ids(fakes, clinic_id)
        arrange(fakes, clinic_id, placements=[ChairPlacement(a, "A1")])
        fakes.store.records.set_active(Table.CHAIR, a, False)

        with pytest.raises(DomainError, match="label_taken"):
            arrange(fakes, clinic_id, placements=[ChairPlacement(b, "A1")])

    def test_grid_too_small(self, fakes, clinic_id):
        with pytest.raises(DomainError) as error:
            arrange(fakes, clinic_id, rows=1, cols=2)
        assert error.value.code == "layout_too_small"

    @pytest.mark.parametrize(("rows", "cols"), [(0, 6), (2, 31), (True, 6)])
    def test_grid_size_out_of_range(self, fakes, clinic_id, rows, cols):
        with pytest.raises(DomainError, match="layout_invalid"):
            arrange(fakes, clinic_id, rows=rows, cols=cols)

    def test_label_too_long(self, fakes, clinic_id):
        a, *_ = ids(fakes, clinic_id)
        with pytest.raises(DomainError, match="label_too_long"):
            arrange(fakes, clinic_id, placements=[ChairPlacement(a, "x" * 21)])

    def test_a_chair_of_another_clinic_is_not_found(self, fakes, clinic_id):
        other = fakes.save(Table.CLINIC, **clinic(number="6"))
        fakes.add_chairs().execute(ADMIN, AddChairsCommand(other, 1))
        stranger = ids(fakes, other)[0]

        with pytest.raises(NotFoundError):
            arrange(fakes, clinic_id, placements=[ChairPlacement(stranger, "", 1, 1)])

    def test_the_dean_arranges_too(self, fakes, clinic_id):
        a, *_ = ids(fakes, clinic_id)
        arrange(fakes, clinic_id, placements=[ChairPlacement(a, "Endo 1")], actor=DEAN)

        assert chairs(fakes, clinic_id)[0].display_name == "Endo 1"

    @pytest.mark.parametrize("actor", NOT_ADMINS, ids=lambda a: a.role)
    def test_only_the_administrators(self, fakes, clinic_id, actor):
        with pytest.raises(AccessDeniedError):
            arrange(fakes, clinic_id, actor=actor)


class TestChairDTO:
    def test_display_name_falls_back_to_the_number(self):
        assert ChairDTO(1, 1, 7, ChairStatus.IN_SERVICE).display_name == "7"
        assert ChairDTO(1, 1, 7, ChairStatus.IN_SERVICE, label="B2").display_name == "B2"

    def test_status_reason_and_since_come_from_the_newest_change(self, fakes, clinic_id):
        a, *_ = ids(fakes, clinic_id)
        first = datetime(2026, 12, 1, 8, 0, tzinfo=UTC)
        fakes.clock.set(first)
        fakes.set_chair_status().execute(
            SetChairStatusCommand(a, ChairStatus.OUT_OF_SERVICE, "Broken light", None)
        )
        fakes.clock.set(first + timedelta(hours=1))
        fakes.set_chair_status().execute(
            SetChairStatusCommand(a, ChairStatus.IN_SERVICE, "Fixed", None)
        )
        fakes.clock.set(first + timedelta(hours=2))
        fakes.set_chair_status().execute(
            SetChairStatusCommand(a, ChairStatus.OUT_OF_SERVICE, "Suction pump", None)
        )

        chair = fakes.facade().get_chair(a)
        assert (chair.status_reason, chair.status_since) == (
            "Suction pump",
            first + timedelta(hours=2),
        )
        assert fakes.facade().get_chair(ids(fakes, clinic_id)[1]).status_since is None


class TestLayoutVersion:
    def test_changes_with_a_layout_and_a_status_change(self, fakes, clinic_id):
        facade = fakes.facade()
        a, *_ = ids(fakes, clinic_id)
        start = facade.chair_layout_version()
        assert facade.chair_layout_version() == start

        arrange(fakes, clinic_id, placements=[ChairPlacement(a, "A1", 1, 1)])
        after_layout = facade.chair_layout_version()
        assert after_layout != start

        fakes.set_chair_status().execute(
            SetChairStatusCommand(a, ChairStatus.OUT_OF_SERVICE, "Broken", None)
        )
        assert facade.chair_layout_version() != after_layout
