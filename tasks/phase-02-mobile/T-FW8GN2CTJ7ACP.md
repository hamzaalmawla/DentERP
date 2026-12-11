# T-FW8GN2CTJ7ACP: P2.3b Upload queue for photos and X-rays

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.3

## Priority

P0

## Risk

High

## Assignee

hamzaalmawla

## Requirements

ST-11, ST-14, NFR-10, NFR-14

## Objective

A picked photo or X-ray is compressed to at most 2 MB, kept in app storage, queued with an idempotency key, sent in the background with retry and back-off, deleted locally after upload, and screens can show 'waiting to upload' per item.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/core/uploads/`: picker wrapper (camera / gallery), compressor, queue on the drift table, background sender, per-item state stream; camera permission text in both languages

## Out of scope

- Which screen attaches the uploaded media (each feature)

## Dependencies

- T-0JXQJ2AFJH83V (P2.1b API client: dio, headers, token refresh, error-code mapping, environments)
- T-07A48986G1CEB (P2.1d Local database (drift) and connectivity watcher)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/core/uploads/`
- `mobile/test/core/uploads/`
- `mobile/l10n/core/uploads/`

## Implementation steps

1. Queue and sender
2. Picker and compressor

## Required tests

- Compresses to ≤ 2 MB
- Retries with back-off after a network error and reuses the same Idempotency-Key
- Deletes the local file after success
- Survives an app restart

## Acceptance criteria

- All tests above pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/uploads`

## Evidence

Structured evidence: `tri/evidence/T-FW8GN2CTJ7ACP-20261211.md` (11 Dec 2026, Flutter 3.50.2).

- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed; the `uploads` strings are in Arabic and English.
- `analyze` (`flutter analyze`): the first run reported one hint (`close_sinks` in the providers test). After the fix, the rerun reports no issues.
- `uploads-tests` (`flutter test test/core/uploads`): 21 tests passed:
  - compresses a 12 MB photo to 2 MB or less, stepping down in size and quality;
  - an image that cannot be made small enough is refused and not queued;
  - queued in app storage with a 128-bit idempotency key, one per item;
  - retries with back-off (10 s, 20 s… up to 30 min) after a network error or a 502, with the same Idempotency-Key;
  - deletes the local file after success and keeps the media id;
  - a 400 marks the item failed and keeps the file, and retry sends it again;
  - survives an app restart (a database file closed and reopened, an item cut off while "uploading" is sent at start);
  - one run at a time, in the order the items were picked;
  - the sender starts when listened to and skips the back-off when the connection comes back;
  - a cancelled picker queues nothing;
  - state texts and the camera permission text in both languages.
- `api-tests` (`flutter test test/core/api`): 25 tests passed. They include `postFile` and an upload replayed after a token refresh.
- `all-tests` (`flutter test`): 396 tests passed. The providers test once timed out in a full run, because it waited a fixed time; it now waits for the item's state, and five full runs in a row passed.

Notes for integration:
- Files outside Expected files, agreed with the developer:
  - `mobile/lib/core/api/api_client.dart`: `postFile` (multipart; dio stays inside `core/api`).
  - `mobile/lib/core/api/api_interceptors.dart`: the token refresh replays a copy of a multipart body; dio sends a form only once.
  - `mobile/lib/app.dart`: watches `uploadSenderProvider` once logged in, so the queue resumes after a restart.
  - `mobile/test/core/api/fake_adapter.dart`: reads the request body (closes the file).
  - `mobile/test/core/api/api_client_file_test.dart`.
- Not yet checked on a device:
  - `FlutterImageEncoder`: the tests drive the step-down strategy with a fake encoder, because flutter_image_compress runs only on a device.
  - `ImagePickerMediaPicker`.
  - Both need a check on the emulator when the first screen uses them (P2.4 or P2.5).
- Sending runs while the app is running: at start, when an item is queued, when the connection comes back and when a back-off ends. Sending while the app is closed would need a new package (WorkManager) and an ADR.
- Follow-ups to decide:
  - **iOS:** `Info.plist` has no `NSCameraUsageDescription` / `NSPhotoLibraryUsageDescription`. The app would close on iOS when the camera opens. Android needs neither.
  - **Fault photos:** `upload_queue.patient_id` is required, so fault photos (maintenance, no patient) need a schema version 2 that makes it nullable.
  - **Logout:** the queue is not tied to a user. Items left by one user would be sent with the next user's token after a logout.
- README: no change. No new command, service, port or variable.
