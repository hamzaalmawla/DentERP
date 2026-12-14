# T-63D1WX60EQT9D: P2.7f Route the patient transfer screens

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

The supervisor home has a "Transfer patient" tile. It opens the patient search (`TransferPatientsView`, P2.7c) at `/supervisor/approvals/transfer`; a patient opens the transfer form (`PatientTransferView`) at `/supervisor/approvals/transfer/:patientId`; once the transfer is done the supervisor is back on the patient search. All inside the Approvals tab.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (how `approvals/queue` and `approvals/diagnoses/:id` are routed)
- `mobile/lib/features/supervisor/transfer/view/` (`TransferPatientsView(onOpenPatient)`, `PatientTransferView(patientId, onChooseStudent, onFinished)`, T-11D8XZTHNZPMW)

## In scope

- A "Transfer patient" tile on `SupervisorHomeView`, shown only when a new optional `onOpenTransfer` callback is set (new string in `mobile/l10n/supervisor/home/`, Arabic and English)
- A `transfer` sub-route building `TransferPatientsView(onOpenPatient: ...)` and a `transfer/:patientId` sub-route building `PatientTransferView(patientId, onFinished: back to the patient search)`; `onChooseStudent` keeps its default
- Path helpers; a non-numeric patient id goes back to the Approvals tab

Decided 2026-12-14: the entry is a tile on the supervisor home (transfers are rare; the Clinic today bar holds the chair actions).

All the routing tasks edit `supervisor_routes.dart` and run one after another: P2.6f → P2.7d → P2.7e → P2.7f → P2.8d → P2.8e → P2.8f (decided 2026-12-14).

## Out of scope

- The transfer screens themselves (T-11D8XZTHNZPMW)
- The case finder screen
- The current student's name on the transfer form (new task "Patient and student names on referral cards and the transfer screen")

## Dependencies

- T-11D8XZTHNZPMW
- T-16KFERYZ1YRVC (also edits `supervisor_routes.dart`; run one after the other)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`
- `mobile/lib/features/supervisor/home/view/supervisor_home_view.dart`
- `mobile/test/features/supervisor/home/supervisor_home_view_test.dart`
- `mobile/l10n/supervisor/home/home_ar.arb`
- `mobile/l10n/supervisor/home/home_en.arb`

## Implementation steps

1. Home view test for the tile, router tests
2. `onOpenTransfer` and the tile on the home; the strings
3. The two sub-routes and path helpers

## Required tests

- The home shows "Transfer patient" when `onOpenTransfer` is set, and not without it
- The tile opens `/supervisor/approvals/transfer`, inside the tab shell
- A patient in the search opens `/supervisor/approvals/transfer/:patientId`
- Finishing a transfer returns to the patient search
- A non-numeric patient id goes back to the Approvals tab

## Acceptance criteria

- Transfer patient is reachable from the supervisor home in the running app
- The new string exists in Arabic and English
- Every case in Required tests passes in `flutter test test/features/supervisor`; `flutter analyze` is clean
- Arabic RTL emulator screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

Structured evidence: `tri/evidence/T-63D1WX60EQT9D-20261214.md`. Latest runs: `analyze` exit 0, `supervisor-tests` exit 0.

- `analyze`: `flutter analyze` on the whole app, no issues found. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- `supervisor-tests`: `flutter test test/features/supervisor`, 411 tests passed.
  - Home view tests (group "transfer patient (P2.7f)" in `supervisor_home_view_test.dart`): "Transfer patient" shows when `onOpenTransfer` is set and calls it (**test_sv09_transfer_patient_shows_when_it_can_open**); no tile without it; the tile stays under the empty state when nothing waits; the English string.
  - Router tests: the tile opens `/supervisor/approvals/transfer` inside the tab shell (**test_sv09_transfer_tile_opens_the_patient_search**); a patient opens `/supervisor/approvals/transfer/52` (**test_us17_a_patient_opens_the_transfer_form**); a full transfer (clinic, the default student list pushed on the same navigator, reason, confirmation) then "Done" returns to the patient search (**test_us17_finishing_a_transfer_returns_to_the_search**); a non-numeric patient id goes back to the Approvals tab; the path helpers.
- SV-09, US-17: Transfer patient is reachable from the supervisor home inside the Approvals tab.
- Strings: `supervisorHomeTransferPatient` in `l10n/supervisor/home/` (Arabic "نقل مريض", English "Transfer patient").
- Arabic RTL screenshot: no emulator on this machine, left for the developer.

What changed: `SupervisorHomeView` gets the optional `onOpenTransfer` and the "Transfer patient" tile (last in the list, and under the empty state); `SupervisorRoutes` gets the `transfer` and `transfer/:patientId` sub-routes of the Approvals tab (`onFinished` pops back to the search; `onChooseStudent` keeps its default), the path helpers `transferPatients()` and `patientTransfer(id)`, and sets `onOpenTransfer`. Only the task's Expected files changed.

- README "Running everything": nothing new. docs/decisions.md: nothing to record.
