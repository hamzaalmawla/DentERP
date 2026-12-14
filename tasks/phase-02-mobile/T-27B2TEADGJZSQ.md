# T-27B2TEADGJZSQ: P2.9a Maintenance: clinics list and chair detail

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

MT-02, MT-07, MT-08

## Objective

A technician sees chairs in and out of service per clinic and open tickets by age, opens a chair's status and history of rounds and tickets, and sets it in or out of service with a reason.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/maintenance/chairs/`

## Out of scope

- Rounds and tickets screens

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/chairs/`
- `mobile/test/features/maintenance/chairs/`
- `mobile/l10n/maintenance/chairs/`

## Implementation steps

1. Clinics list, chair detail, status change

## Required tests

- Status change needs a reason

## Acceptance criteria

- MT-02, MT-07, MT-08 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance/chairs`

## Evidence

Structured evidence: `tri/evidence/T-27B2TEADGJZSQ-20261214.md`. Latest runs: `l10n` exit 0, `analyze` exit 0, `feature-tests` exit 0, `full-tests` exit 0.

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/maintenance/chairs/chairs_{ar,en}.arb` fragments (50 strings each, Arabic plurals included) cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `feature-tests`: `flutter test test/features/maintenance/chairs`, 44 tests passed: repository (GET `clinics/?with=chair_status` with the chairs and counts; GET `tickets/?unresolved=1`; GET `chairs/{id}/history/` with rounds, checks, tickets and their events; POST `chairs/{id}/status/` with `status` and `reason`; a refusal thrown as `ApiError`), model (diagnosis and treatment clinics by number, labs left out; counts in and out of service, from the chairs when the API gives none; open tickets per clinic and per chair, oldest first; open tickets by age; **test_mt07_a_status_change_needs_a_reason** (empty, blank, too long); tickets open first then newest; rounds newest first with their failed checks; an open blocking ticket keeps the chair out (MT-06); category and checklist item names from the lookups), ViewModels (clinics and tickets loaded together, a failure of either shown, refresh; chair history with names, and without them when the lookups fail; **test_mt07_status_change_needs_a_reason** (nothing sent); taking a chair out and putting it back with the reason trimmed, then the history and the clinics list loaded again; put back refused before sending while a blocking ticket is open; an API refusal keeps the status and reloads the history; one change at a time; load failure and retry), views (Arabic RTL and English LTR; tickets by age and per clinic counts, oldest open ticket; a clinic opens to its chairs by number with status and open tickets; a chair opens its detail; error with retry; no clinic; detail with status, tickets with their moves, repair note, rounds with "All OK" or the failed check; blocking ticket note and put back disabled; **status change needs a reason**: Save with no reason keeps the dialog open, shows "Write the reason." and sends nothing, then sends with the reason and shows the new status; cancel sends nothing; `chair_has_blocking_ticket` refusal message; load failure).
- `full-tests`: the full `flutter test` (1011 tests) passed. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- MT-02: the technician's Clinics screen lists the diagnosis and treatment clinics with their chairs in and out of service, the open tickets per clinic with the oldest one's age, and the open tickets of every clinic by age (today, 1–2 days, 3–6 days, a week or more).
- MT-07: chair detail sets the chair in or out of service with a required reason (at most 500 characters, as the API takes); the API's `chair_has_blocking_ticket` refusal is shown, and the button is disabled with a note while an open blocking ticket keeps the chair out (MT-06).
- MT-08: chair detail shows the chair's tickets (category, status, description, opened date and age, repair note, every move with its note) and its rounds (kind, day, "All OK" or each failed check with its checklist item and note).
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until it is routed (follow-up T-1296ZN6KPWKT2, P2.9d), and there is no emulator on this machine, so the Arabic screenshot is left for the developer.

What was built: `features/maintenance/chairs/` with `MaintenanceChairsRepository` (on the API client), the model (`ClinicOverview`, `clinicOverviews`, `TicketAge`, `ticketsByAge`, `chairReasonProblem`, `nextChairStatus`, `ChairDetail`), `MaintenanceClinicsViewModel`, `ChairDetailViewModel` (family on the chair id), `MaintenanceClinicsView` and `ChairDetailView` (pushed with `Navigator.push`). Only the task's Expected files changed, plus the follow-up task file. No new package; no API, facade or shared file changed.

Notes:
- To be confirmed: the age groups of "open tickets by age" (today, 1–2 days, 3–6 days, a week or more); `TicketAge.of` changes them.
- GET `chairs/{id}/history/` has no status reason or "since"; chair detail shows the status only. The reason given is shown in the confirmation message and kept by the API (`status_reason` on POST `chairs/{id}/status/`). An API change to add them would be its own task.
- The history gives only user ids (`by_id`, `opened_by_id`), so who did a round or a move is not shown.
- Follow-up (outside this task's Expected files): T-1296ZN6KPWKT2 (P2.9d) routes the Clinics tab in `maintenance_routes.dart`; P2.4d and the routing tasks of P2.9b/P2.9c edit the same file, so they run one after the other.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.9a Maintenance clinics list and chair detail done.
- docs/decisions.md: nothing to record.
