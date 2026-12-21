# T-2R9GTG3AK6PVZ: P2.4a Student home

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

Medium

## Assignee

Zainab19hm

## Requirements

ST-02

## Objective

The student home shows today's clinic, chair and sessions, returned items to fix, items waiting for approval and the latest notifications.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/student/home/` built from /schedule/, /approvals/ style lists and /notifications/ (no endpoint of its own: KNOWN_GAPS ST-02)

## Out of scope

- The screens it links to

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-41QS174A6KJPN (P2.3a Lookups repository cached in drift)
- T-3KFAVBBA8KHHX (P2.3c Notifications list, unread badge and push routing)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/home/`
- `mobile/test/features/student/home/`
- `mobile/l10n/student/home/`

## Implementation steps

1. Repository combining the endpoints
2. ViewModel and view

## Required tests

- Loading, data, empty and error states
- Returned items listed first

## Acceptance criteria

- ST-02 is covered and removed from KNOWN_GAPS in the traceability notes

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/home`

## Evidence

N/A
