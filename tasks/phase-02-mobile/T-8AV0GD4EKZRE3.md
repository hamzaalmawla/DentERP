# T-8AV0GD4EKZRE3: P2.9e Open the round screen from the Maintenance interface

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

Low

## Assignee

Zainab19hm

## Requirements

MT-03, MT-04; US-18

## Objective

A "Round" button in the top bar of the clinics list opens the round screen (`MaintenanceRoundView`, P2.9b) at `/maintenance/clinics/round`, inside the Clinics tab. Back returns to the clinics list, which loads again, as does the ticket list, because a submitted round can open tickets.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/rounds/view/maintenance_round_view.dart` (`MaintenanceRoundView`, no arguments; it loads the clinics itself and picks morning or afternoon from the round times)

## In scope

- A `round` sub-route of the Clinics tab building `MaintenanceRoundView()`, and a path helper `round()`
- An optional `onOpenRound` callback on `MaintenanceClinicsView`: when set, an app bar action with the tooltip `mtRoundTitle` (the string exists) shows
- The routes set it to push the round, then reload the clinics list and the ticket list

Decided at clarify (2026-12-21): the entry is a top-bar button, the pattern the developer chose for Clinic today (P2.8d). The callback keeps `chairs/` from importing `rounds/`.

The three maintenance routing tasks edit `maintenance_routes.dart` and run one after another: P2.9d → P2.9e → P2.9f.

## Out of scope

- The round screen itself (T-1XF7P2AS6RRZ8)
- Opening the round with a clinic already chosen (a later task if the clinic wants it)
- Round reminders (MT-09, deferred)

## Dependencies

- T-1XF7P2AS6RRZ8
- T-1296ZN6KPWKT2

P2.4d (T-1AMHC4227AJ23), P2.9d (T-1296ZN6KPWKT2) and the P2.9c routing task also edit `maintenance_routes.dart`: run them one after the other, never in parallel.

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/test/features/maintenance/maintenance_routes_test.dart`
- `mobile/lib/features/maintenance/chairs/view/maintenance_clinics_view.dart`
- `mobile/test/features/maintenance/chairs/maintenance_chairs_view_test.dart`

## Implementation steps

1. View test for the optional action, router tests
2. `onOpenRound` and the action on `MaintenanceClinicsView`
3. The sub-route, path helper and the reload after it

## Required tests

- The action shows only when `onOpenRound` is set, and calls it when tapped
- It opens `/maintenance/clinics/round` with `MaintenanceRoundView`, inside the tab shell
- Back returns to the clinics list, which loads again; the ticket list loads again too

## Acceptance criteria

- The round screen is reachable in the running app from the Clinics tab
- After a round, the clinics list and ticket list show fresh data
- Every case in Required tests passes in `flutter test test/features/maintenance`; `flutter analyze` is clean
- Arabic RTL screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance`

## Evidence

Structured evidence: `tri/evidence/T-8AV0GD4EKZRE3-*.md` (Flutter 3.50.2).

- `l10n`: `merge_arb` and `gen-l10n`, exit 0 (no new string; the tooltip reuses `mtRoundTitle`).
- `mobile-analyze`: `flutter analyze`, no issues.
- `mobile-test-maintenance`: `flutter test test/features/maintenance`, 150 passed. New: the "Round" button shows only with its callback and calls it; it opens `/maintenance/clinics/round` inside the tab; back loads the clinics list and the ticket list once more each.

Left to the developer: the Arabic RTL screenshot (no emulator here).
For the integration commit: README and docs/decisions.md need nothing.
