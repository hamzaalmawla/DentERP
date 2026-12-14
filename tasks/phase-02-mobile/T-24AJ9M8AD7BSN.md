# T-24AJ9M8AD7BSN: P1.17 Patient and student names on referral cards and the transfer screen

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

B: Operations (Zainab), the consumer; the backend modules' owner is in docs/contracts.md

## Build prompt

P2.7

## Priority

P2

## Risk

Medium

## Assignee

N/A

## Requirements

SV-05, SV-06; US-14, US-15

## Objective

Referral cards (P2.7b) show the patient's name and file number, and the transfer form (P2.7c) shows the current student's name, instead of "Patient no. {id}" / "Student no. {id}". Same approach as P1.16: the referrals and patients read models add the names in one batch per page through `patients.get_patient_summaries` (added by P1.16) and `accounts.get_users`.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- T-D90Q2R4AHEKBQ (P1.16, the same change for approval items)
- Evidence gaps noted in T-B71DJ9P10FG64 and T-11D8XZTHNZPMW

## In scope

- `GET /referrals/` items gain the patient's name and file number
- The transfer read (`current_student_id` on the patient) gains the current student's name
- Regenerated `docs/openapi.yaml`; the mobile models and the two screens show the names, falling back to the id when empty

## Out of scope

- Any write path
- Approval items (P1.16)

## Dependencies

- T-D90Q2R4AHEKBQ

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be confirmed at clarify, once P1.16 has landed: the referrals and patients API read paths, `docs/openapi.yaml`, the mobile referral and transfer models and views, their tests.

## Implementation steps

1. 

## Required tests

Positive, negative, and failure-path tests for the change.

## Acceptance criteria

Binary, independently verifiable criteria.

## Checks

N/A

## Evidence

N/A
