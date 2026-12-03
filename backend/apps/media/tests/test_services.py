"""The media services with in-memory fakes of their ports (ST-11, SYS-06)."""

import re
from dataclasses import replace
from datetime import timedelta
from urllib.parse import parse_qs, urlparse

import pytest

from apps.core.domain.errors import AccessDeniedError, ConflictError, DomainError, NotFoundError
from apps.media.application.dtos import MediaKind, MediaOwner, OwnerKind
from apps.media.testing import noisy_png, png_with_text

from .conftest import (
    CASE,
    DIAGNOSIS,
    NOW,
    OTHER_DIAGNOSIS,
    OTHER_PATIENT,
    OTHER_STUDENT_ACTOR,
    PATIENT,
    RECEPTION,
    STEP,
    STUDENT,
    STUDENT_ACTOR,
    SUPERVISOR,
    TECHNICIAN,
    TICKET,
)


class TestUpload:
    def test_a_student_uploads_an_xray_of_their_patient(self, fakes):
        result = fakes.upload(key="phone-1")

        media = result.media
        assert result.created
        assert (media.kind, media.patient_id, media.uploaded_by_id) == (
            MediaKind.XRAY,
            PATIENT,
            STUDENT,
        )
        assert media.owner is None
        record = fakes.media.get(media.id)
        assert fakes.storage.files[record.file_name].content_type == "image/jpeg"
        assert fakes.audit.actions() == ["create"]

    def test_the_file_is_stored_under_a_random_name(self, fakes):
        first = fakes.media.get(fakes.upload().media.id).file_name
        second = fakes.media.get(fakes.upload().media.id).file_name

        assert first != second
        # Nothing but random hex: no patient name, file number or id in the key.
        assert re.fullmatch(r"media/[0-9a-f]{32}\.jpg", first)

    def test_a_png_is_kept_as_png(self, fakes):
        media = fakes.upload(content=png_with_text(), kind=MediaKind.PHOTO).media

        record = fakes.media.get(media.id)
        assert (record.content_type, record.file_name[-4:]) == ("image/png", ".png")

    @pytest.mark.parametrize(
        "content",
        [
            b"%PDF-1.7 not an image",
            b"GIF89a" + b"\x00" * 100,
            b"\xff\xd8\xff\xe0 a JPEG header and nothing else",
        ],
        ids=["pdf", "gif", "broken-jpeg"],
    )
    def test_a_file_that_is_not_a_jpeg_or_png_is_refused(self, fakes, content):
        with pytest.raises(DomainError, match="unsupported_file_type"):
            fakes.upload(content=content)

        assert fakes.storage.files == {}
        assert fakes.media.rows == {}

    def test_a_file_larger_than_the_setting_is_refused(self, fakes):
        fakes.setup.settings["photo_max_mb"] = 1
        big = noisy_png(700)  # about 1.4 MB
        assert len(big) > 1024 * 1024

        with pytest.raises(DomainError, match="file_too_large") as refused:
            fakes.upload(content=big, kind=MediaKind.PHOTO)

        assert refused.value.details == {"max_mb": 1}
        assert fakes.storage.files == {}

    def test_the_limit_is_2_mb_without_the_setting(self, fakes):
        fakes.upload(content=noisy_png(700), kind=MediaKind.PHOTO)  # 1.4 MB: allowed

        with pytest.raises(DomainError, match="file_too_large"):
            fakes.upload(content=noisy_png(900), kind=MediaKind.PHOTO)  # 2.4 MB

    def test_an_empty_file_is_refused(self, fakes):
        with pytest.raises(DomainError, match="file_empty"):
            fakes.upload(content=b"")

    def test_taken_in_the_future_is_refused(self, fakes):
        with pytest.raises(DomainError, match="taken_at_in_future"):
            fakes.upload(taken_at=NOW + timedelta(hours=1))
        fakes.upload(taken_at=NOW + timedelta(minutes=2))  # a phone clock a little fast

    def test_the_same_idempotency_key_returns_the_same_file_and_stores_one(self, fakes):
        first = fakes.upload(key="queue-7")
        retry = fakes.upload(key="queue-7")

        assert retry.media == first.media
        assert not retry.created
        assert len(fakes.storage.files) == 1
        assert len(fakes.media.rows) == 1
        assert fakes.thumbnails.queued == [first.media.id]

    def test_keys_belong_to_their_user(self, fakes):
        mine = fakes.upload(key="queue-1")
        fakes.patients.ensure_assignment(PATIENT, 41, "diagnosis")

        theirs = fakes.upload(OTHER_STUDENT_ACTOR, key="queue-1")

        assert theirs.media.id != mine.media.id

    def test_a_key_reused_for_another_upload_is_refused(self, fakes):
        fakes.upload(key="queue-7")

        with pytest.raises(ConflictError, match="idempotency_key_reused"):
            fakes.upload(key="queue-7", kind=MediaKind.PHOTO)

    def test_a_key_longer_than_100_characters_is_refused(self, fakes):
        with pytest.raises(DomainError, match="idempotency_key_invalid"):
            fakes.upload(key="k" * 101)

    def test_a_patient_outside_scope_is_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.upload(patient_id=OTHER_PATIENT)

    def test_a_technician_uploads_a_fault_photo_without_a_patient(self, fakes):
        media = fakes.upload(TECHNICIAN, kind=MediaKind.PHOTO, patient_id=None).media

        assert media.patient_id is None

    def test_a_technician_cannot_upload_for_a_patient(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.upload(TECHNICIAN, patient_id=PATIENT)

    def test_other_roles_are_refused(self, fakes):
        with pytest.raises(AccessDeniedError):
            fakes.upload(RECEPTION, patient_id=None)

    def test_the_thumbnail_is_queued_after_the_commit(self, fakes):
        media = fakes.upload().media

        assert fakes.thumbnails.queued == [media.id]
        assert fakes.uow.commits == 1

    def test_nothing_is_queued_when_the_upload_fails(self, fakes):
        with pytest.raises(DomainError):
            fakes.upload(content=b"junk")

        assert fakes.thumbnails.queued == []


class TestMetadata:
    def test_exif_location_and_device_are_removed(self, fakes):
        from apps.media.testing import jpeg_with_metadata

        original = jpeg_with_metadata()
        assert b"PhoneMaker" in original
        media = fakes.upload(content=original).media

        stored = fakes.storage.files[fakes.media.get(media.id).file_name].content
        assert b"PhoneMaker" not in stored
        assert b"Phone 15" not in stored
        assert b"Patient Ahmad" not in stored
        assert b"Exif" not in stored

    def test_png_text_chunks_are_removed(self, fakes):
        media = fakes.upload(content=png_with_text(), kind=MediaKind.PHOTO).media

        stored = fakes.storage.files[fakes.media.get(media.id).file_name].content
        assert b"Patient Ahmad" not in stored


class TestThumbnail:
    def test_the_task_makes_a_thumbnail_without_metadata(self, fakes):
        from apps.media.testing import jpeg_with_metadata

        media = fakes.upload(content=jpeg_with_metadata(1200, 800)).media

        done = fakes.thumbnail_service().execute(media.id)

        assert done.has_thumbnail
        record = fakes.media.get(media.id)
        assert record.thumbnail_name.startswith("media/thumbnails/")
        thumb = fakes.storage.files[record.thumbnail_name]
        assert thumb.content_type == "image/jpeg"
        assert b"PhoneMaker" not in thumb.content
        from io import BytesIO

        from PIL import Image

        assert max(Image.open(BytesIO(thumb.content)).size) == 320

    def test_running_it_twice_makes_one_thumbnail(self, fakes):
        media = fakes.upload().media
        fakes.thumbnail_service().execute(media.id)

        fakes.thumbnail_service().execute(media.id)

        assert len([n for n in fakes.storage.files if "thumbnails" in n]) == 1

    def test_a_missing_file_is_skipped(self, fakes):
        assert fakes.thumbnail_service().execute(999) is None


class TestSignedLinks:
    def test_links_expire_after_10_minutes(self, fakes):
        media = fakes.upload().media
        fakes.thumbnail_service().execute(media.id)

        links = fakes.queries().links(STUDENT_ACTOR, media.id).links

        assert links.expires_at == NOW + timedelta(minutes=10)
        assert parse_qs(urlparse(links.url).query)["expires_in"] == ["600"]
        assert parse_qs(urlparse(links.thumbnail_url).query)["expires_in"] == ["600"]

    def test_no_thumbnail_link_before_the_task_ran(self, fakes):
        media = fakes.upload().media

        assert fakes.queries().links(STUDENT_ACTOR, media.id).links.thumbnail_url is None

    def test_the_facade_signs_too(self, fakes):
        media = fakes.upload().media

        signed = fakes.facade().signed_url(media.id)

        assert signed.expires_at == NOW + timedelta(minutes=10)
        assert "expires_in=600" in signed.url


class TestScope:
    def _attached(self, fakes, owner: MediaOwner, actor=STUDENT_ACTOR, **upload):
        media = fakes.upload(actor, **upload).media
        fakes.facade().attach([media.id], owner)
        return media

    def test_an_unattached_file_is_read_by_its_uploader_only(self, fakes):
        media = fakes.upload().media
        fakes.patients.readable.add((OTHER_STUDENT_ACTOR.user_id, PATIENT))

        assert fakes.queries().get(STUDENT_ACTOR, media.id).id == media.id
        for other in (OTHER_STUDENT_ACTOR, SUPERVISOR, TECHNICIAN):
            with pytest.raises(NotFoundError):
                fakes.queries().get(other, media.id)

    def test_a_diagnosis_xray_is_read_by_the_supervisor_of_its_clinic(self, fakes):
        media = self._attached(fakes, MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT))

        assert fakes.queries().get(SUPERVISOR, media.id).id == media.id
        assert fakes.queries().get(STUDENT_ACTOR, media.id).id == media.id

    def test_a_student_gets_404_on_another_students_patient_photo(self, fakes):
        media = self._attached(fakes, MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT))

        with pytest.raises(NotFoundError):
            fakes.queries().get(OTHER_STUDENT_ACTOR, media.id)

    def test_the_patient_and_the_record_must_both_be_in_scope(self, fakes):
        media = self._attached(fakes, MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT))
        # Readable patient, but not this diagnosis.
        fakes.patients.readable.add((OTHER_STUDENT_ACTOR.user_id, PATIENT))
        with pytest.raises(NotFoundError):
            fakes.queries().get(OTHER_STUDENT_ACTOR, media.id)
        # Readable diagnosis, but no longer the patient.
        fakes.patients.end_assignments(PATIENT, student_id=STUDENT)
        with pytest.raises(NotFoundError):
            fakes.queries().get(STUDENT_ACTOR, media.id)

    def test_case_and_step_photos_ask_workcards(self, fakes):
        case = self._attached(fakes, MediaOwner(OwnerKind.CASE, CASE, PATIENT))
        step = self._attached(fakes, MediaOwner(OwnerKind.STEP, STEP, PATIENT))

        assert fakes.queries().get(STUDENT_ACTOR, case.id)
        assert fakes.queries().get(STUDENT_ACTOR, step.id)
        fakes.workcards.cases[CASE] = replace(fakes.workcards.cases[CASE], student_id=99)
        for media in (case, step):
            with pytest.raises(NotFoundError):
                fakes.queries().get(STUDENT_ACTOR, media.id)

    def test_a_technician_sees_ticket_photos_only(self, fakes):
        ticket = self._attached(
            fakes, MediaOwner(OwnerKind.TICKET, TICKET), SUPERVISOR, patient_id=None
        )
        xray = self._attached(fakes, MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT))
        fakes.patients.readable.add((TECHNICIAN.user_id, PATIENT))  # even if it could

        assert fakes.queries().get(TECHNICIAN, ticket.id).id == ticket.id
        with pytest.raises(NotFoundError):
            fakes.queries().get(TECHNICIAN, xray.id)

    def test_a_ticket_photo_is_read_by_who_may_read_the_ticket(self, fakes):
        ticket = self._attached(
            fakes, MediaOwner(OwnerKind.TICKET, TICKET), SUPERVISOR, patient_id=None
        )

        assert fakes.queries().get(SUPERVISOR, ticket.id)
        with pytest.raises(NotFoundError):
            fakes.queries().get(STUDENT_ACTOR, ticket.id)

    def test_other_roles_read_nothing(self, fakes):
        media = self._attached(fakes, MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT))
        fakes.patients.readable.add((RECEPTION.user_id, PATIENT))

        with pytest.raises(NotFoundError):
            fakes.queries().get(RECEPTION, media.id)

    def test_a_missing_file_is_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.queries().get(STUDENT_ACTOR, 999)


