# T-1XF7P2AS6RRZ8: P2.9b Maintenance round screen

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.9

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

MT-03, MT-04; US-18

## Objective

A technician picks a clinic and morning / afternoon, sees one row per chair with the checklist, marks the whole round OK in one tap or records faults with a note and optional photo, and submits once; a 20-chair all-OK round takes under a minute.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/maintenance/rounds/`

## Out of scope

- Reminders (deferred)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-FW8GN2CTJ7ACP (P2.3b Upload queue for photos and X-rays)
- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/rounds/`
- `mobile/test/features/maintenance/rounds/`
- `mobile/l10n/maintenance/rounds/`

## Implementation steps

1. Round screen
2. Submit

## Required tests

- All OK marks every chair in one tap and sends one request
- A fault row needs a note
- Already-submitted round shows its message
- test_us18_*

## Acceptance criteria

- US-18 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance/rounds`

## Evidence

Structured evidence: `tri/evidence/T-1XF7P2AS6RRZ8-20261214.md`. Latest runs: `l10n` exit 0, `analyze` exit 0, `test-rounds` exit 0, `test-all` exit 0.

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/maintenance/rounds/rounds_{ar,en}.arb` fragments (44 strings each, Arabic plurals included) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found (an unused test import found by the first run was removed).
- `test-rounds`: `flutter test test/features/maintenance/rounds`, 52 tests passed: model (diagnosis and treatment clinics by number, labs left out; chairs by number, out of service ones too; a fault needs a category and a note, its photo must be uploaded; a fault becomes a `FailedCheckRequest` with the trimmed note and media ids; a chair is unchecked, OK or faulty; round problems; an all-OK round sends `failed: []`; morning or afternoon from `round_afternoon_start`, noon when not set; round window), repository (GET `clinics/?with=chair_status`; POST `rounds/` with clinic, kind and failed checks in one request; `round_exists` 409 thrown as `ApiError`), ViewModel (loading, single clinic chosen at once, load and lookups failures, refresh; **test_us18_all_ok_marks_every_chair_in_one_tap_and_sends_one_request**; **test_us18_twenty_chairs_all_ok_in_one_tap**; "All OK" keeps a faulty chair faulty; toggle OK; unchecked chairs and no clinic stop the round; changing the clinic clears the marks, changing the kind keeps them; **test_us18_a_fault_row_needs_a_note** (empty and blank notes send nothing); a fault needs its category; each failed item is its own fault, tapping again takes it off; empty checklist gives one fault per chair with no item; photo queued under the round's owner with `noPatientId`, waiting and failed photos stop the round, retry, sent with its media id once uploaded; the photo goes with its own fault; removing the photo or the fault drops it; a fault taken off while the picker is open drops its photo; cancel, camera refused, too large; a new round queues under a new owner; **test_us18_a_second_round_shows_the_already_submitted_message** (nothing more sent, the afternoon round still possible); a sent round stays done after a reload; another refusal keeps the marks; a second tap while sending does nothing), views (Arabic RTL and English LTR; clinics, morning round and its time, chairs with their checklist items; **All OK marks every chair in one tap and submits one request**, then the done card; **a fault row needs a note** ("Write what is wrong with the chair." and nothing sent), waiting photo blocks, then category, note and photo sent; unchecked chairs named; **already-submitted message** on `round_exists` and the afternoon round still open; another refusal shows its message and keeps the marks; changing the clinic of a marked round asks first; empty checklist; load failure with retry; no clinic).
- `test-all`: the full `flutter test` (1063 tests) passed. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- US-18: "All OK" marks every chair in one tap and "Submit round" sends one POST `rounds/` with `failed: []`, so 20 chairs take two taps (tested with 20 chairs); one round per clinic, kind and day: the API's `round_exists` shows "already submitted" and nothing more is sent for that round; a fault requires a note (and a category, as the API asks).
- MT-03: clinic and morning / afternoon (chosen from the round times in the lookups), one card per chair with the checklist items; tapping a failed item records a fault with its kind, a required note and an optional photo through the upload queue (no patient, `noPatientId`); the round is sent once every chair is OK or faulty.
- MT-04: each failed check is sent with its chair, checklist item and category; the API opens the ticket, and the screen says how many tickets were opened.
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until it is routed (follow-up T-8AV0GD4EKZRE3, P2.9e), and there is no emulator on this machine, so the Arabic screenshot is left for the developer.

What was built: `features/maintenance/rounds/` with `MaintenanceRoundRepository` (on the API client), `RoundPhotos` (on the upload queue, copied from the report-fault pattern), the model (`RoundDraft`, `RoundFault`, `ChairMark`, `RoundProblem`, `FaultProblem`, `roundClinics`, `roundChairs`, `roundKindAt`, `roundWindow`), `MaintenanceRoundViewModel` and `MaintenanceRoundView`. Only the task's Expected files changed, plus the follow-up task file. No new package; no API, facade or shared file changed.

Notes:
- To be confirmed: with no round times in the lookups, the afternoon round is preselected from 12:00 (`defaultAfternoonStartMinutes`); one photo per fault (`maxRoundFaultPhotos`).
- "All OK" marks every chair without a recorded fault; a chair with a fault stays faulty. A chair must be marked OK or faulty before the round can be sent (the API counts any chair not in `failed` as OK, so this makes the technician look at each chair).
- No API lists today's rounds, so a round already submitted from another phone is known only when the API answers `round_exists`; this phone remembers the rounds it sent or was told about while the screen is open.
- Follow-up (outside this task's Expected files): T-8AV0GD4EKZRE3 (P2.9e) opens the round screen from `maintenance_routes.dart`; P2.4d, P2.9d and the P2.9c routing task edit the same file, so they run one after the other.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.9b Maintenance round screen done.
- docs/decisions.md: nothing to record.
