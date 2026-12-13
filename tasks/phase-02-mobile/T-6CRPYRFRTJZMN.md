# T-6CRPYRFRTJZMN: P2.6c Approvals queue and diagnosis review

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.6

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-04; US-13

## Objective

A supervisor sees diagnoses and steps waiting (filter by clinic) and reviews a diagnosis read-only (chart in read mode, X-rays full screen), then approves it or returns it with a required comment.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/approvals/`

## Out of scope

- Step review (P2.6d)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)
- T-EET752DWHG5RC (P2.4c Clinical widgets: dental chart and periodontal indices)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/approvals/`
- `mobile/test/features/supervisor/approvals/`
- `mobile/l10n/supervisor/approvals/`

## Implementation steps

1. Queue, diagnosis review, approve / return

## Required tests

- Return blocked without a comment
- API error codes shown localized
- test_us13_*

## Acceptance criteria

- US-13 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/approvals`

## Evidence

N/A
