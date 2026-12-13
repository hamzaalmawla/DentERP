# T-BA5VN45KFABS3: P2.8a Clinic today: chair grid, attendance and move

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

Medium

## Assignee

Zainab19hm

## Requirements

SV-11; US-21

## Objective

A supervisor sees the chair × session grid of a clinic and date with student names, out-of-service chairs disabled, marks attendance in bulk and moves a student to another chair for a session.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/clinic_today/`

## Out of scope

- Distribution planning (dashboard)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/clinic_today/`
- `mobile/test/features/supervisor/clinic_today/`
- `mobile/l10n/supervisor/clinic_today/`

## Implementation steps

1. Grid, bulk attendance, move

## Required tests

- Shows the saved distribution
- Out-of-service chairs disabled
- Bulk attendance sends one request
- test_us21_*

## Acceptance criteria

- US-21 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/clinic_today`

## Evidence

N/A
