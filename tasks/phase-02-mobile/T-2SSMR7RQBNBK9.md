# T-2SSMR7RQBNBK9: P2.8c Report a chair fault

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.8

## Priority

P1

## Risk

Low

## Assignee

Zainab19hm

## Requirements

SV-13

## Objective

A supervisor picks a chair, a category, a note and an optional photo, and the fault opens a ticket.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/report_fault/`

## Out of scope

- Ticket handling (maintenance)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-FW8GN2CTJ7ACP (P2.3b Upload queue for photos and X-rays)
- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/report_fault/`
- `mobile/test/features/supervisor/report_fault/`
- `mobile/l10n/supervisor/report_fault/`

## Implementation steps

1. Form, ViewModel, repository

## Required tests

- Note required
- Photo queued through the upload queue

## Acceptance criteria

- SV-13 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/report_fault`

## Evidence

Structured evidence: `tri/evidence/T-2SSMR7RQBNBK9-20261214.md`. Latest runs: `l10n` exit 0, `analyze` exit 0, `test-report-fault` exit 0, `test-uploads` exit 0, `test-all` exit 0. (An earlier `analyze` run failed on two `curly_braces_in_flow_control_structures` infos left by `dart format`; fixed and run again.)

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/supervisor/report_fault/report_fault_{ar,en}.arb` fragments (23 strings each) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `test-report-fault`: `flutter test test/features/supervisor/report_fault`, 36 tests passed: repository (GET `clinics/?with=chair_status` with the chairs; POST `tickets/` with `chair_id`, `category_id`, `description`, `media_ids`; a refusal thrown as `ApiError`), photo queue on the real drift upload queue (**test_sv13_photo_queued_through_the_upload_queue**: kind photo, no patient, uploaded through POST `media/` without `patient_id`, media id kept; cancelled picker queues nothing; removing a waiting photo), ViewModel (diagnosis and treatment clinics and the fault categories; one clinic chosen at once; load failures and retry; chairs of the chosen clinic by number, another clinic drops the chair; clinics, chairs and categories not offered are ignored; blocking category; **test_sv13_note_required** (empty or blank note not sent, every missing part named); sends once with the note trimmed; **test_sv13_photo_queued_and_shown_waiting**; a waiting photo holds the report and its media id is sent once uploaded; a failed photo holds it until retried or removed; a removed uploaded photo is not sent; one photo per report; camera refused and image too large; the form starts again in the same clinic with a new upload owner; one send at a time; an API refusal keeps the draft), views (Arabic RTL and English LTR; labs left out; out-of-service chairs labelled; blocking category warning; **note required** shown and nothing sent; send with nothing chosen marks chair, category and note; **photo queued, waiting to upload, then sent with the report** and the form cleared; failed photo retry and remove; camera refused message; API refusal message keeps the note; load error with retry; no clinic set up).
- `test-uploads`: `flutter test test/core/uploads`, 22 tests passed, with the new sender test (a fault photo is sent without `patient_id`).
- `test-all`: the full `flutter test` (967 tests) passed. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- SV-13 on the phone: a supervisor picks a chair, a fault category, writes a note (required) and may add one photo from the camera or the gallery; the photo goes through the upload queue and the report is sent once it has uploaded; sending opens a ticket (POST `tickets/`), and the message says when the fault took the chair out of service.
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until it is routed (follow-up T-CK2JRNPDWJ6V8, P2.8f), and there is no emulator on this machine, so the Arabic screenshot is left for the developer. The camera and gallery pickers are not checked on a device either (same as P2.3b).

What was built: `features/supervisor/report_fault/` with `ReportFaultRepository` (on the API client), `FaultPhotos` (port) and `QueuedFaultPhotos` (on `UploadService` and `UploadQueueRepository`), `FaultDraft` (problems: chair, category, note, photo waiting, photo failed; the POST body), `ReportFaultViewModel` and `ReportFaultView`. No new package; no API or facade changed.

Shared files changed outside Expected files (for the reviewer):
- `mobile/lib/core/uploads/upload_queue.dart`: a constant `noPatientId = 0` for images that belong to no patient.
- `mobile/lib/core/uploads/upload_sender.dart`: leaves `patient_id` out of POST `media/` for `noPatientId` (the API says it is "left out for fault photos"; before, every upload sent a `patient_id`, so a fault photo could not upload). P2.3b listed this as a follow-up ("schema version 2 that makes it nullable"); the sentinel avoids a drift migration. A later task can still make the column nullable.
- `mobile/test/core/uploads/upload_sender_test.dart`: the test for it.

Notes:
- To be confirmed: the app has no endpoint listing the clinics a supervisor supervises, so the clinic chips list every diagnosis and treatment clinic; a chair of a clinic the supervisor does not supervise answers `not_found`, shown as a message. Same gap as P2.7c, P2.8a and P2.8b.
- To be confirmed: one photo per report (SV-13 says "a photo"); `maxFaultPhotos` changes it.
- A photo picked for a report the supervisor leaves without sending stays in the upload queue and uploads, unattached (only its uploader can read it). Drafts are not kept across app restarts.
- `faultClinics` is a copy of the Chairs now helper, because features do not import each other.
- Follow-up (outside this task's Expected files): T-CK2JRNPDWJ6V8 (P2.8f) routes Report fault in `supervisor_routes.dart`; it runs after P2.8e (T-9DGQX9EQN3HSR) because all edit that file.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.8c Report fault done.
- docs/decisions.md: nothing to record.
