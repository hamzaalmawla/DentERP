# T-1296ZN6KPWKT2: P2.9d Route the Maintenance Clinics tab to the clinics list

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

MT-02, MT-07, MT-08

## Objective

A technician opens the Clinics tab of the Maintenance interface and sees the clinics list (`MaintenanceClinicsView`, T-27B2TEADGJZSQ) instead of the placeholder; today the screen exists and is tested but no route opens it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/chairs/view/maintenance_clinics_view.dart` (`MaintenanceClinicsView`, no arguments; it pushes `ChairDetailView` itself with `Navigator.push`)

## In scope

- The Clinics `RoleTab` in `maintenance_routes.dart` builds `MaintenanceClinicsView` instead of `PlaceholderTab`
- Whether chair detail also gets its own route (`/maintenance/clinics/chairs/:id`, for a push notification to open it) is to be confirmed in clarify

## Out of scope

- The clinics list and chair detail screens (T-27B2TEADGJZSQ)
- The Tickets tab and the round screen (P2.9b, P2.9c)

## Dependencies

- T-27B2TEADGJZSQ

P2.4d (T-1AMHC4227AJ23) and the routing tasks of P2.9b/P2.9c also edit `maintenance_routes.dart`: run them one after the other, never in parallel.

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/test/features/maintenance/maintenance_routes_test.dart`

## Implementation steps

1. Route test first, then replace the Clinics tab builder

## Required tests

- Opening `/maintenance/clinics` as a technician shows `MaintenanceClinicsView`
- The other tabs are unchanged

## Acceptance criteria

- The clinics list is reachable in the running app from the Clinics tab

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance`

## Evidence

N/A
