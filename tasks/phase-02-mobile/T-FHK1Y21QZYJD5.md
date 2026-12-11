# T-FHK1Y21QZYJD5: P2.5c My schedule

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

N/A
