# T-0Z2DDF5CH1YB8: P2.5e Refresh the student Home when the student comes back to it

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.5

## Priority

P2

## Risk

Low

## Assignee

Zainab19hm

## Requirements

ST-02; US-06, US-11

## Objective

The student Home loads again each time it is shown again, so a returned step or diagnosis the student has just sent again is under "waiting", no longer under "returned". Today a row opens its screen in another tab with `context.go` (P2.5d, P2.4f), so there is no `push` to wait for, and the Home keeps what it had loaded until it is pulled to refresh.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- `mobile/lib/core/router/role_shell.dart`: every tab stays alive in an indexed stack; go_router turns `TickerMode` off for the tabs that are not shown, and the Navigator does the same for a page covered by another

## In scope

- The Home view calls its ViewModel's `refresh()` when it goes from hidden to shown: another tab was open, or a page (My schedule) covered it, however the student comes back
- While it loads, what was loaded stays on screen, as on pull to refresh; a failure replaces it with the Home's error and Retry

## Out of scope

- Live updates while the Home is on screen, and refreshing when the app comes back from the background
- The other tabs and the other roles; `role_shell.dart` does not change

## Dependencies

- T-67TPP6PAQ9HRZ (P2.5d Open the student Case screen)
- T-FNQASF17HSFES (P2.4f Route the diagnosis wizard)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/home/view/student_home_view.dart`
- `mobile/test/features/student/home/student_home_view_test.dart`
- `mobile/test/features/student/home/student_home_fixtures.dart`
- `mobile/test/core/router/student_routes_test.dart`

## Implementation steps

1. Route tests and view tests first; see them fail
2. In the Home view, a small private widget that notices hidden to shown and asks the ViewModel to refresh
3. Checks through `tri.mjs evidence`, then the full `flutter test`

## Required tests

- Open a returned step from the Home, it is sent, go back by the Home tab: it is under "waiting", not under "returned"
- The same for a returned diagnosis
- Android's back from the case, then the Home tab: the same; Android's back from My schedule to the Home: the Home loads again
- A failed refresh on return shows the Home's error with Retry, and Retry loads the Home
- What was loaded stays on screen while the refresh runs
- The Home loads once on first opening, not again while it stays on screen (also when its tab is tapped again), and once per return

## Acceptance criteria

- Every case in Required tests passes, in Arabic RTL; `flutter analyze` is clean; the full `flutter test` passes
- No API call or business logic in the widget: it only calls the ViewModel's `refresh()`

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/router test/features/student/home`
- `cd mobile && flutter test`

## Evidence

N/A
