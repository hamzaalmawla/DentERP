# T-EF23M1VRJ69ZS: P2.2f Local data on a shared phone: owner of drafts and uploads, clean up at logout

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.2

## Priority

P1

## Risk

High

## Assignee

Zainab19hm

## Requirements

ST-15, NFR-10

## Objective

Everything the app keeps on a phone belongs to the user who made it. An image is only ever shown to and sent as the user who picked it; logging out keeps their unsent work for them, warns first, and deletes the copies nothing needs any more. Before this task `upload_queue` had no owner, so an image one user left waiting was sent with the token of the next user who logged in, and logout left all patient data in the local database.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS](../../docs/SRS.md): ST-15, NFR-05, NFR-06, NFR-10
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Decisions](../../docs/decisions.md): 2026-12-22, "The diagnosis draft on the phone (P2.4e)"

## In scope

Decided by the user on 2026-12-22: **unsent work is kept for the user who made it**, and sent when that person logs in again. It is not deleted at logout. The rest follows from that:

1. **Owner.** `upload_queue.user_id` and `diagnosis_drafts.student_id` (schema version 2). The user is the `user_id` claim of the access token, so it is known offline too.
2. **Sending.** The queue lists, and the sender sends, only the logged-in user's images. The user is checked again for each image, and the request itself is bound to that user: when somebody else's token (or none) would go out with it, also on the replay after a token refresh, it is not sent and the image waits for its own user. A token refresh that ends after a logout or a change of user no longer replaces the new user's tokens.
3. **Unsent** means: an image that is not released, or a diagnosis draft that is needed.
   - An image is *released* when the record it belongs to (step, diagnosis, round, ticket, fault report) was submitted with it, or when its user took it off. Until then it counts as unsent, even when it has uploaded: its media id lives only in the queue.
   - A draft is *needed* while the server does not have its answers, while the student has not read that they were replaced, or while a supervisor is chosen but the diagnosis is not submitted (only the phone knows that choice).
4. **Logout** (profile, `LogoutTile`, change password): with something unsent it warns, says it is kept on this phone for them, and can be cancelled. With nothing unsent it stays as it was. After a logout, forced or not, released images and drafts nobody needs are deleted, whoever's they are; everything unsent stays.
5. **Logging in again** sends what waits: the images and the drafts.
6. **Rows of schema version 1.** A draft takes its student from its payload; one that cannot be read keeps no owner. A queue row has no owner to take, and none is guessed: it stays in the table with its file, and is never sent, shown, counted or deleted.

## Out of scope

- Encrypting the database and the image files: T-18Z2GJXY94CXM (P2.2g). Until then what is kept stays readable to somebody who can read the phone's storage.
- Removing drafts and images nobody can open any more: to be confirmed. They are left, and nothing is deleted on a timer.
- Images of a round, ticket or fault report that was left unfinished (its form is not stored), and the copies the image picker leaves in the app's cache: T-305SZFVHV3Q8S (P2.2h).

## Dependencies

