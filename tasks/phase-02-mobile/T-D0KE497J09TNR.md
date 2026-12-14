# T-D0KE497J09TNR: P2.8d Route the Clinic today tab

## Status

Planned

## Specification status

Unrevised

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

N/A

## Requirements

SV-11; US-21

## Objective

The Supervisor interface's "Clinic today" tab opens the chair × session grid (`ClinicTodayView`) instead of its placeholder.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (the `clinicToday` RoleTab still builds `PlaceholderTab`)
- `mobile/lib/features/supervisor/clinic_today/view/clinic_today_view.dart` (`ClinicTodayView`, T-BA5VN45KFABS3)

## In scope

- The `clinicToday` tab builds `ClinicTodayView`
- Whether Chairs now (P2.8b) and Report fault (P2.8c) are reached from this tab (app bar actions or sub-routes) is to be confirmed in clarify; the ticket deep link `/supervisor/clinic-today/tickets/:id` (notification_target.dart) stays as it is

## Out of scope

- The Clinic today screen itself (T-BA5VN45KFABS3)
- The Chairs now and Report fault screens

## Dependencies

- T-BA5VN45KFABS3
- T-63D1WX60EQT9D (P2.7f, also edits `supervisor_routes.dart` and runs after P2.7e T-16KFERYZ1YRVC; run one after the other)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`

## Implementation steps

1. Route test first, then replace the placeholder

## Required tests

- Opening `/supervisor/clinic-today` as a supervisor shows `ClinicTodayView`

## Acceptance criteria

- Clinic today is reachable in the running app

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
