# T-11D8XZTHNZPMW: P2.7c Patient transfer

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

Low

## Assignee

Zainab19hm

## Requirements

SV-09; US-17

## Objective

A supervisor transfers a patient to another student with a reason; the diagnosis in progress moves with the patient.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/transfer/`

## Out of scope

- Transfer of an approved diagnosis (stays with its writer)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/transfer/`
- `mobile/test/features/supervisor/transfer/`
- `mobile/l10n/supervisor/transfer/`

## Implementation steps

1. Repository, ViewModel, view

## Required tests

- Reason required
- test_us17_*

## Acceptance criteria

- US-17 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/transfer`

## Evidence

N/A
