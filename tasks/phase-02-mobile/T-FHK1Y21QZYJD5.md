# T-FHK1Y21QZYJD5: P2.5c My schedule

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.5

## Priority

P1

## Risk

Low

## Assignee

hamzaalmawla

## Requirements

ST-12

## Objective

A student sees their chair and session for the coming days from GET /schedule/.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/student/schedule/`

## Out of scope

- Changing the schedule

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/schedule/`
- `mobile/test/features/student/schedule/`
- `mobile/l10n/student/schedule/`

## Implementation steps

1. Repository, ViewModel, view

## Required tests

- Shows only my chairs
- Empty state when nothing is planned

## Acceptance criteria

- ST-12 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/schedule`

## Evidence

Structured evidence: `tri/evidence/T-FHK1Y21QZYJD5-20261211.md` (all three checks exit 0).

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/student/schedule/schedule_{ar,en}.arb` fragments cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `test`: `flutter test test/features/student/schedule`, 16 tests passed: repository (GET `schedule/`, `?date=`, API error), ViewModel with a fake repository (loading, grouping by day and session time, shows only my chairs, empty, error, retry, refresh while failing) and view (Arabic RTL, English LTR, only my chairs, empty state, session without times, error and retry).
- Full `flutter test` (468 tests, including the directional-layout scan) also passed.

What was built: `features/student/schedule/` with `ScheduleRepository` (`GET schedule/`), `ScheduleViewModel` (filters to the logged-in student's id from `GET me/` via `myProfileProvider`, groups by day, today/tomorrow labels; automatic Riverpod retry turned off so a failure shows at once with a retry button; pull to refresh) and `ScheduleView`.

Follow-ups for integration (shared files outside this task's Expected files):
- Router: `ScheduleView` is not reachable yet. Add a sub-route under the Student Home tab in `lib/features/student/student_routes.dart` (for example `/student/home/schedule` building `const ScheduleView()`), and a "My schedule" entry on the Student Home screen (P2.4 home) that opens it.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.5c My schedule done.
- docs/decisions.md: nothing to record.
