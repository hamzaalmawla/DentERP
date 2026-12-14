# T-1XF7P2AS6RRZ8: P2.9b Maintenance round screen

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

MT-03, MT-04; US-18

## Objective

A technician picks a clinic and morning / afternoon, sees one row per chair with the checklist, marks the whole round OK in one tap or records faults with a note and optional photo, and submits once; a 20-chair all-OK round takes under a minute.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/maintenance/rounds/`

## Out of scope

- Reminders (deferred)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-FW8GN2CTJ7ACP (P2.3b Upload queue for photos and X-rays)
- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/maintenance/rounds/`
- `mobile/test/features/maintenance/rounds/`
- `mobile/l10n/maintenance/rounds/`

## Implementation steps

1. Round screen
2. Submit

## Required tests

- All OK marks every chair in one tap and sends one request
- A fault row needs a note
- Already-submitted round shows its message
- test_us18_*

## Acceptance criteria

- US-18 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/maintenance/rounds`

## Evidence

N/A
