# T-0Z2DDF5CH1YB8: P2.5e Refresh the student Home when the student comes back to it

## Status

Planned

## Specification status

Unrevised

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

N/A

## Requirements

ST-02; US-06, US-11

## Objective

A returned step or diagnosis the student has just sent again is no longer under "returned" when they go back to the Home. Today a row opens its screen in another tab (P2.5d, P2.4f) and the Home keeps what it had loaded until it is pulled to refresh.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- The Home loads again when its tab is shown after the student opened something from it

## Out of scope

- Live updates while the Home is on screen

## Dependencies

- T-67TPP6PAQ9HRZ (P2.5d Open the student Case screen)
- T-FNQASF17HSFES (P2.4f Route the diagnosis wizard)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be fixed when the task is clarified; at least:

- `mobile/lib/features/student/student_routes.dart`
- `mobile/test/core/router/student_routes_test.dart`

## Implementation steps

1. Route test first
2. Refresh on return

## Required tests

- Open a returned step from the Home, send it, go back to the Home tab: it is under "waiting"
- A failed refresh shows the Home's error with Retry

## Acceptance criteria

- Every case in Required tests passes; `flutter analyze` is clean

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/router test/features/student/home`

## Evidence

N/A
