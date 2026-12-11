# T-0R1JXKXYPXQPB: P1.14 Student read of a patient's diagnoses, referrals and media; course and term names on work cards

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

A

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

ST-04 (patient record), ST-05 (work cards)

## Objective

A student can read, within their scope, a patient's diagnoses with plan, referrals and photos/X-rays through the API, and `WorkCard` carries `course_name` and `term_name`, so the patient record (P2.4b) and the work cards list (P2.5a) show real data instead of "Not available from the server yet" and card numbers.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- Evidence follow-ups in T-0XB4GDRT5NB5Z and T-B9PABZPTK3C5R

## In scope

Read-only endpoints or fields through the owning modules' query services with the student scope filter; facade additions with their Protocol, fake and contracts.md; regenerated `docs/openapi.yaml`.

## Out of scope

Any write path; the mobile changes that consume the new fields (a later mobile task).

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be confirmed at clarify: `backend/apps/patients/`, `backend/apps/diagnosis/`, `backend/apps/referrals/`, `backend/apps/media/`, `backend/apps/workcards/`, `docs/openapi.yaml`, `docs/contracts.md`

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

## Evidence

N/A
