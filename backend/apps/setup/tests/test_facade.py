"""The setup facade (docs/contracts.md) and the US-01 acceptance criteria, with in-memory
fakes. The same facade over the database is checked in test_repositories.py."""

from datetime import date, time
from decimal import Decimal

import pytest

from apps.academics.application.dtos import GradingSchemeDTO, GradingType
from apps.academics.testing import InMemoryAcademicsFacade
from apps.core.domain.errors import DomainError, NotFoundError
from apps.setup.application.dtos import CaseKind, ChairStatus, ClinicType
from apps.setup.application.queries import GetLookups
from apps.setup.application.services import AddChairsCommand, SetRecordActiveCommand
from apps.setup.domain.records import Table

from .helpers import ADMIN, clinic, department, session, term


@pytest.fixture
def facade(fakes):
    return fakes.facade()


class TestUS01:
    """US-01: create clinic 5 (treatment, 12 chairs) and 5 sessions; the chairs appear in
    distribution and rounds; deactivating a chair hides it from new distributions but keeps
    its history."""

    @pytest.fixture
    def clinic_5(self, fakes):
        clinic_id = fakes.save(Table.CLINIC, **clinic(number="5"))
        fakes.add_chairs().execute(ADMIN, AddChairsCommand(clinic_id, 12))
        for order, start in enumerate((8, 10, 12, 14, 16), start=1):
            fakes.save(
                Table.SESSION,
                **session(
                    clinic_type=None,
                    clinic_id=clinic_id,
                    name_en=f"Session {order}",
                    start_time=time(start),
                    end_time=time(start + 1, 30),
                    order=order,
                ),
            )
        return clinic_id

    def test_us01_create_a_clinic_with_12_chairs_and_5_sessions(self, facade, clinic_5):
        assert facade.get_clinic(clinic_5).type == ClinicType.TREATMENT
        assert len(facade.list_chairs(clinic_5)) == 12
        assert [s.name_en for s in facade.list_sessions(clinic_5)] == [
            f"Session {n}" for n in range(1, 6)
        ]

    def test_us01_the_chairs_appear_in_distribution_and_rounds(self, facade, clinic_5):
        # Distribution reads the chairs in service; rounds read every active chair.
        assert len(facade.list_chairs(clinic_5, in_service_only=True)) == 12
        assert len(facade.list_chairs(clinic_5)) == 12

    def test_us01_deactivating_a_chair_hides_it_but_keeps_its_history(
        self, fakes, facade, clinic_5
    ):
        chair = facade.list_chairs(clinic_5)[0]
        facade.set_chair_status(
            chair.id, ChairStatus.OUT_OF_SERVICE, reason="Broken light", by_user_id=3
        )

        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.CHAIR, chair.id, False)
        )

        assert chair.id not in [c.id for c in facade.list_chairs(clinic_5, in_service_only=True)]
        assert chair.id not in [c.id for c in facade.list_chairs(clinic_5)]
        assert [h.reason for h in fakes.store.chairs.history(chair.id)] == ["Broken light"]
        with pytest.raises(NotFoundError):
            facade.get_chair(chair.id)


