# T-D90Q2R4AHEKBQ: P1.16 Patient and student names on approval items

## Status

Done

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

Structured evidence: `tri/evidence/T-D90Q2R4AHEKBQ-20261214.md`. Latest runs: `mobile-analyze` exit 0, `mobile-test` exit 0, `backend-test` exit 0, `lint` exit 0, `schema` exit 0, `makemigrations-check` exit 0.

- `backend-test` (`make test`): the full pytest suite against PostgreSQL and Redis, 2394 passed, 53 skipped (the usual skips: Garage, files not mounted in the container). New tests: patients `get_patient_summaries` returns the asked patients by id, leaves out unknown and deactivated ids, and gives `{}` for an empty list (fakes), and the ORM read is one query (PostgreSQL); workcards **test_p1_16_approvals_carry_the_patient_and_student_names** (a step and a diagnosis get the patient's name and file number and the student's Arabic and English names; a missing patient or user gives empty strings; another clinic's supervisor still sees nothing); **test_p1_16_approval_items_carry_names_read_in_one_batch** (`GET /approvals/` returns the four fields, and four items take exactly as many queries as one; the other supervisor still gets `[]`). `tests/test_contracts.py` passes with the new facade function (Protocol, service and fake signatures match).
- `lint` (`make lint`): `ruff check` and `ruff format --check`, all clean.
- `schema` (`make schema`): `spectacular --validate --fail-on-warn`, no warnings. `docs/openapi.yaml` regenerated (`make openapi`): `ApprovalItem` gains `patient_name`, `patient_file_no`, `student_name_ar`, `student_name_en`, required strings.
- `makemigrations-check`: no changes detected (no model changed).
- `mobile-analyze`: `merge_arb`, `gen-l10n`, `flutter analyze`, no issues found.
- `mobile-test`: the full `flutter test` (1012 tests) passed, the drift check included (`ApprovalItem` matches the schema). New view tests: the queue row shows "name · file number" and "Student: name" in Arabic RTL and English LTR, and **test_p1_16_an_item_without_names_shows_the_patient_number** falls back to "Patient no. {id}" with no student line. Flutter 3.50.2.
- SV-04, SV-07: the approvals queue shows the patient's name and file number and the student's name in the app's language (the other language when that one is empty); names are read in one batch per page through `PatientsFacade.get_patient_summaries` and `AccountsFacade.get_users`, never one query per item.
- Arabic RTL is checked by widget tests only; there is no emulator on this machine, so the Arabic screenshot of the queue is left for the developer.

What was built: `PatientsFacade.get_patient_summaries(patient_ids) -> Mapping[int, PatientSummaryDTO]` (Protocol, service, `PatientRepository.summaries` in the ORM adapter and the in-memory store, the fake, docs/contracts.md); `WorkcardsQueries.approvals` fills the names through the patients and accounts facades (new keyword-only constructor ports `patients` and `accounts`); `ApprovalItemDTO` and `ApprovalItemSerializer` gain the four fields; the mobile `ApprovalItem` model and the queue row.

Files outside Expected files (the closest ones the change needs):
- `backend/apps/workcards/container.py` and `backend/apps/workcards/tests/conftest.py`: `WorkcardsQueries` did not hold the patients and accounts facades, so the container and the test fakes pass them.
- `mobile/l10n/supervisor/approvals/approvals_{ar,en}.arb`: two new strings, `approvalsPatient` ("{name} · {fileNo}") and `approvalsStudent` ("Student: {name}" / "الطالب: {name}").
- `mobile/test/features/supervisor/home/supervisor_home_fixtures.dart`: its own `approvalJson` now sends the four fields, which the drift check makes required on the model.

Notes:
- Facade and API change in Track A modules (patients, workcards): for Hamza's review after merge.
- README "Running everything": nothing new (no service, port, command or variable).
- docs/decisions.md: nothing to record (the batch read was approved on 2026-12-14 and is in this task).
