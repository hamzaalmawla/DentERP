# T-9DGQX9EQN3HSR: P2.8e Route Chairs now from the Clinic today tab

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.8

## Priority

P1

## Risk

Low

## Assignee

Zainab19hm

## Requirements

SV-15; US-26

## Objective

The "Chairs now" button in the Clinic today top bar (added by P2.8d) opens `ChairsNowView` (P2.8b) at `/supervisor/clinic-today/chairs-now`, inside the Clinic today tab; back returns to the grid.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/lib/features/supervisor/chairs_now/view/chairs_now_view.dart` (`ChairsNowView`, no arguments; it pushes its own seat-students page)

## In scope

- A `chairs-now` sub-route of the Clinic today tab building `ChairsNowView()`, and a path helper
- `onOpenChairsNow` on `ClinicTodayView` pushing it

All the routing tasks edit `supervisor_routes.dart` and run one after another: P2.6f → P2.7d → P2.7e → P2.7f → P2.8d → P2.8e → P2.8f (decided 2026-12-14).

## Out of scope

- The Chairs now screen itself (T-BT8H34930R97G)
- The Clinic today screen and its tab (T-BA5VN45KFABS3, T-D0KE497J09TNR)

## Dependencies

- T-BT8H34930R97G
- T-D0KE497J09TNR (P2.8d, also edits `supervisor_routes.dart`; it runs after P2.7f T-63D1WX60EQT9D and P2.7e T-16KFERYZ1YRVC; run one after the other)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`

## Implementation steps

1. Router tests first
2. Sub-route, path helper and callback

## Required tests

- The Clinic today top bar shows "Chairs now"; it opens `/supervisor/clinic-today/chairs-now`, inside the tab shell
- Seating students from it (its own pushed page) comes back to Chairs now
- Back from Chairs now returns to the Clinic today grid

## Acceptance criteria

- Chairs now is reachable from the Clinic today tab in the running app
- Every case in Required tests passes in `flutter test test/features/supervisor`; `flutter analyze` is clean
- Arabic RTL emulator screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
