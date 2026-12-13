# T-D90Q2R4AHEKBQ: P1.16 Patient and student names on approval items

## Status

Planned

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

N/A

## Requirements

SV-04, SV-07

## Objective

Each item of `GET /approvals/` carries the patient's name and file number and the student's name, so the supervisor's queue (P2.6c) shows who the work is for and by whom. Today `ApprovalItem` sends only `patient_id` and `student_id`, and the queue shows "Patient no. {id}".

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- Evidence follow-up in T-6CRPYRFRTJZMN

## In scope

The approvals read model gets the names through the owning modules' facades; regenerated `docs/openapi.yaml`; the mobile `ApprovalItem` model; the queue row shows the names.

## Out of scope

Any write path.

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be confirmed at clarify: the approvals backend module, `docs/openapi.yaml`, `mobile/lib/shared/models/workcards.dart`, `mobile/lib/features/supervisor/approvals/view/approvals_queue_view.dart`, their tests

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
- `cd mobile && flutter test test/features/supervisor/approvals`

## Evidence

N/A
