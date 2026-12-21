# T-1296ZN6KPWKT2: P2.9d Route the Maintenance Clinics tab to the clinics list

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

MT-02, MT-07, MT-08

## Objective

The Clinics tab of the Maintenance interface (`/maintenance/clinics`, the technician's home) shows the clinics list (`MaintenanceClinicsView`, P2.9a) instead of the placeholder. A chair in it opens its detail inside the tab (bottom navigation stays visible); back returns to the list.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/lib/features/maintenance/chairs/view/maintenance_clinics_view.dart` (`MaintenanceClinicsView`, no arguments; it pushes `ChairDetailView` itself with `Navigator.push`)

## In scope

- The Clinics `RoleTab` builds `MaintenanceClinicsView`

Decided at clarify (2026-12-21): chair detail gets no route of its own. No notification target names a chair (`notification_target.dart` knows only `ticket` for a technician), and the view needs the chair number as well as its id; the list keeps pushing it.

The three maintenance routing tasks edit `maintenance_routes.dart` and run one after another: P2.9d → P2.9e → P2.9f.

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

- A technician who logs in lands on `/maintenance/clinics` and sees `MaintenanceClinicsView` in Arabic RTL, not the placeholder
- A chair opens `ChairDetailView` inside the tab shell; back returns to the list

## Acceptance criteria

- The clinics list and chair detail are reachable in the running app from the Clinics tab
- Every case in Required tests passes in `flutter test test/features/maintenance`; `flutter analyze` is clean
- Arabic RTL screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance`

## Evidence

Structured evidence: `tri/evidence/T-1296ZN6KPWKT2-*.md` (Flutter 3.50.2).

- `l10n`: `merge_arb` and `gen-l10n`, exit 0.
- `mobile-analyze`: `flutter analyze`, no issues.
- `mobile-test-maintenance`: `flutter test test/features/maintenance`, 147 passed. The new `maintenance_routes_test.dart` runs the whole app as a technician: the Clinics tab shows the clinics list in Arabic RTL (no placeholder), and a chair opens its detail inside the tab and comes back. Both tests failed before the change.

Left to the developer: the Arabic RTL screenshot (no emulator here).
For the integration commit: README and docs/decisions.md need nothing.
