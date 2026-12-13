# T-6CPGRQZTA2M5B: P2.7a Diagnosis queue and assign

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.7

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-03; US-10

## Objective

A supervisor sees the patients waiting in their diagnosis clinics and assigns one to an eligible student.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/queue/`

## Out of scope

- Registration (dashboard)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/queue/`
- `mobile/test/features/supervisor/queue/`
- `mobile/l10n/supervisor/queue/`

## Implementation steps

1. Repository, ViewModel, view

## Required tests

- Assign sends one request and refreshes
- test_us10_*

## Acceptance criteria

- US-10 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/queue`

## Evidence

Structured evidence: `tri/evidence/T-6CPGRQZTA2M5B-20261213.md`. `l10n` exit 0, `analyze` exit 0, `test` exit 0.

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/supervisor/queue/queue_{ar,en}.arb` fragments (18 strings each) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `test`: `flutter test test/features/supervisor/queue`, 26 tests passed: repository (GET `diagnosis-queue/` in server order, GET `clinics/`, GET `clinics/{id}/seatable-students/` keeping only `in_clinic_course` students, `q` sent trimmed and left out when blank, POST `diagnosis-queue/{id}/assign/` with `student_id`, `student_not_in_clinic` thrown as `ApiError`), model (only waiting entries; clinic options only for clinics with patients, by number; the filter keeps the server order; a stale filter falls back to all), ViewModels with an in-memory fake (**test_us10_assign_sends_one_request_and_refreshes**: a second tap while one runs sends nothing, then the queue loads again without the patient; the filter survives the refresh; a refused student keeps the queue and returns the error; `queue_entry_not_waiting` reloads the queue; load failure and refresh; eligible students list and search, failure and retry) and views (queue in Arabic RTL and English LTR, clinic filter, assign: choose a student, confirm, the patient leaves the queue and a confirmation shows; cancel sends nothing; a refused assignment shown localized; student search; empty queue; load failure with retry).
- Full `flutter test` (682 tests, including the directional-layout scan) also passed.
- Run with Flutter 3.50.2 / Dart 3.14.2 (`C:\dev\flutter-3.50.2\flutter`); the `flutter` on PATH on this machine is too old for the app.
- US-10 criteria: the queue shows the patients waiting in my diagnosis clinics (the server scopes `GET diagnosis-queue/`; the phone keeps only `waiting` entries and filters by clinic). After the assignment the patient appears in the student's "My patients" list: the server creates the diagnosis assignment (`AssignFromQueue`), and the student's list reads it.
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until it is routed (follow-up T-AF0ZBRZT4XRC3), so no emulator screenshot yet.

What was built: `features/supervisor/queue/` with `DiagnosisQueueRepository` (queue, clinics, eligible students, assign), `buildDiagnosisQueue` (the clinic filter runs on the phone over the one `GET diagnosis-queue/` list), `DiagnosisQueueViewModel` (select clinic, refresh, assign: one request at a time, then reload), `EligibleStudentsViewModel` (family on the clinic; search by name or university ID, only the latest answer shown), `DiagnosisQueueView` and `AssignStudentView`. The eligible students come from `GET clinics/{id}/seatable-students/` filtered to `in_clinic_course`, which is the same rule the server checks on assign (enrolled this term in a course run in the clinic); there is no diagnosis-queue specific endpoint for it, and no API change was needed.

Follow-ups (outside this task's Expected files):
- T-AF0ZBRZT4XRC3 (P2.7d): route the queue from the home's waiting row (`onOpenDiagnosisQueue`) on the Approvals tab.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.7a Diagnosis queue and assign done.
- docs/decisions.md: nothing to record.
