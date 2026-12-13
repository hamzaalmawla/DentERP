# T-4H8GFWBXXNK6W: P2.6b Grade input widget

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

SV-07

## Objective

A grade input built from the grading scheme (number pad for a numeric range, code chips, pass / fail) exists for the step review.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/grading/`

## Out of scope

- Step review screen (P2.6d)

## Dependencies

- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/grading/`
- `mobile/test/shared/grading/`
- `mobile/l10n/shared/grading/`

## Implementation steps

1. Widget for each scheme type

## Required tests

- Numeric range enforced
- Codes
- Pass / fail

## Acceptance criteria

- Widget tests pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/grading`

## Evidence

N/A
