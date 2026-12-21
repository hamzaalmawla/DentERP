# T-5K9YRERY0WS0P: P1.19 List a diagnosis clinic's supervisors for the student who submits (ST-06)

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P1.4

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

ST-06; US-11

## Objective

A student can read the supervisors a diagnosis may be sent to, so the last step of the diagnosis wizard (P2.4d) can offer the choice. `POST /diagnoses/{id}/submit/` needs a `supervisor_id`, but no endpoint a student may call lists the supervisors of a clinic, so until this task is done the wizard says the list is not available and Submit stays disabled.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- `SubmitDiagnosis._check_supervisor` in `backend/apps/diagnosis/application/services.py` (the rule: role supervisor, the diagnosis' clinic in `supervisor_clinic_ids`, not the student)
- `supervisors_of_clinic` in `backend/apps/referrals/application/services.py` (the same list, for notifications)
- `ApiDiagnosisRepository.supervisors` in `mobile/lib/features/student/diagnosis/model/diagnosis_repository.dart` (returns null today)

## In scope

- A read-only endpoint through a query service: id and name of every supervisor the submit rule accepts, for a diagnosis of the student (another student's is 404)
- `docs/openapi.yaml`, `docs/contracts.md` and the shared mobile model
- `ApiDiagnosisRepository.supervisors` reads it instead of returning null

## Out of scope

Any change to the submit rule itself; the offline draft (P2.4e).

## Dependencies

- T-5ZZN6SM9CE9M2 (P2.4d Diagnosis wizard: the eight F1 steps and submit)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

To be confirmed at clarify: `backend/apps/diagnosis/`, `docs/openapi.yaml`, `docs/contracts.md`, `mobile/lib/shared/models/`, `mobile/test/shared/models/`, `mobile/lib/features/student/diagnosis/model/`, `mobile/test/features/student/diagnosis/`

## Implementation steps

1. 

## Required tests

- Backend: the owner reads the list; another student gets 404; other roles are refused; the list holds exactly the supervisors submit accepts
- Mobile: the repository reads the list; the review step offers it

## Acceptance criteria

- A student submits a diagnosis from the app to a supervisor chosen from the server's list

## Checks

- `make test`
- `make lint`
- `make schema`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/diagnosis test/shared/models`

## Evidence

N/A
