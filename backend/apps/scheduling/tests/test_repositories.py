"""Scheduling against PostgreSQL: constraints, repositories, two seats at once, the beat
job and its Celery task (P1.5b)."""

import threading
from datetime import timedelta

import pytest
from django.db import IntegrityError, connection, transaction

from apps.core.application.dtos import Actor
from apps.core.domain.errors import DomainError
from apps.scheduling import container
from apps.scheduling.application.dtos import OccupancyEndReason
from apps.scheduling.application.services import SeatStudentCommand
from apps.scheduling.infrastructure.repositories import (
    OrmBoardAccessRepository,
    OrmOccupancyRepository,
)
from apps.scheduling.models import ChairBoardAccess, ChairOccupancy
from apps.scheduling.tasks import end_finished_occupancies

from .conftest import IN_MORNING, MORNING_END


def _seat(world, chair, *students):
    actor = Actor(world.supervisor.pk, "supervisor")
    return container.seat_student().execute(
        actor, SeatStudentCommand(chair.pk, [s.pk for s in students])
    )


def _free(world, chair):
    return container.free_chair().execute(Actor(world.supervisor.pk, "supervisor"), chair.pk)


@pytest.mark.django_db
class TestOccupancies:
    def test_seat_and_free_store_the_rows(self, world, at_damascus):
        at_damascus(IN_MORNING)
        chair = world.chairs[0]

        seated = _seat(world, chair, *world.students[:2])

        row = ChairOccupancy.objects.get(pk=seated.id)
        assert (row.chair_id, row.clinic_id, row.ends_at) == (
            chair.pk,
            world.clinic.pk,
            MORNING_END,
        )
        assert sorted(row.students.values_list("student_id", flat=True)) == sorted(
            s.pk for s in world.students[:2]
        )
        repo = OrmOccupancyRepository()
        assert repo.open_on_chair(chair.pk).id == seated.id
        assert [o.id for o in repo.open_of_students([world.students[1].pk])] == [seated.id]

        version = repo.version()
        freed = _free(world, chair)

        assert freed.end_reason == OccupancyEndReason.FREED
        assert repo.open_on_chair(chair.pk) is None
        assert repo.version() != version
        assert [o.id for o in repo.on_day(world.clinic.pk, seated.day)] == [seated.id]

    def test_one_open_occupancy_per_chair(self, world, at_damascus):
        at_damascus(IN_MORNING)
        seated = _seat(world, world.chairs[0], world.students[0])
        row = ChairOccupancy.objects.get(pk=seated.id)

        with pytest.raises(IntegrityError), transaction.atomic():
            ChairOccupancy.objects.create(
                chair=row.chair,
                clinic=row.clinic,
                date=row.date,
                session=row.session,
                ends_at=row.ends_at,
                seated_by=row.seated_by,
                seated_at=row.seated_at,
            )

    def test_repository_create_turns_the_index_into_chair_busy(self, world, at_damascus):
        at_damascus(IN_MORNING)
        seated = _seat(world, world.chairs[0], world.students[0])
        repo = OrmOccupancyRepository()
        from apps.scheduling.application.dtos import NewOccupancy

        with pytest.raises(DomainError) as caught:
            repo.create(
                NewOccupancy(
                    chair_id=seated.chair_id,
                    clinic_id=seated.clinic_id,
                    day=seated.day,
                    session_id=seated.session_id,
                    student_ids=(world.students[1].pk,),
                    seated_by_id=seated.seated_by_id,
                    seated_at=seated.seated_at,
                    ends_at=seated.ends_at,
                )
            )
        assert caught.value.code == "chair_busy"

    def test_beat_task_ends_finished_sessions_once(self, world, at_damascus):
        clock = at_damascus(IN_MORNING)
        seated = _seat(world, world.chairs[0], world.students[0])

        clock.set(MORNING_END - timedelta(seconds=1))
        assert end_finished_occupancies() == 0
        clock.set(MORNING_END)
        assert end_finished_occupancies() == 1
        assert end_finished_occupancies() == 0

        row = ChairOccupancy.objects.get(pk=seated.id)
        assert (row.end_reason, row.freed_by_id) == ("session_end", None)
        assert row.freed_at == MORNING_END

    def test_beat_job_is_scheduled(self, settings):
        entry = settings.CELERY_BEAT_SCHEDULE["scheduling.end_finished_occupancies"]
        assert entry["task"] == "scheduling.end_finished_occupancies"
        assert entry["schedule"] == 60.0

    def test_facade_occupancies_on(self, world, at_damascus):
        at_damascus(IN_MORNING)
        seated = _seat(world, world.chairs[0], world.students[0])

        found = container.facade().occupancies_on(world.clinic.pk, seated.day)
        assert [o.id for o in found] == [seated.id]


