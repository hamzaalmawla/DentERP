# T-D90Q2R4AHEKBQ: P1.16 Patient and student names on approval items

## Status

In Progress

## Specification status

Specified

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

SV-04, SV-07

## Objective

Each item of `GET /approvals/` carries `patient_name`, `patient_file_no` and `student_name_ar` / `student_name_en`, so the supervisor's approvals queue (P2.6c) shows who the work is for and by whom instead of "Patient no. {id}". The names are read in one batch per page, never one query per item.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- Evidence follow-up in T-6CRPYRFRTJZMN

## In scope

- patients facade: a new `get_patient_summaries(patient_ids) -> Mapping[int, PatientSummaryDTO]` (Protocol, service, fake, repository, docs/contracts.md), the batch twin of `get_patient_summary`
- workcards approvals query: fills the names from `patients.get_patient_summaries` and `accounts.get_users` (it already uses both facades); `ApprovalItemDTO` and `ApprovalItemSerializer` gain the four fields (empty string when a record is missing)
- `docs/openapi.yaml` regenerated
- mobile: the `ApprovalItem` model in `mobile/lib/shared/models/workcards.dart` (and its generated files) carries the fields; the queue row shows the patient name and file number and the student name in the app's language, falling back to "Patient no. {id}" when the name is empty

Facade and API change in Track A modules (patients, workcards): the PR says so for Hamza's review after merge.

## Out of scope

- Any write path
- Names on referral cards and the transfer screen (new task "Patient and student names on referral cards and the transfer screen")

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/patients/application/facade.py`
- `backend/apps/patients/application/ports.py`
- `backend/apps/patients/infrastructure/repositories.py`
- `backend/apps/patients/testing/fakes.py`
- `backend/apps/patients/testing/stores.py`
- `backend/apps/patients/tests/test_queries.py`
- `backend/apps/patients/tests/test_repositories.py`
- `backend/apps/workcards/application/dtos.py`
- `backend/apps/workcards/application/queries.py`
- `backend/apps/workcards/api/serializers.py`
- `backend/apps/workcards/tests/test_services.py`
- `backend/apps/workcards/tests/test_api.py`
- `docs/contracts.md`
- `docs/openapi.yaml`
- `mobile/lib/shared/models/workcards.dart`
- `mobile/lib/shared/models/workcards.freezed.dart`
- `mobile/lib/shared/models/workcards.g.dart`
- `mobile/lib/features/supervisor/approvals/view/approvals_queue_view.dart`
- `mobile/test/features/supervisor/approvals/approvals_fixtures.dart`
- `mobile/test/features/supervisor/approvals/approvals_views_test.dart`

The implementer may add the closest test or fake file the project's contract and drift checks need, and says so in the PR.

## Implementation steps

1. Backend tests first: the batch facade function (fakes and PostgreSQL), the approvals query with names, `GET /approvals/` fields and query count
2. Facade function, query, DTO, serializer; contracts.md; regenerate openapi.yaml
3. Mobile model (regenerate with build_runner, restore files that only changed line endings), queue row, view test

## Required tests

- `get_patient_summaries` returns the asked patients by id, skips unknown ids, and works on an empty list
- The approvals query fills patient and student names for diagnoses and steps; a missing patient or user gives empty strings
- `GET /approvals/` returns the four fields for every item, and the number of queries does not grow with the number of items
- The supervisor scope is unchanged (an item outside the supervisor's clinics is still absent)
- `tests/test_contracts.py` passes with the new facade function
- The mobile queue row shows the names in Arabic and English, and falls back to "Patient no. {id}" when they are empty

## Acceptance criteria

- The approvals queue shows the patient's name and file number and the student's name
- No query per item
- Contracts, fakes and openapi.yaml match; the drift check passes
- Backend tests, ruff, the schema build and the mobile tests pass
- Arabic RTL screenshot of the queue (left to the developer when no emulator is available)

## Checks

- `make test`
- `make lint`
- `make schema`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
