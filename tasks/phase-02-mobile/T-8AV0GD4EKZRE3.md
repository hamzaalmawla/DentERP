# T-8AV0GD4EKZRE3: P2.9e Open the round screen from the Maintenance interface

## Status

Planned

## Specification status

Unrevised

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

N/A

## Requirements

MT-03, MT-04; US-18

## Objective

A technician opens the round screen (`MaintenanceRoundView`, T-1XF7P2AS6RRZ8) from the Maintenance interface; today the screen exists and is tested but no route or button opens it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/rounds/view/maintenance_round_view.dart` (`MaintenanceRoundView`, no arguments; it loads the clinics itself and picks morning or afternoon from the round times)

## In scope

- A sub-route under the Clinics tab, for example `/maintenance/clinics/round`, that builds `MaintenanceRoundView`
- How the technician reaches it (a button on the Clinics tab, or a floating action button) is to be confirmed in clarify; the clinics list itself belongs to `features/maintenance/chairs/` (features must not import each other)
- Whether the route takes the clinic (`?clinic=4`) so the round opens on it is to be confirmed in clarify (the view would need an optional clinic id)

## Out of scope

- The round screen itself (T-1XF7P2AS6RRZ8)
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

## Implementation steps

1. Route test first, then add the round route and the way to open it

## Required tests

- Opening the round route as a technician shows `MaintenanceRoundView`
- The other tabs are unchanged

## Acceptance criteria

- The round screen is reachable in the running app from the Maintenance interface

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance`

## Evidence

N/A
