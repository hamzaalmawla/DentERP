# T-2TRGP926P7EA0: P2.2b Role routing, guards and the three bottom-navigation shells

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.2

## Priority

P0

## Risk

High

## Assignee

hamzaalmawla

## Requirements

ST-15, SYS-01

## Objective

After login a user lands on their role's home, picks a role when they have several app roles, cannot open another role's routes, and sees the bottom navigation of their interface with an empty screen per tab.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/core/router/`: go_router config, guards, role picker, 'use the dashboard' screen for dashboard-only roles
- Shells and tabs from design section 10 for student, supervisor and maintenance
- One route file per area that later tasks fill: `lib/features/student/student_routes.dart`, `lib/features/supervisor/supervisor_routes.dart`, `lib/features/maintenance/maintenance_routes.dart`; each tab points at a placeholder until its feature lands
- `lib/main.dart` wiring

## Out of scope

- The tab screens themselves

## Dependencies

- T-3VYJMSEDMGDTS (P2.2a Login, forced password change, lockout and logout)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/core/router/`
- `mobile/lib/main.dart`
- `mobile/lib/features/student/student_routes.dart`
- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/lib/features/maintenance/maintenance_routes.dart`
- `mobile/test/core/router/`
- `mobile/l10n/core/router/`

## Implementation steps

1. Router and guards
2. Shells and placeholder tabs
3. Role picker

## Required tests

- Guard: wrong role goes back to its own home
- One role → home; several → picker
- Dean / reception / management → 'use the dashboard'

## Acceptance criteria

- Every role lands where design section 10 says

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/router`

## Evidence

Structured evidence: `tri/evidence/T-2TRGP926P7EA0-20261211.md` (11 Dec 2026, Flutter 3.50.2).

- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed.
- `analyze` (`flutter analyze`): the first run failed on one `prefer_const_constructors` hint in `placeholder_tab.dart`; fixed, rerun reports no issues.
- `router-tests` (`flutter test test/core/router test/features/auth`): 42 tests passed: redirect guards (wrong role back to own home, one role to home, several to the picker, dean / reception / management to 'use the dashboard'), the three shells' tabs in Arabic RTL, role switch from the profile, and logout.
- `all-tests` (`flutter test`): 360 tests passed.

Notes for integration:
- The role picker now opens the chosen role's home itself. The redirect keeps a multi-role user on the picker so they can switch roles, so before this fix a role picked there never left the picker.
- File outside Expected files: `mobile/test/features/auth/auth_view_test.dart`. The router replaced `AuthGate` and `SignedInView` (removed here), so that test now drives the real app (`SpuDentalApp`) and logs out from the Profile tab.
- README: no change. No new command, service, port or variable.