class TestAttach:
    def test_attach_links_the_files_to_their_record(self, fakes):
        first, second = fakes.upload().media, fakes.upload().media
        owner = MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT)

        attached = fakes.facade().attach([second.id, first.id], owner, by_user_id=STUDENT)

        assert [m.id for m in attached] == [second.id, first.id]
        assert all(m.owner == owner for m in attached)
        assert [m.id for m in fakes.facade().media_of(owner)] == [first.id, second.id]
        assert fakes.audit.actions().count("attach") == 2

    def test_attaching_again_to_the_same_owner_changes_nothing(self, fakes):
        media = fakes.upload().media
        owner = MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT)
        fakes.facade().attach([media.id], owner)

        fakes.facade().attach([media.id], owner)

        assert fakes.audit.actions().count("attach") == 1

    def test_a_file_of_another_record_is_refused(self, fakes):
        media = fakes.upload().media
        fakes.facade().attach([media.id], MediaOwner(OwnerKind.STEP, STEP, PATIENT))

        with pytest.raises(ConflictError, match="media_already_attached"):
            fakes.facade().attach([media.id], MediaOwner(OwnerKind.CASE, CASE, PATIENT))

    def test_versions_of_a_diagnosis_share_their_xrays(self, fakes):
        """P1.4 #9: the file stays with the version it was first attached to."""
        media = fakes.upload().media
        first = MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT)
        fakes.facade().attach([media.id], first)

        shared = fakes.facade().attach([media.id], MediaOwner(OwnerKind.DIAGNOSIS, 99, PATIENT))

        assert shared[0].owner == first

    def test_a_file_of_another_patient_is_refused(self, fakes):
        media = fakes.upload().media

        with pytest.raises(DomainError, match="media_wrong_patient"):
            fakes.facade().attach(
                [media.id], MediaOwner(OwnerKind.DIAGNOSIS, OTHER_DIAGNOSIS, OTHER_PATIENT)
            )
        assert fakes.media.get(media.id).owner is None

    def test_someone_elses_unattached_file_is_not_found(self, fakes):
        media = fakes.upload().media

        with pytest.raises(NotFoundError):
            fakes.facade().attach(
                [media.id],
                MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT),
                by_user_id=OTHER_STUDENT_ACTOR.user_id,
            )

    def test_a_missing_file_is_not_found(self, fakes):
        with pytest.raises(NotFoundError):
            fakes.facade().attach([999], MediaOwner(OwnerKind.DIAGNOSIS, DIAGNOSIS, PATIENT))

    def test_get_media_keeps_the_order_and_refuses_a_missing_id(self, fakes):
        first, second = fakes.upload().media, fakes.upload().media

        assert [m.id for m in fakes.facade().get_media([second.id, first.id])] == [
            second.id,
            first.id,
        ]
        with pytest.raises(NotFoundError):
            fakes.facade().get_media([first.id, 999])