class TestFacade:
    def test_current_term(self, fakes, facade):
        with pytest.raises(NotFoundError):
            facade.current_term()

        term_id = fakes.save(Table.TERM, **term())

        assert facade.current_term().id == term_id

    def test_departments(self, fakes, facade):
        first = fakes.save(Table.DEPARTMENT, **department(name_ar="ب"))
        second = fakes.save(Table.DEPARTMENT, **department(name_ar="أ"))
        fakes.store.records.set_active(Table.DEPARTMENT, first, False)

        assert [d.id for d in facade.list_departments()] == [second]
        assert facade.get_department(second).name_ar == "أ"
        with pytest.raises(NotFoundError):
            facade.get_department(first)

    def test_clinics_by_number_and_type(self, fakes, facade):
        ten = fakes.save(Table.CLINIC, **clinic(number="10"))
        two = fakes.save(Table.CLINIC, **clinic(number="2", type="diagnosis"))
        gone = fakes.save(Table.CLINIC, **clinic(number="3"))
        fakes.store.records.set_active(Table.CLINIC, gone, False)

        assert [c.id for c in facade.list_clinics()] == [two, ten]
        assert [c.id for c in facade.list_clinics(type=ClinicType.DIAGNOSIS)] == [two]
        with pytest.raises(NotFoundError):
            facade.get_clinic(gone)

    def test_sessions_of_the_clinic_or_else_of_its_type(self, fakes, facade):
        own = fakes.save(Table.CLINIC, **clinic(number="1"))
        other = fakes.save(Table.CLINIC, **clinic(number="2"))
        typed = fakes.save(Table.SESSION, **session())
        mine = fakes.save(Table.SESSION, **session(clinic_type=None, clinic_id=own))

        assert [s.id for s in facade.list_sessions(own)] == [mine]
        assert [s.id for s in facade.list_sessions(other)] == [typed]

    def test_set_chair_status_through_the_facade(self, fakes, facade):
        clinic_id = fakes.save(Table.CLINIC, **clinic())
        chair_id = fakes.save(Table.CHAIR, clinic_id=clinic_id, number=1)

        with pytest.raises(DomainError) as error:
            facade.set_chair_status(chair_id, ChairStatus.OUT_OF_SERVICE, reason="", by_user_id=1)
        assert error.value.code == "reason_required"

        chair = facade.set_chair_status(
            chair_id, ChairStatus.OUT_OF_SERVICE, reason="Leak", by_user_id=None
        )
        assert not chair.in_service
        assert facade.get_chair(chair_id) == chair

    def test_lists(self, fakes, facade):
        department_id = fakes.save(Table.DEPARTMENT, **department())
        case_type = fakes.save(Table.CASE_TYPE, name_ar="أمامية", name_en="Anterior", kind="lab")
        treatment = fakes.save(
            Table.TREATMENT_TYPE,
            name_ar="أمامية",
            name_en="Anterior",
            department_id=department_id,
            case_type_id=case_type,
        )
        fault = fakes.save(Table.FAULT_CATEGORY, name_ar="كهرباء", name_en="Power", blocks_chair=1)
        second = fakes.save(Table.CHECKLIST_ITEM, name_ar="ب", name_en="B", order=2)
        first = fakes.save(Table.CHECKLIST_ITEM, name_ar="أ", name_en="A", order=1)

        assert facade.get_case_type(case_type).kind == "lab"
        assert facade.get_treatment_type(treatment).department_id == department_id
        assert facade.get_fault_category(fault).blocks_chair is True
        assert [i.id for i in facade.list_checklist_items()] == [first, second]
        for missing in (facade.get_case_type, facade.get_treatment_type):
            with pytest.raises(NotFoundError):
                missing(999)

    def test_the_f1_lists_in_order_active_only(self, fakes, facade):
        """P1.4: what a diagnosis is checked against."""
        second = fakes.save(
            Table.MEDICAL_HISTORY_ITEM,
            question_ar="ب",
            question_en="B",
            answer_type="text",
            is_alert=1,
            order=2,
        )
        first = fakes.save(
            Table.MEDICAL_HISTORY_ITEM,
            question_ar="أ",
            question_en="A",
            answer_type="yes_no",
            is_alert=0,
            order=1,
        )
        code = fakes.save(
            Table.TOOTH_CODE, letter="D", meaning_ar="نخر", meaning_en="D", color="#ff0000"
        )
        site = fakes.save(Table.SOFT_TISSUE_SITE, name_ar="الشفاه", name_en="Lips")
        gone = fakes.save(Table.SOFT_TISSUE_SITE, name_ar="اللسان", name_en="Tongue")
        fakes.set_record_active().execute(
            ADMIN, SetRecordActiveCommand(Table.SOFT_TISSUE_SITE, gone, False)
        )
        index = fakes.save(
            Table.INDEX_DEFINITION,
            kind="plaque",
            tooth=16,
            surface="buccal",
            min_score=0,
            max_score=3,
        )

        items = facade.list_medical_history_items()
        assert [(i.id, i.is_alert) for i in items] == [(first, False), (second, True)]
        assert items[1].answer_type == "text"
        assert [c.id for c in facade.list_tooth_codes()] == [code]
        assert [s.id for s in facade.list_soft_tissue_sites()] == [site]
        [definition] = facade.list_index_definitions()
        assert (definition.id, definition.min_score, definition.max_score) == (index, 0, 3)

    def test_settings_and_version(self, fakes, facade):
        version = facade.get_lookups_version()
        fakes.update_settings().execute(ADMIN, {"photo_max_mb": 4})

        assert facade.get_setting("photo_max_mb") == 4
        assert facade.get_setting("missing", default="x") == "x"
        assert facade.get_lookups_version() == version + 1

    def test_bump_lookups_version(self, facade):
        """P1.15: academics bumps the version when a grading scheme changes."""
        version = facade.get_lookups_version()

        assert facade.bump_lookups_version() == version + 1
        assert facade.get_lookups_version() == version + 1


class TestListsForAcademics:
    """P1.2: the terms and case types a course is set up with."""

    def test_list_terms_newest_first_active_only(self, fakes, facade):
        current = fakes.save(Table.TERM, **term())
        older = fakes.save(
            Table.TERM,
            **term(
                name="Old",
                start_date=date(2025, 9, 1),
                end_date=date(2026, 1, 30),
                is_current=False,
            ),
        )
        gone = fakes.save(
            Table.TERM,
            **term(
                name="Gone",
                start_date=date(2024, 9, 1),
                end_date=date(2025, 1, 30),
                is_current=False,
            ),
        )
        fakes.set_record_active().execute(ADMIN, SetRecordActiveCommand(Table.TERM, gone, False))

        assert [t.id for t in facade.list_terms()] == [current, older]
        assert facade.list_terms()[0].is_current

    def test_list_case_types_in_order_and_by_kind(self, fakes, facade):
        lab = fakes.save(Table.CASE_TYPE, name_ar="مخبر", name_en="Lab", kind="lab", order=1)
        molar = fakes.save(
            Table.CASE_TYPE, name_ar="رحى", name_en="Molar", kind="clinical", order=3
        )
        anterior = fakes.save(
            Table.CASE_TYPE, name_ar="أمامية", name_en="Anterior", kind="clinical", order=2
        )

        assert [c.id for c in facade.list_case_types()] == [lab, anterior, molar]
        assert [c.id for c in facade.list_case_types(kind=CaseKind.CLINICAL)] == [anterior, molar]


class TestGetLookups:
    """P1.15: GET /lookups/ carries the active grading schemes, read from academics."""

    def test_the_lists_carry_the_grading_schemes(self, fakes):
        academics = InMemoryAcademicsFacade()
        numeric = academics.add_scheme(
            GradingSchemeDTO(1, GradingType.NUMERIC, Decimal(0), Decimal(100))
        )
        codes = academics.add_scheme(GradingSchemeDTO(2, GradingType.CODE, codes=("A", "B")))
        s = fakes.store

        lookups = GetLookups(s.lookups, s.settings, academics).execute()

        assert lookups.grading_schemes == (numeric, codes)
        assert lookups.version == s.settings.lookups_version()
