# T-0ZFBKS1WMD8VT: P1.15 Grading schemes in the lookups, for the step review grade input

## Status

In Progress

## Specification status

Unrevised

## Phase

02-mobile

## Lane

B: Operations (Zainab), the consumer; the backend module's owner is in docs/contracts.md

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-07 (grade by scheme)

## Objective

The app can read every active grading scheme (`id`, `type`, `min_value`, `max_value`, `codes`) through the API, for example as `grading_schemes` in `GET /lookups/` (cached by its ETag), so the step review (P2.6d) can build the grade input (P2.6b) from a step's `grading_scheme_id`. Today `CaseStep` carries only the id and no endpoint returns the scheme.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- `mobile/lib/shared/grading/grading_scheme.dart`: `GradingScheme.fromJson` already reads these field names (T-4H8GFWBXXNK6W)
- Evidence follow-up in T-4H8GFWBXXNK6W

## In scope

The read field or endpoint through the owning module's facade (academics grading schemes) with its Protocol, fake and contracts.md; the lookups version bump when a scheme changes; regenerated `docs/openapi.yaml`; the mobile `Lookups` model and its drift cache.

## Out of scope

Any write path; the step review screen (P2.6d).

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be confirmed at clarify: `backend/apps/setup/`, `backend/apps/academics/`, `docs/openapi.yaml`, `docs/contracts.md`, `mobile/lib/shared/models/lookups.dart`, `mobile/lib/shared/lookups/`, `mobile/test/shared/lookups/`

## Implementation steps

1. 

## Required tests

Positive, negative, and failure-path tests for the change.

## Acceptance criteria

To be written at clarify.

## Checks

- `make test`
- `make lint`
- `make schema`
- `cd mobile && flutter test test/shared/lookups`

## Evidence

N/A
