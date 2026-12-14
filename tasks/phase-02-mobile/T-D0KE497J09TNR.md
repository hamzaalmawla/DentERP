# T-D0KE497J09TNR: P2.8d Route the Clinic today tab

## Status

Done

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

SV-11; US-21

## Objective

The Supervisor interface's "Clinic today" tab opens the chair × session grid (`ClinicTodayView`, P2.8a) instead of its placeholder. `ClinicTodayView` gets two optional top-bar buttons, "Chairs now" and "Report fault", each shown only when its callback is set (P2.8e and P2.8f set them). The home's clinic rows open the Clinic today tab.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (the `clinicToday` RoleTab still builds `PlaceholderTab`)
- `mobile/lib/features/supervisor/clinic_today/view/clinic_today_view.dart` (`ClinicTodayView`, T-BA5VN45KFABS3)

## In scope

- The `clinicToday` tab builds `ClinicTodayView`
- Optional `onOpenChairsNow` and `onReportFault` callbacks on `ClinicTodayView`, each adding an app bar action (icon with a tooltip; strings `chairsNowTitle` and `reportFaultTitle` exist, any new one goes in `mobile/l10n/supervisor/clinic_today/`)
- `onOpenClinic` on the home going to the Clinic today tab
- The ticket deep link `/supervisor/clinic-today/tickets/:id` (notification_target.dart) stays as it is

Decided 2026-12-14: Chairs now and Report fault are reached from two buttons in the Clinic today top bar; no new bottom tab.

All the routing tasks edit `supervisor_routes.dart` and run one after another: P2.6f → P2.7d → P2.7e → P2.7f → P2.8d → P2.8e → P2.8f (decided 2026-12-14).

## Out of scope

- The Clinic today, Chairs now and Report fault screens themselves
- Wiring the two buttons to routes (P2.8e, P2.8f)
- Opening Clinic today with the home's clinic already chosen (a later task if the clinic wants it)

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
- `mobile/lib/features/supervisor/clinic_today/view/clinic_today_view.dart`
- `mobile/test/features/supervisor/clinic_today/clinic_today_view_test.dart`
- `mobile/l10n/supervisor/clinic_today/clinic_today_ar.arb`
- `mobile/l10n/supervisor/clinic_today/clinic_today_en.arb`

## Implementation steps

1. View tests for the two optional actions, router tests
2. The callbacks and app bar actions on `ClinicTodayView`
3. The tab and the home's clinic rows in `SupervisorRoutes`

## Required tests

- The Clinic today tab shows the clinic grid in Arabic RTL, not the placeholder
- Each top-bar action shows only when its callback is set, and calls it when tapped
- A clinic row on the home opens the Clinic today tab
- The ticket deep link still opens

## Acceptance criteria

- Clinic today is reachable in the running app from its tab and from the home
- Every case in Required tests passes in `flutter test test/features/supervisor`; `flutter analyze` is clean
- Arabic RTL emulator screenshot of the screens reached (left to the developer when no emulator is available)

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

Structured evidence: `tri/evidence/T-D0KE497J09TNR-20261214.md`. Latest runs: `analyze` exit 0, `supervisor-tests` exit 0.

- `analyze`: `flutter analyze` on the whole app, no issues found. Flutter 3.50.2 (`C:\dev\flutter-3.50.2\flutter`).
- `supervisor-tests`: `flutter test test/features/supervisor`, 418 tests passed.
  - View tests (group "top bar actions (P2.8d)" in `clinic_today_view_test.dart`): no action without callbacks (**test_sv11_no_top_bar_actions_without_callbacks**); "Chairs now" shows only with `onOpenChairsNow` and calls it (**test_sv15_chairs_now_shows_only_with_its_callback**); "Report a fault" shows only with `onReportFault` and calls it (**test_sv13_report_fault_shows_only_with_its_callback**); both with English tooltips.
  - Router tests: the Clinic today tab shows `ClinicTodayView` in Arabic RTL, not the placeholder (**test_sv11_clinic_today_tab_shows_the_grid_in_arabic_rtl**); a clinic row on the home opens the Clinic today tab (**test_sv02_a_clinic_row_opens_the_clinic_today_tab**); the ticket deep link is unchanged (`/supervisor/clinic-today/tickets/5`) and still handled.
- Ticket deep link: no supervisor ticket screen exists yet, so `NotificationOpener` goes to the Notifications tab for it, exactly as before this task. The test checks that; nothing in this task routes `tickets/:id`.
- SV-11, US-21: Clinic today is reachable from its tab and from the home.
- Strings: none new; the tooltips use the existing `chairsNowTitle` and `reportFaultTitle`.
- Arabic RTL screenshot: no emulator on this machine, left for the developer.

What changed: `ClinicTodayView` gets the optional `onOpenChairsNow` and `onReportFault`, each adding an app bar icon with a tooltip; the `clinicToday` tab builds `ClinicTodayView`; `onOpenClinic` on the home goes to the tab (on Clinic today's own clinic choice; opening it on the home's clinic is out of scope). The router test gives the home a clinic today and the Clinic today fakes. Only the task's Expected files changed (the clinic today ARB files were not needed).

- README "Running everything": nothing new. docs/decisions.md: nothing to record.
