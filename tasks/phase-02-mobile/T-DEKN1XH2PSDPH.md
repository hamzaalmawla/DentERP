# T-DEKN1XH2PSDPH: P2.4e Diagnosis offline draft, sync and resubmit after return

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

Zainab19hm

## Requirements

ST-05, NFR-10

## Objective

The diagnosis draft is saved to the local database on every change, restored after closing the app, synced to the server draft when online, and a returned diagnosis shows the supervisor comment and reopens for editing and resubmission.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- Draft persistence and sync inside `features/student/diagnosis/`

## Out of scope

- Conflict merge beyond 'server draft wins when newer' (to be confirmed)

## Dependencies

- T-5ZZN6SM9CE9M2 (P2.4d Diagnosis wizard: the eight F1 steps and submit)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/diagnosis/`
- `mobile/test/features/student/diagnosis/`
- `mobile/l10n/student/diagnosis/`

## Implementation steps

1. Draft repository on the drift table
2. Sync on connectivity
3. Return flow

## Required tests

- Saved on change, restored after restart, then synced
- Returned diagnosis shows the comment and resubmits

## Acceptance criteria

- Tests pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/diagnosis`

## Evidence

N/A
