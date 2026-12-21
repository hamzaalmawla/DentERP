# T-2R9GTG3AK6PVZ: P2.4a Student home

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.4

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

ST-02

## Objective

The student home shows today's clinic, chair and sessions, returned items to fix, items waiting for approval and the latest notifications.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/student/home/` built from /schedule/, /approvals/ style lists and /notifications/ (no endpoint of its own: KNOWN_GAPS ST-02)

## Out of scope

- The screens it links to

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)
- T-3KFAVBBA8KHHX (P2.3c Notifications list, unread badge and push routing)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/home/`
- `mobile/test/features/student/home/`
- `mobile/l10n/student/home/`

## Implementation steps

1. Repository combining the endpoints
2. ViewModel and view

## Required tests

- Loading, data, empty and error states
- Returned items listed first

## Acceptance criteria

- ST-02 is covered and removed from KNOWN_GAPS in the traceability notes

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/home`

## Evidence

Structured evidence: `tri/evidence/T-2R9GTG3AK6PVZ-20261221.md`. `l10n` exit 0, `analyze` exit 0 (no issues), `test` exit 0.

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/student/home/home_{ar,en}.arb` fragments (18 strings, Arabic and English) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `test`: `flutter test test/features/student/home`, 32 tests passed: repository (GET `schedule/`, `workcards/` then `workcards/{id}/` per card, `notifications/?page=1&page_size=20`, `diagnoses/{id}/`, `patients/{id}/`; API error), model (only today's sessions, in time order; returned and submitted steps of open cases only; returned and resubmitted diagnoses; returned items oldest first, steps and diagnoses together; diagnoses to check found from `diagnosis_returned` notifications, each once; latest five notifications and the unread count; patient names; empty), ViewModel with a fake repository (loading, data, empty, a diagnosis transferred away (`not_found`) left out, a patient that cannot be read leaves the item without a name, each failing call fails the home with its `ApiError`, retry) and view (Arabic RTL with today, returned with comments, waiting and notifications; **returned items listed first**; no clinic today; English LTR; each row calls its callback; loading; empty state; error with localized message and retry).
- Full `flutter test` (1140 tests, including the directional-layout scan and the no-direct-dio check) also passed. Run with Flutter 3.50.2 / Dart 3.14.2 (`C:\dev\flutter-3.50.2\flutter`; the `flutter` on PATH on this machine is older).
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until it is wired (P2.4d wiring, T-1AMHC4227AJ23), so no emulator screenshot yet.

What was built: `features/student/home/` with `StudentHomeRepository` (ST-02 has no endpoint of its own), `buildStudentHome` and `StudentHomeViewModel` (schedule, work cards and notifications at once; then the diagnoses named by "diagnosis returned" notifications; then the patients' names; no automatic retry, pull to refresh) and `StudentHomeView` (Returned to fix first, then Today, Waiting for approval, Latest notifications; each row takes an optional callback so the router decides where it goes).

Known limit, to be confirmed: a student has no endpoint that lists their own diagnoses (P1.14, T-0R1JXKXYPXQPB, adds the student read). Until then a returned diagnosis is found through its `diagnosis_returned` notification among the latest 20, and a diagnosis shows under Waiting only once it was returned and sent again; a first submission that was never returned is not listed. Steps are complete (read from the work cards). When P1.14 lands, the repository should read the student's diagnoses from it instead.

Follow-ups for integration (files outside this task's Expected files):
- Traceability: the acceptance criterion asks to remove ST-02 from `KNOWN_GAPS` in `backend/tests/test_release1_traceability.py`. That test scans backend tests only, so removing it now would make `test_every_release1_requirement_and_user_story_has_a_test` fail; SV-02 stays listed for the same reason. The integration should either move ST-02 (and SV-02) to `MOBILE_ONLY` with a note naming `mobile/test/features/student/home/` (and `supervisor/home/`), or leave them in `KNOWN_GAPS` with the reason updated to "covered by the mobile tests". Not changed here.
- Router: in `lib/features/student/student_routes.dart` the Home tab builds `StudentHomeView` with `onOpenDiagnosis` (diagnosis wizard / returned diagnosis, P2.4d), `onOpenCase` (case screen, P2.5b), `onOpenSchedule` (My schedule), `onOpenNotification` (`NotificationOpener`) and `onOpenNotifications` (Notifications tab). This is T-1AMHC4227AJ23.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.4a Student home done.
- docs/decisions.md: nothing to record.
