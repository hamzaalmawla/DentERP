# T-2SSMR7RQBNBK9: P2.8c Report a chair fault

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

Low

## Assignee

Zainab19hm

## Requirements

SV-13

## Objective

A supervisor picks a chair, a category, a note and an optional photo, and the fault opens a ticket.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/report_fault/`

## Out of scope

- Ticket handling (maintenance)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-FW8GN2CTJ7ACP (P2.3b Upload queue for photos and X-rays)
- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/report_fault/`
- `mobile/test/features/supervisor/report_fault/`
- `mobile/l10n/supervisor/report_fault/`

## Implementation steps

1. Form, ViewModel, repository

## Required tests

- Note required
- Photo queued through the upload queue

## Acceptance criteria

- SV-13 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/report_fault`

## Evidence

N/A
