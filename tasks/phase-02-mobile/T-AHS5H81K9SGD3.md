# T-AHS5H81K9SGD3: P2.6d Step review, grading and case complete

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

High

## Assignee

Zainab19hm

## Requirements

SV-07, SV-08; US-07, US-16

## Objective

A supervisor reviews a step (photos full screen with zoom, student note, grade input), approves in two taps after opening or returns it, and confirms a case complete when all its steps are approved.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/step_review/`

## Out of scope

- Grade input widget itself (P2.6b)

## Dependencies

- T-6CRPYRFRTJZMN (P2.6c Approvals queue and diagnosis review)
- T-4H8GFWBXXNK6W (P2.6b Grade input widget)
- T-0ZFBKS1WMD8VT (P1.15 Grading schemes in the lookups: the step only carries `grading_scheme_id`)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/step_review/`
- `mobile/test/features/supervisor/step_review/`
- `mobile/l10n/supervisor/step_review/`

## Implementation steps

1. Step review, approve / return
2. Confirm case complete

## Required tests

- A widget test counts 2 taps for a normal approval
- Complete shown only when all steps are approved
- test_us07_*, test_us16_*

## Acceptance criteria

- US-07 and US-16 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/step_review`

## Evidence

N/A
