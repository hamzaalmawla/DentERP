# T-24AJ9M8AD7BSN: P1.17 Patient and student names on referral cards and the transfer screen

## Status

Done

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
- `mobile/lib/shared/models/referrals.dart`
- `mobile/lib/shared/models/referrals.freezed.dart`
- `mobile/lib/shared/models/referrals.g.dart`
- `mobile/lib/shared/models/patients.dart`
- `mobile/lib/shared/models/patients.freezed.dart`
- `mobile/lib/shared/models/patients.g.dart`
- `mobile/lib/features/supervisor/referrals/view/referrals_view.dart`
- `mobile/lib/features/supervisor/transfer/model/patient_transfer.dart`
- `mobile/lib/features/supervisor/transfer/view/patient_transfer_view.dart`
- `mobile/l10n/supervisor/referrals/referrals_ar.arb`
- `mobile/l10n/supervisor/referrals/referrals_en.arb`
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

Structured evidence: `tri/evidence/T-24AJ9M8AD7BSN-20261221.md`. Latest runs: `backend-test` exit 0, `lint` exit 0, `schema` exit 0, `makemigrations-check` exit 0, `mobile-analyze` exit 0, `mobile-test` exit 0.

- `backend-test`: the full pytest suite against PostgreSQL and Redis passed (2400 passed, 53 skipped: tests that need the Garage container or `docs/SRS.md` inside the container), `tests/test_contracts.py` included. New tests: referrals queries (**test_p1_17_referrals_carry_the_patient_name_read_once**: every referral of the inbox named with one `get_patient_summaries` call; **test_p1_17_a_missing_patient_gives_empty_names**; **test_p1_17_no_referral_reads_no_patient**), referrals API (**test_p1_17_referrals_carry_the_patient_name_read_in_one_batch**: the create answer, `GET /referrals/?direction=in` with one and two referrals in the same number of queries, the accept answer, and a supervisor of another clinic still sees nothing), patients queries (**test_p1_17_the_record_names_each_assignments_student** with one `get_users` call; **test_p1_17_a_missing_student_gives_empty_names**), patients API (`GET /patients/{id}/` returns `student_name_ar` and `student_name_en` on each assignment).
- `lint`: `ruff check` and `ruff format --check`, all passed.
- `schema`: `spectacular --validate --fail-on-warn` passed. `docs/openapi.yaml` was regenerated (`make openapi`): only `Referral`, `ReferralAssigned` (`patient_name`, `patient_file_no`) and `Assignment` (`student_name_ar`, `student_name_en`) changed.
- `makemigrations-check`: no changes detected (no model changed).
- `mobile-analyze`: `merge_arb`, `gen-l10n` and `flutter analyze`, no issues found.
- `mobile-test`: the full `flutter test` (1195 tests) passed, the drift check included. New tests: the referral card shows "name · file number" in Arabic RTL and English, and the patient number when the name is empty; the transfer form names the current student from the patient record in Arabic and English, falls back to the other language, and to the student number when both are empty (existing test); `currentStudentsOf` carries the names. Flutter 3.50.2.
- Backend checks ran in their own Docker project (`COMPOSE_PROJECT_NAME=spu-t24aj`, ports 15433/13901/18001).

What was built: `NamedReferralDTO` and `ReferralsQueries.with_patient_names` (one patients read per answer; the list and every action answer use it), `NamedAssignmentDTO` and the named assignments of `PatientQueries.record` (one accounts read), the two serializer pairs, `Referral`/`ReferralAssigned`/`Assignment` models regenerated, the referral card and the transfer form. No facade signature changed; `docs/contracts.md` names the new reads.

Notes:
- Files outside the Expected list: none beyond it. `make` is not installed on this machine, so the checks ran the Makefile's docker compose commands directly.
- Track A review (Hamza): the referrals and patients modules are Track A; the change adds read-only fields and keyword-only facade arguments, no write path.
- Arabic RTL is checked by widget tests; no emulator on this machine, so the Arabic screenshot is left for the developer.
- README "Running everything": nothing new. Status table: P1.17 referral and assignment names done.
- docs/decisions.md: nothing to record.
