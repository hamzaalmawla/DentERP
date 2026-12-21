# T-24AJ9M8AD7BSN: P1.17 Patient and student names on referral cards and the transfer screen

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.7

## Priority

P2

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-05, SV-06; US-14, US-15

## Objective

Every referral the API returns (`GET /referrals/` and the create, accept, reject and assign answers) carries `patient_name` and `patient_file_no`, and each active assignment of `GET /patients/{id}/` carries `student_name_ar` and `student_name_en`. The referral cards (P2.7b) then show the patient's name and file number, and the transfer form (P2.7c) shows the current student's name, instead of "Patient no. {id}" / "Student no. {id}". The names are read in one batch per request through the existing facades `patients.get_patient_summaries` (P1.16) and `accounts.get_users`, never one query per item.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- T-D90Q2R4AHEKBQ (P1.16, the same change for approval items: `WorkcardsQueries._with_names`)
- Evidence gaps noted in T-B71DJ9P10FG64 and T-11D8XZTHNZPMW

## In scope

- referrals: `NamedReferralDTO(ReferralDTO)` with `patient_name` and `patient_file_no`; `ReferralsQueries.with_patient_names(referrals)` fills them with one `get_patient_summaries` call (empty strings when the patient is missing); `referrals()` returns named referrals and the action views name the referral they answer with; `ReferralSerializer` gains the two fields; `ReferralsQueries` takes the patients facade (keyword-only, like P1.16), passed by the container and the test fakes
- patients: `NamedAssignmentDTO(AssignmentDTO)` with `student_name_ar` and `student_name_en`; `PatientQueries.record` fills them with one `accounts.get_users` call; `AssignmentSerializer` gains the two fields; `PatientQueries` takes the accounts facade (keyword-only), passed by the container and the test fakes
- `docs/openapi.yaml` regenerated; no facade signature changes, so `docs/contracts.md` only notes the new read
- mobile: the `Referral`, `ReferralAssigned` and `Assignment` models carry the fields (regenerated); the referral card shows "name · file number" and the transfer form the student's name in the app's language (the other language when that one is empty), falling back to "Patient no. {id}" / "Student no. {id}" when empty; every mobile fixture that builds these objects sends the fields (the drift check makes them required)

Facade users and API change in Track A modules (referrals, patients): the PR says so for Hamza's review after merge.

## Out of scope

- Any write path
- Approval items (P1.16)
- Names anywhere else (supervisor home referral rows show no patient today)

## Dependencies

- T-D90Q2R4AHEKBQ

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/referrals/application/dtos.py`
- `backend/apps/referrals/application/queries.py`
- `backend/apps/referrals/api/serializers.py`
- `backend/apps/referrals/api/views.py`
- `backend/apps/referrals/container.py`
- `backend/apps/referrals/tests/conftest.py`
- `backend/apps/referrals/tests/test_queries.py`
- `backend/apps/referrals/tests/test_api.py`
- `backend/apps/patients/application/dtos.py`
- `backend/apps/patients/application/queries.py`
- `backend/apps/patients/api/serializers.py`
- `backend/apps/patients/container.py`
- `backend/apps/patients/tests/conftest.py`
- `backend/apps/patients/tests/test_queries.py`
- `backend/apps/patients/tests/test_api.py`
- `docs/contracts.md`
- `docs/openapi.yaml`
- `mobile/lib/shared/models/referrals.dart`, `referrals.freezed.dart`, `referrals.g.dart`
- `mobile/lib/shared/models/patients.dart`, `patients.freezed.dart`, `patients.g.dart`
- `mobile/lib/features/supervisor/referrals/view/referrals_view.dart`
- `mobile/lib/features/supervisor/transfer/model/patient_transfer.dart`
- `mobile/lib/features/supervisor/transfer/view/patient_transfer_view.dart`
- `mobile/l10n/supervisor/referrals/referrals_{ar,en}.arb`
- `mobile/test/features/supervisor/referrals/`
- `mobile/test/features/supervisor/transfer/`
- `mobile/test/features/supervisor/home/supervisor_home_fixtures.dart`
- `mobile/test/features/student/patients/patients_fixtures.dart`

The implementer may add the closest test or fake file the contract and drift checks need, and says so in the PR.

## Implementation steps

1. Backend tests first: the named referrals and assignments in the query services (fakes), `GET /referrals/`, an action answer and `GET /patients/{id}/` fields and query counts
2. DTOs, queries, serializers, views, containers; contracts.md; regenerate openapi.yaml
3. Mobile models (build_runner; restore files that only changed line endings), fixtures, the referral card and the transfer form, view tests

## Required tests

- The referrals query names every referral of the page with one patients read; a missing patient gives empty strings; the scope is unchanged
- `GET /referrals/` returns the two fields for every item and its number of queries does not grow with the number of referrals; the accept answer carries the names too
- The patient record names each active assignment's student with one accounts read; a missing user gives empty strings
- `GET /patients/{id}/` returns the two fields on each assignment
- `tests/test_contracts.py` and the mobile drift check pass
- The referral card shows the patient name and file number, and the transfer form the student's name, in Arabic and English; both fall back to the number when the names are empty

## Acceptance criteria

- Referral cards show the patient's name and file number; the transfer form shows the current student's name
- No query per item
- Contracts, fakes and openapi.yaml match; the drift check passes
- Backend tests, ruff, the schema build and the mobile tests pass
- Arabic RTL screenshot (left to the developer when no emulator is available)

## Checks

- `make test`
- `make lint`
- `make schema`
- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