@pytest.mark.django_db
class TestBoardAccess:
    def test_grant_revoke_and_one_active_grant(self, world):
        repo = OrmBoardAccessRepository()
        grant = repo.grant(world.manager.pk, by_user_id=world.dean.pk, at=IN_MORNING)

        assert repo.active(world.manager.pk) == grant
        assert [g.id for g in repo.list_active()] == [grant.id]
        with pytest.raises(IntegrityError), transaction.atomic():
            ChairBoardAccess.objects.create(
                user=world.manager, granted_by=world.dean, granted_at=IN_MORNING
            )

        version = repo.version()
        repo.revoke(grant.id)

        assert repo.active(world.manager.pk) is None
        assert repo.version() != version
        # Never deleted: the grant stays, inactive.
        assert ChairBoardAccess.all_objects.filter(pk=grant.id, is_active=False).exists()
        assert repo.grant(world.manager.pk, by_user_id=world.dean.pk, at=IN_MORNING).id != grant.id

    def test_services_with_real_adapters(self, world):
        dean = Actor(world.dean.pk, "dean")
        container.grant_board_access().execute(dean, world.admin.pk)

        assert container.facade().can_view_board(world.admin.pk)
        assert container.facade().can_view_board(world.dean.pk)
        assert not container.facade().can_view_board(world.manager.pk)
        with pytest.raises(DomainError) as caught:
            container.grant_board_access().execute(dean, world.supervisor.pk)
        assert caught.value.code == "not_an_admin"

        container.revoke_board_access().execute(dean, world.admin.pk)
        assert not container.facade().can_view_board(world.admin.pk)

    def test_grantable_users(self, world):
        ids = {user.id for user in container.grantable_users()}
        assert ids == {world.admin.pk, world.manager.pk}


@pytest.mark.django_db(transaction=True)  # real commits, from two threads
def test_two_supervisors_seating_one_chair_at_once_one_wins(world, at_damascus):
    at_damascus(IN_MORNING)
    chair = world.chairs[0]
    barrier = threading.Barrier(2)
    results, errors = [], []

    def seat(student):
        try:
            barrier.wait()
            results.append(_seat(world, chair, student))
        except DomainError as error:
            errors.append(error.code)
        finally:
            connection.close()

    threads = [threading.Thread(target=seat, args=(s,)) for s in world.students[:2]]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()

    assert len(results) == 1
    assert errors == ["chair_busy"]
    assert ChairOccupancy.objects.filter(chair=chair, freed_at__isnull=True).count() == 1


@pytest.mark.django_db(transaction=True)
def test_one_student_seated_at_two_chairs_at_once_one_wins(world, at_damascus):
    at_damascus(IN_MORNING)
    student = world.students[0]
    barrier = threading.Barrier(2)
    results, errors = [], []

    def seat(chair):
        try:
            barrier.wait()
            results.append(_seat(world, chair, student))
        except DomainError as error:
            errors.append(error.code)
        finally:
            connection.close()

    threads = [threading.Thread(target=seat, args=(c,)) for c in world.chairs]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()

    assert len(results) == 1
    assert errors == ["student_already_seated"]
