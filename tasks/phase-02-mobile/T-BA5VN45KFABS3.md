# T-BA5VN45KFABS3: P2.8a Clinic today: chair grid, attendance and move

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

Medium

## Assignee

Zainab19hm

## Requirements

SV-11; US-21

## Objective

A supervisor sees the chair × session grid of a clinic and date with student names, out-of-service chairs disabled, marks attendance in bulk and moves a student to another chair for a session.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/clinic_today/`

## Out of scope

- Distribution planning (dashboard)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/clinic_today/`
- `mobile/test/features/supervisor/clinic_today/`
- `mobile/l10n/supervisor/clinic_today/`

## Implementation steps

1. Grid, bulk attendance, move

## Required tests

- Shows the saved distribution
- Out-of-service chairs disabled
- Bulk attendance sends one request
- test_us21_*

## Acceptance criteria

- US-21 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/clinic_today`

## Evidence

Structured evidence: `tri/evidence/T-BA5VN45KFABS3-20261214.md`. Latest runs: `l10n` exit 0, `analyze` exit 0, `clinic-today-tests` exit 0, `full-flutter-test` exit 0. The first `analyze` runs failed on one `prefer_const_constructors` info in the new repository test; it was fixed and the rerun found no issues.

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/supervisor/clinic_today/clinic_today_{ar,en}.arb` fragments (32 strings each) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `clinic-today-tests`: `flutter test test/features/supervisor/clinic_today`, 40 tests passed: repository (GET `clinics/`; GET `clinics/{id}/today/?date=`; POST `attendance/` with every mark in one body; POST `assignments/{id}/move/` with `chair_id`; a refusal thrown as `ApiError`), grid model (sessions by start time, chairs by number; cells by session and chair; move targets block out-of-service, taken and full chairs; saved attendance applied; day tense: attendance on the day or after, moves on the day or before; labs left out of the clinics), ViewModels (**test_us21_loads_the_saved_distribution_of_the_clinic_and_day**; marks are a draft and marking the saved value clears it; **test_us21_bulk_attendance_sends_one_request**; no change sends nothing and a second save while one runs sends nothing; a refused save keeps the marks; **test_us21_attendance_on_a_future_day_is_disabled**; **test_us21_move_a_student_to_another_chair_for_the_session** (reloads and keeps unsaved marks); **test_us21_out_of_service_and_blocked_chairs_are_not_sent**; no move on a past day; `chair_taken` reloads, other failures do not; a clinic outside my scope is `not_found`), views (**test_us21_shows_the_saved_distribution_in_arabic_rtl**; **test_us21_out_of_service_chairs_are_disabled** (chair labelled, disabled in the move sheet with the course that holds the other chair); **test_us21_bulk_attendance_sends_one_request** ("All present" then one absent, one request with three marks); **test_us21_move_a_student_for_one_session**; refused move message; future day disables attendance, past day disables moves; several clinics choose one; not found with retry; empty day; English LTR).
- `full-flutter-test`: the full `flutter test` (877 tests) passed. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- US-21 criteria on the phone: each student of each session is marked present or absent and sent in one request; the daily clinic report (F8) reads the same attendance on the server (out of scope here).
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until the tab is routed (follow-up T-D0KE497J09TNR, P2.8d), and there is no emulator on this machine, so the Arabic screenshot is left for the developer.

What was built: `features/supervisor/clinic_today/` with `ClinicTodayRepository` (on the API client), `ClinicGrid` (with `DayTense`, `MoveTarget`), `ClinicTodayViewModel` (clinic and date), `ClinicDayViewModel` (family on clinic and date: draft marks, "All present" per session, one save request, move), `ClinicTodayView`, `ClinicDayPanel` and the move sheet. No new package; no facade, API or shared file changed.

Notes:
- To be confirmed: the app has no endpoint listing the clinics a supervisor supervises, so the clinic chips list every diagnosis and treatment clinic; a clinic the supervisor does not supervise answers `not_found` (shown as the localized message with a retry). Same gap as P2.7c; a "my clinics" endpoint (backend task) would let the app offer only those.
- "Today" is the phone's date; the server's default is Damascus time. Attendance on a future day and moves on a past day are disabled in the app and refused by the server (`attendance_in_future`, `day_in_past`).
- A student on an out-of-service chair stays in the grid so the supervisor can move them (BR-12); out-of-service chairs are never offered as a move target.
- Follow-up (outside this task's Expected files): T-D0KE497J09TNR (P2.8d) routes the Clinic today tab in `supervisor_routes.dart`; it runs after P2.7f (T-63D1WX60EQT9D, itself after P2.7e T-16KFERYZ1YRVC) because all edit that file.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.8a Clinic today done.
- docs/decisions.md: nothing to record.
