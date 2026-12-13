# T-11D8XZTHNZPMW: P2.7c Patient transfer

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

Low

## Assignee

Zainab19hm

## Requirements

SV-09; US-17

## Objective

A supervisor transfers a patient to another student with a reason; the diagnosis in progress moves with the patient.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/transfer/`

## Out of scope

- Transfer of an approved diagnosis (stays with its writer)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/transfer/`
- `mobile/test/features/supervisor/transfer/`
- `mobile/l10n/supervisor/transfer/`

## Implementation steps

1. Repository, ViewModel, view

## Required tests

- Reason required
- test_us17_*

## Acceptance criteria

- US-17 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/transfer`

## Evidence

Structured evidence: `tri/evidence/T-11D8XZTHNZPMW-20261213.md`. `gen-l10n` exit 0, `analyze` exit 0, `transfer-tests` exit 0, `full-flutter-test` exit 0, each on the first recorded run.

- `gen-l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/supervisor/transfer/transfer_{ar,en}.arb` fragments (30 strings each, Arabic plurals for the open cases) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `transfer-tests`: `flutter test test/features/supervisor/transfer`, 36 tests passed: repository (GET `patients/?search=` first page, `patients/{id}/` with the active assignments, `clinics/`, `clinics/{id}/seatable-students/?q=` keeping only clinic-course students; POST `patients/{id}/transfer/` with `to_student_id` and `reason`, `from_student_id` only when given; `student_not_in_scope` thrown as `ApiError`), form model (current students grouped with their diagnosis and open cases; lab clinics left out, clinics by number; one student gives the patient up without a choice), ViewModel (**test_us17_reason_required_sends_nothing**: blank and whitespace reasons refused before the server; a reason over 500 characters refused; **test_us17_transfer_sends_one_request_with_the_new_student_and_reason**: reason tidied, the transfer, its date and moved cases kept; new student required and not the old one; **test_us17_several_students_need_the_old_one_chosen_and_send_it**; a second submit while one runs sends nothing; a refused transfer keeps the choices; `from_student_required` / `no_active_assignment` reload the patient and keep the clinic; a patient no student has cannot be transferred; patient search and student search ViewModels), views (Arabic RTL form with the current student, what moves, clinic chips without labs, button disabled until ready; **reason required shows its message under the field and sends nothing**; confirm dialog naming patient, old and new student, then the done panel with the moved cases; cancel sends nothing; API errors through `localizedMessage`; several students ask which one gives the patient up; English LTR; the student list disables the current student; patient search lists, searches and opens; empty state).
- `full-flutter-test`: the full `flutter test` (837 tests) passed. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- US-17 criteria on the phone: the open cases and the diagnosis in progress move with the patient (the server does it, and the screen says so and shows the moved cases); completed steps stay credited to the old student and an approved diagnosis stays with its writer (server, BR-09; out of scope here); the reason is required and the date the server recorded is shown.
- Arabic RTL is checked by widget tests only: the screens are not reachable in the app until they are routed (follow-up T-63D1WX60EQT9D, P2.7f), and there is no emulator on this machine, so the Arabic screenshot is left for the developer.

What was built: `features/supervisor/transfer/` with `TransferRepository` (on the API client), `PatientTransferForm` and `CurrentStudent`, `PatientTransferViewModel` (family on the patient), `TransferPatientsViewModel`, `TransferStudentsViewModel` (family on the clinic), `TransferPatientsView`, `PatientTransferView` and `TransferStudentPickerView`. No new package; no facade, API or shared file changed.

Notes:
- To be confirmed: the app has no endpoint listing the clinics a supervisor supervises, so the clinic chips list every diagnosis and treatment clinic; a clinic the supervisor does not supervise answers `not_found` (shown as the localized message). A "my clinics" endpoint (backend task) would let the app offer only those.
- Assignments carry only `student_id`, so a current student is named from the chosen clinic's student list, else "Student no. {id}".
- Follow-up (outside this task's Expected files): T-63D1WX60EQT9D (P2.7f) routes the transfer screens in `supervisor_routes.dart` and adds the entry (where it lives is to be confirmed).
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.7c Patient transfer done.
- docs/decisions.md: nothing to record.
