# T-27B2TEADGJZSQ: P2.9a Maintenance: clinics list and chair detail

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.9

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

MT-02, MT-07, MT-08

## Objective

A technician sees chairs in and out of service per clinic and open tickets by age, opens a chair's status and history of rounds and tickets, and sets it in or out of service with a reason.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/maintenance/chairs/`

## Out of scope

- Rounds and tickets screens

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/chairs/`
- `mobile/test/features/maintenance/chairs/`
- `mobile/l10n/maintenance/chairs/`

## Implementation steps

1. Clinics list, chair detail, status change

## Required tests

- Status change needs a reason

## Acceptance criteria

- MT-02, MT-07, MT-08 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance/chairs`

## Evidence

N/A
