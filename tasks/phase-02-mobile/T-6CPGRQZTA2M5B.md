# T-6CPGRQZTA2M5B: P2.7a Diagnosis queue and assign

## Status

In Progress

## Specification status

Specified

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

Zainab19hm

## Requirements

SV-03; US-10

## Objective

A supervisor sees the patients waiting in their diagnosis clinics and assigns one to an eligible student.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/queue/`

## Out of scope

- Registration (dashboard)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/queue/`
- `mobile/test/features/supervisor/queue/`
- `mobile/l10n/supervisor/queue/`

## Implementation steps

1. Repository, ViewModel, view

## Required tests

- Assign sends one request and refreshes
- test_us10_*

## Acceptance criteria

- US-10 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/queue`

## Evidence

N/A
