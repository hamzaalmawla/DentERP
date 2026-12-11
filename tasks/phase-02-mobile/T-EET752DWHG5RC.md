# T-EET752DWHG5RC: P2.4c Clinical widgets: dental chart and periodontal indices

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.4

## Priority

P1

## Risk

High

## Assignee

hamzaalmawla

## Requirements

ST-05

## Objective

A dental chart widget (4 × 8 FDI grid, permanent and primary, tap → multi-select code chips coloured from lookups, read-only mode) and an indices widget (six teeth × surface, 0–3 segmented, live index) exist for the diagnosis wizard and the supervisor review.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/clinical/`: dental chart, code chips, indices

## Out of scope

- The wizard (P2.4d)

## Dependencies

- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/clinical/`
- `mobile/test/shared/clinical/`
- `mobile/l10n/shared/clinical/`

## Implementation steps

1. Chart widget with edit and read modes
2. Indices widget

## Required tests

- FDI order in RTL and LTR
- Several codes per tooth
- Primary teeth
- Indices accept only 0–3 and compute the index live

## Acceptance criteria

- Widget tests above pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/clinical`

## Evidence

N/A
