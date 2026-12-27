"""The key a clinic's PC uploads its sensor images with (DB-25)."""

import pytest

from apps.core.application.dtos import Actor
from apps.core.domain.errors import DomainError, NotFoundError
from apps.setup.application.services import SetRecordActiveCommand
from apps.setup.domain.records import Table

from .helpers import ADMIN

SENSOR = {"sensor_number": "2", "sensor_pairing_code": "A"}


def _clinic(fakes, **values) -> int:
    names = {"number": "5", "name_ar": "x", "name_en": "x", "type": "treatment"}
    return fakes.save(Table.CLINIC, **{**names, **values})


def test_the_key_names_its_clinic(fakes):
    clinic_id = _clinic(fakes, **SENSOR)

    key = fakes.renew_sensor_key().execute(ADMIN, clinic_id)

    assert fakes.facade().clinic_of_sensor_key(key) == clinic_id
    assert key not in str(fakes.store.sensor_keys)
    assert key not in str(fakes.audit.entries)
    assert fakes.audit.entries[-1].action == "renew_sensor_key"


def test_a_new_key_replaces_the_old_one(fakes):
    clinic_id = _clinic(fakes, **SENSOR)
    old = fakes.renew_sensor_key().execute(ADMIN, clinic_id)

    new = fakes.renew_sensor_key().execute(ADMIN, clinic_id)

    assert fakes.facade().clinic_of_sensor_key(old) is None
    assert fakes.facade().clinic_of_sensor_key(new) == clinic_id


@pytest.mark.parametrize("key", ["", " ", "wrong"])
def test_a_wrong_key_names_no_clinic(fakes, key):
    _clinic(fakes, **SENSOR)

    assert fakes.facade().clinic_of_sensor_key(key) is None


def test_the_key_stops_when_the_clinic_loses_its_sensor_or_is_deactivated(fakes):
    clinic_id = _clinic(fakes, **SENSOR)
    key = fakes.renew_sensor_key().execute(ADMIN, clinic_id)

    fakes.save(Table.CLINIC, clinic_id, number="5", name_ar="x", name_en="x", type="treatment")
    assert fakes.facade().clinic_of_sensor_key(key) is None

    other = _clinic(fakes, number="6", sensor_number="6", sensor_pairing_code="B")
    key = fakes.renew_sensor_key().execute(ADMIN, other)
    fakes.set_record_active().execute(ADMIN, SetRecordActiveCommand(Table.CLINIC, other, False))
    assert fakes.facade().clinic_of_sensor_key(key) is None


def test_refusals(fakes):
    without_sensor = _clinic(fakes)
    service = fakes.renew_sensor_key()

    with pytest.raises(DomainError, match="sensor_number_required"):
        service.execute(ADMIN, without_sensor)
    with pytest.raises(NotFoundError):
        service.execute(ADMIN, 999)
    with pytest.raises(DomainError):
        service.execute(Actor(9, "management"), without_sensor)
