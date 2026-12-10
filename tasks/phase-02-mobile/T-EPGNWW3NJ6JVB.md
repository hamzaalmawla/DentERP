# T-EPGNWW3NJ6JVB: P2.1f API models from docs/openapi.yaml

## Status

Planned

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.1

## Priority

P0

## Risk

Medium

## Assignee

N/A

## Requirements

SYS-07

## Objective

Freezed/json_serializable models for every schema the app uses exist in one place and match docs/openapi.yaml; a test fails when the schema and the models drift apart.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/models/`: freezed models for auth, lookups, patients, diagnoses, media, workcards, referrals, scheduling, maintenance, notifications, sensor bridges
- `tool/check_models.dart` or a test that compares model fields with docs/openapi.yaml

## Out of scope

- Repositories (each feature writes its own)

## Dependencies

- T-87JBFKMGQ1V3C (P2.1a Flutter project skeleton, pinned packages and mobile CI)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/models/`
- `mobile/test/shared/models/`

## Implementation steps

1. Generate or write the models
2. Add the drift check

## Required tests

- Each model parses an example response taken from the schema
- The drift check fails when a required field is removed

## Acceptance criteria

- Every endpoint used in Phase 2 has its request and response models

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/models`

## Evidence

N/A
