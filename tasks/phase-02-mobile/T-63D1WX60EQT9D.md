# T-63D1WX60EQT9D: P2.7f Route the patient transfer screens

## Status

Planned

## Specification status

Unrevised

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

N/A

## Requirements

SV-09; US-17

## Objective

A supervisor can open "Transfer patient" in the running app: find the patient, open the transfer form and come back once the patient has moved.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (how `approvals/queue` and `approvals/diagnoses/:id` are routed)
- `mobile/lib/features/supervisor/transfer/view/` (`TransferPatientsView(onOpenPatient)`, `PatientTransferView(patientId, onChooseStudent, onFinished)`, T-11D8XZTHNZPMW)

## In scope

- A `transfer` sub-route building `TransferPatientsView`, with `onOpenPatient` pushing a `transfer/:patientId` sub-route that builds `PatientTransferView`; `onFinished` goes back to the patient list; path helpers for both
- An entry to "Transfer patient" in the Supervisor interface; where it lives (an action on the supervisor home, the approvals app bar, or the case finder once built) is to be confirmed in clarify

## Out of scope

- The transfer screens themselves (T-11D8XZTHNZPMW)
- The case finder screen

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

## Implementation steps

1. Routes and path helpers, then the entry, tests first

## Required tests

- The transfer routes build the transfer screens; the patient ID reaches `PatientTransferView`; "Done" goes back to the list

## Acceptance criteria

- Transfer patient is reachable in the running app

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
