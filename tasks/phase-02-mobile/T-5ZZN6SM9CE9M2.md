# T-5ZZN6SM9CE9M2: P2.4d Diagnosis wizard: the eight F1 steps and submit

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

ST-05, ST-06; US-11, US-12

## Objective

A student fills the F1 diagnosis in eight steps (complaint, medical history, dental chart, soft tissue, indices, X-rays through the upload queue, diagnosis and plan items, review and submit with the supervisor choice) and submits it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/student/diagnosis/` wizard, step validation, submit

## Out of scope

- Offline draft and sync (P2.4e)

## Dependencies

- T-0XB4GDRT5NB5Z (P2.4b My patients and patient record)
- T-EET752DWHG5RC (P2.4c Clinical widgets: dental chart and periodontal indices)
- T-FW8GN2CTJ7ACP (P2.3b Upload queue for photos and X-rays)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/diagnosis/`
- `mobile/test/features/student/diagnosis/`
- `mobile/l10n/student/diagnosis/`

## Implementation steps

1. Wizard shell and steps
2. Submit flow

## Required tests

- Each step's validation
- Submit sends the right payload
- test_us11_* and test_us12_* for every acceptance criterion

## Acceptance criteria

- US-11 and US-12 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/diagnosis`

## Evidence

N/A
