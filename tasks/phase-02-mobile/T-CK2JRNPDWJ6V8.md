# T-CK2JRNPDWJ6V8: P2.8f Route Report fault in the Supervisor interface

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

SV-13

## Objective

The "Report fault" button in the Clinic today top bar (added by P2.8d) opens `ReportFaultView` (P2.8c) at `/supervisor/clinic-today/report-fault`, inside the Clinic today tab; after a report is sent, or on back, the supervisor returns to the grid.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/lib/features/supervisor/report_fault/view/report_fault_view.dart` (`ReportFaultView`, no arguments; after a report it clears its form, so it works as a pushed page or a tab)

## In scope

- A `report-fault` sub-route of the Clinic today tab building `ReportFaultView()`, and a path helper
- `onReportFault` on `ClinicTodayView` pushing it

All the routing tasks edit `supervisor_routes.dart` and run one after another: P2.6f → P2.7d → P2.7e → P2.7f → P2.8d → P2.8e → P2.8f (decided 2026-12-14).

## Out of scope

- The Report fault screen itself (T-2SSMR7RQBNBK9)
- Opening the form with a chair already chosen (from a chair card on Chairs now): a later task if the clinic wants it
- A Report fault button on Chairs now

## Dependencies

- T-2SSMR7RQBNBK9
- T-9DGQX9EQN3HSR (P2.8e, also edits `supervisor_routes.dart`; it runs after P2.8d T-D0KE497J09TNR, P2.7f T-63D1WX60EQT9D and P2.7e T-16KFERYZ1YRVC; run one after the other)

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

- The Clinic today top bar shows "Report fault"; it opens `/supervisor/clinic-today/report-fault`, inside the tab shell
- Back returns to the Clinic today grid

## Acceptance criteria

- Report fault is reachable from the Clinic today tab in the running app
- Every case in Required tests passes in `flutter test test/features/supervisor`; `flutter analyze` is clean
- Arabic RTL emulator screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
