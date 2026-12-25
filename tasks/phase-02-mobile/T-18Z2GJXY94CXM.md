# T-18Z2GJXY94CXM: P2.2g Encrypt the local database and the waiting images

## Status

In Progress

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

hamzaalmawla

## Requirements

NFR-05, NFR-06, NFR-10

## Objective

What the native app keeps on a phone cannot be read without the app: the local database and the image files that wait to be uploaded are encrypted, with a key in the platform's secure storage. Since T-EF23M1VRJ69ZS unsent work is kept at logout for the user who made it, so a shared phone holds patient data for longer, in plain form.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Decisions](../../docs/decisions.md): 2026-12-22, "Local data on a shared phone (P2.2f)"
- `mobile/lib/core/db/app_database.dart` (`AppDatabase.native`, file `spu_dental`)
- `mobile/lib/core/uploads/upload_queue.dart` (images in `uploads/` under the app support folder)
- `mobile/lib/features/auth/session/model/secure_session_store.dart` (secure storage in use)

## In scope

- An ADR in `tri/adr/` first: how the database is encrypted, what it adds to `pubspec.yaml`, and whether one key serves the phone or each user has one. To check in it: `sqlite3` 3.x (already in `pubspec.lock` through drift) can be built with SQLite3 Multiple Ciphers; `sqlcipher_flutter_libs` is at end of life
- The key: random, made at the first start, kept in secure storage, never logged
- Moving an existing plain database to the encrypted one without losing a draft or a queue row, and deleting the plain file and its `-wal` and `-shm` files afterwards
- The waiting image files: encrypted on disk, or stored in the encrypted database; the sender reads them from there
- A key that is lost or refused (secure storage cleared, a backup restored on another phone): the app starts, says that the unsent work cannot be read, and never crashes in a loop
- Keeping the database and the images out of phone backups

## Out of scope

- Who owns the data and what logout keeps: T-EF23M1VRJ69ZS
- The iPhone PWA: what a browser keeps is decided in T-D71A9AC81HQ76
- The copies the image picker leaves in the app's cache: T-305SZFVHV3Q8S

## Dependencies

- T-EF23M1VRJ69ZS (P2.2f Local data on a shared phone)

## Blocking decisions

The build option, in ADR-0XENQ4JJ1SRD7: the other developer reviews it before the merge (AGENTS.md, section 3). The code is built on it in the same branch (TEAM.md, section 4).

## Applicable ADRs

ADR-0XENQ4JJ1SRD7 (Proposed)

## Expected files

- `tri/adr/`
- `mobile/pubspec.yaml`
- `mobile/pubspec.lock`
- `mobile/lib/core/`
- `mobile/lib/app.dart`
- `mobile/l10n/core/`
- `mobile/android/app/src/main/`
- `mobile/test/`

## Implementation steps

1. ADR, reviewed
2. Test on a plain database of the current schema version, then the move to the encrypted one
3. The image files
4. The lost key
5. Start time on a mid-range phone (NFR-01)

## Required tests

- A plain database with drafts and queue rows opens encrypted with all of them, and the plain file is gone; stopping half way loses nothing
- The database file and an image file do not contain a known patient name or the JPEG header
- With a wrong or missing key the app starts and says so
- An image queued before the change is still sent, with the same idempotency key

## Acceptance criteria

- Every case in Required tests passes; `flutter analyze` is clean; the app still builds for Android
- The ADR is accepted

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core`

## Evidence

**Not done yet:** the other developer reviews ADR-0XENQ4JJ1SRD7 and the code. Then set the ADR to Accepted, run `tri.mjs done T-18Z2GJXY94CXM` and merge.

Structured evidence: `tri/evidence/T-18Z2GJXY94CXM-20261225.md`: `mobile-analyze`, `mobile-test-core`, `mobile-test` (the full `flutter test`).

Required tests, in `mobile/test/core/db/encrypted_database_test.dart` unless named:

- A plain database opens encrypted with every row, and the plain file is gone; a stop at three different points loses nothing; the write-ahead log is moved too
- No file holds a known patient name, the JPEG header or the SQLite header
- A key that is gone, wrong or damaged: the app starts empty and says so once (`app_test.dart`); secure storage that does not answer changes nothing
- An image queued before the change keeps its idempotency key; one still in a file is sent with it (`upload_sender_test.dart`)

By hand, without a record, on an Android 36 emulator with made-up data: the app of `main` left a draft and a waiting image, and this version was installed over it. Both were there, and no file of the app held readable data. After the key was deleted, the app started empty and reported the lost data. In a release build the database opened in about 0.2 seconds, after about 0.5 seconds for secure storage, which the login reads too.

Not checked: the start time on a real mid-range phone (NFR-01), iOS, a real backup or a transfer to a new phone.

To know: a plain database that is itself damaged is set aside in plain form, not deleted.
