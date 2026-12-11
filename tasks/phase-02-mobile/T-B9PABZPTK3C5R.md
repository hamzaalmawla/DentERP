# T-B9PABZPTK3C5R: P2.5a Work cards list and detail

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

Medium

## Assignee

hamzaalmawla

## Requirements

ST-07, ST-08

## Objective

A student sees one work card per course and term with done / required per case type and grades.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/student/workcards/`

## Out of scope

- Lab cases (deferred)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/workcards/`
- `mobile/test/features/student/workcards/`
- `mobile/l10n/student/workcards/`

## Implementation steps

1. Repository, ViewModels, views

## Required tests

- Progress done / required per case type

## Acceptance criteria

- ST-07 and ST-08 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/workcards`

## Evidence

N/A
