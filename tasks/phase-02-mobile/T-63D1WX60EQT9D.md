# T-63D1WX60EQT9D: P2.7f Route the patient transfer screens

## Status

In Progress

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

N/A