- T-DEKN1XH2PSDPH (P2.4e Diagnosis offline draft)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/app.dart`
- `mobile/lib/main.dart`
- `mobile/lib/core/api/`
- `mobile/lib/core/db/`
- `mobile/lib/core/local_work/`
- `mobile/lib/core/router/placeholder_tab.dart`
- `mobile/lib/core/uploads/`
- `mobile/lib/features/auth/password/view/change_password_view.dart`
- `mobile/lib/features/auth/session/`
- `mobile/lib/features/maintenance/rounds/model/round_photos.dart`
- `mobile/lib/features/maintenance/rounds/viewmodel/maintenance_round_view_model.dart`
- `mobile/lib/features/maintenance/tickets/model/ticket_photos.dart`
- `mobile/lib/features/maintenance/tickets/viewmodel/ticket_detail_view_model.dart`
- `mobile/lib/features/profile/view/profile_view.dart`
- `mobile/lib/features/profile/viewmodel/profile_view_model.dart`
- `mobile/lib/features/student/cases/model/step_photos.dart`
- `mobile/lib/features/student/cases/viewmodel/step_submit_view_model.dart`
- `mobile/lib/features/student/diagnosis/model/`
- `mobile/lib/features/student/diagnosis/viewmodel/`
- `mobile/lib/features/supervisor/report_fault/model/fault_photos.dart`
- `mobile/lib/features/supervisor/report_fault/viewmodel/report_fault_view_model.dart`
- `mobile/l10n/auth/session/`
- `mobile/test/core/`
- `mobile/test/features/auth/`
- `mobile/test/features/maintenance/rounds/`
- `mobile/test/features/maintenance/tickets/`
- `mobile/test/features/profile/`
- `mobile/test/features/student/cases/`
- `mobile/test/features/student/diagnosis/`
- `mobile/test/features/supervisor/report_fault/`
- `docs/decisions.md`
- `tasks/phase-02-mobile/T-18Z2GJXY94CXM.md`
- `tasks/phase-02-mobile/T-305SZFVHV3Q8S.md`

## Implementation steps

1. Migration test on a version 1 database file, then schema version 2: `upload_queue.user_id` (nullable), `upload_queue.released`, `diagnosis_drafts.student_id` (nullable, filled from the payload), in one transaction.
2. The logged-in user's id moves from the diagnosis feature to `core/api/`; the API client can bind an upload to a user; the token refresh leaves another user's tokens alone.
3. The queue and the sender know the user; `release(mediaIds)` on the queue and on each feature's photos port; each feature calls it once its record is submitted.
4. `core/local_work/`: a port (`hasUnsent`, `deleteFinished`, `resume`) that the upload queue and the diagnosis drafts implement. `app.dart` plugs both in, so the auth feature imports neither.
5. The session controller asks it before a logout, cleans up after every logout and resumes after every login; one logout dialog for the three places.
6. Strings in Arabic and English.

## Required tests

- The migration keeps the drafts and the queue of version 1, gives the drafts their student, and leaves the queue rows without an owner; the migrated schema is the schema of a new database; version 1 images are neither sent nor shown nor deleted.
- User B logs in on user A's phone: none of A's images is sent or shown and none of A's drafts is shown; A logs in again and both go on.
- A change of user in the middle of a run, between two images, during a token refresh and before a replay: nothing of A leaves with B's token, and B's tokens stay.
- Logout with something unsent warns, can be cancelled, and keeps it; with nothing unsent it is as before (all three places).
- A forced logout keeps unsent work.
- An uploaded image whose record is not submitted survives a logout and can still be submitted; after the submission it is deleted at the next logout. For each feature that uses the queue.
- A draft the server has is deleted at logout; one it does not have, one replaced and not read, and one with a chosen supervisor are kept.

## Acceptance criteria

- Every case in Required tests passes, and so does the full `flutter test`; `flutter analyze` is clean
- No feature imports another feature that it did not import before
- The strings exist in Arabic and English

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core test/features/auth test/features/profile test/features/student/diagnosis test/features/student/cases test/features/maintenance test/features/supervisor/report_fault`
- `cd mobile && flutter test`

## Evidence

Structured evidence: `tri/evidence/T-EF23M1VRJ69ZS-20261222.md`. All four checks ran on commit `e6d1e1a` (the final code), all exit 0. Flutter 3.50.2.

- `l10n`: `merge_arb` and `gen-l10n`.
- `analyze`: `flutter analyze`, no issues found.
- `test-changed-areas`: this task's test check, 575 passed.
- `test-full`: the full `flutter test`, 1469 passed.

Required tests:
- Migration from a version 1 database: `test/core/db/migration_test.dart`.
- User B on user A's phone, and A back again: `test/core/local_work/shared_phone_test.dart`, with the real session, token refresh, queue, sender and draft store, and a fake server; also after the app was closed.
- A change of user in the middle of a run, during a token refresh and before a replay: the "two users share" groups in `test/core/api/` and `test/core/uploads/`.
- The logout warning in all three places, cancelled and confirmed, and the usual question with nothing unsent: `test/features/auth/logout_warning_test.dart` (Arabic, right to left; English on a small phone with large text).
- A forced logout, and an uploaded image whose record is not submitted: `shared_phone_test.dart`. The release after the submission is tested in the view model tests of the step, diagnosis, round, ticket and fault report.
- Which drafts a logout deletes and keeps: the group "logout" in `diagnosis_draft_test.dart`.

To know:
- The local database is now schema version 2 (`upload_queue.user_id`, `upload_queue.released`, `diagnosis_drafts.student_id`). No facade or API changed.
- Images queued by version 1 have no owner. They are never sent, shown, counted or deleted.
- Photos of a round, repair or fault report left unfinished stay in the queue, so every logout warns about them: T-305SZFVHV3Q8S (P2.2h).
- What is kept is not encrypted: T-18Z2GJXY94CXM (P2.2g).
- When the phone cannot read its local database, logout does not warn. Nothing is deleted then either.

To be confirmed: whether work whose user never logs in again on that phone is ever removed.

Not done: the Arabic RTL screenshot on an emulator, and a run against a live server. There is no emulator on this machine; both are left to the developer.
