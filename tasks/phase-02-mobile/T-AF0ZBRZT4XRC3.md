# T-AF0ZBRZT4XRC3: P2.7d Route the diagnosis queue from the supervisor home

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.7

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

SV-03; US-10

## Objective

The supervisor home's "Patients waiting" row opens the diagnosis queue inside the Approvals tab, and going back reloads the home's counts.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/features/supervisor/supervisor_routes.dart` (how T-41EV98BY5CS09 routed the approvals queue)

## In scope

- A `diagnosis-queue` sub-route of the Approvals tab building `DiagnosisQueueView`, a path helper, and `onOpenDiagnosisQueue` on the home pushing it

## Out of scope

- The queue screen itself (T-6CPGRQZTA2M5B)

## Dependencies

- T-6CPGRQZTA2M5B

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/supervisor_routes.dart`
- `mobile/test/features/supervisor/supervisor_routes_test.dart`

## Implementation steps

1. Route, path helper, home callback, router tests

## Required tests

- The home's waiting row opens the queue in the tab's shell; back returns to the home, which loads again

## Acceptance criteria

- The diagnosis queue is reachable from the supervisor home in the running app

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor`

## Evidence

N/A
