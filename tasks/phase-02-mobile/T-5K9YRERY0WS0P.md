# T-5K9YRERY0WS0P: P1.19 List a diagnosis clinic's supervisors for the student who submits (ST-06)

## Status

Done

## Specification status

Specified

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

Zainab19hm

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

- `GET /api/v1/diagnoses/{id}/supervisors/` (`IsStudent`): a plain list, not paginated, of `{id, name_ar, name_en}` for exactly the supervisors `POST /diagnoses/{id}/submit/` accepts, by Arabic name. Only the student who wrote the diagnosis reads it, in any status; for anybody else's diagnosis, or a missing one, 404; for another role 403. Both names are sent, as the other endpoints that name people do (`Candidate`, `SeatableStudent`)
- One place for the rule: `backend/apps/diagnosis/application/reviewers.py`, used by `SubmitDiagnosis` and by the list
- `docs/openapi.yaml`, the endpoint table of `docs/contracts.md` and of `docs/system-design.md`, `docs/decisions.md` (an endpoint the design did not list), README (P1.4 row)
- The shared mobile model `DiagnosisSupervisor`
- `DiagnosisRepository.supervisors(diagnosisId)` reads the list; it is never null any more, so the "not available from the server yet" text goes. An empty list says that nobody can review the diagnosis and what to do, and Submit stays disabled

## Out of scope

Any change to the submit rule itself; the offline draft (P2.4e); the wizard's routes (P2.4f). `DiagnosisFacade` does not change: no other module needs the list.

## Dependencies

- T-5ZZN6SM9CE9M2 (P2.4d Diagnosis wizard: the eight F1 steps and submit)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/diagnosis/application/reviewers.py`
- `backend/apps/diagnosis/application/dtos.py`
- `backend/apps/diagnosis/application/queries.py`
- `backend/apps/diagnosis/application/services.py`
- `backend/apps/diagnosis/container.py`
- `backend/apps/diagnosis/api/`
- `backend/apps/diagnosis/tests/`
- `docs/openapi.yaml`
- `docs/contracts.md`
- `docs/system-design.md`
- `docs/decisions.md`
- `README.md`
- `mobile/lib/shared/models/`
- `mobile/test/shared/models/`
- `mobile/lib/features/student/diagnosis/`
- `mobile/test/features/student/diagnosis/`
- `mobile/l10n/student/diagnosis/`

## Implementation steps

1. Backend tests: the query service with the fakes, then the endpoint against PostgreSQL
2. Move the rule of `SubmitDiagnosis._check_supervisor` to `reviewers.py` unchanged; add `DiagnosisReviewerQueries`, the DTO, the serializer, the view and the route
3. Export `docs/openapi.yaml`; update the documents
4. `DiagnosisSupervisor` in the shared models and the drift check's registry
5. Repository, provider and review step; the empty-list text in Arabic and English

## Required tests

- Backend: the owner reads the list; another student gets 404, also one who treats the patient; a missing diagnosis is 404; other roles are refused; every listed supervisor is accepted by submit and every user left out is refused; the student who also holds the supervisor role is left out (BR-07); an empty list when the clinic has no supervisor
- Mobile: the repository reads the list by diagnosis; the model matches the schema; the review step offers the names in the app's language and Submit is available; an empty list shows its message and Submit stays disabled

## Acceptance criteria

- A student submits a diagnosis from the app to a supervisor chosen from the server's list
- The list and the submit check use the same rule, so they cannot differ
- Another student's diagnosis is 404 and other roles are refused

## Checks

- `make test`
- `make lint`
- `make schema`
- `python manage.py makemigrations --check`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/student/diagnosis test/shared/models`
- `cd mobile && flutter test`

## Evidence

Structured evidence: `tri/evidence/T-5K9YRERY0WS0P-20261222.md`. There is no `make` on this machine, so the Makefile's commands were run directly with Docker Compose. All on the code commit of this branch:
- `backend-tests` exit 0: 2417 passed, 50 skipped, the 2467 collected, in five parallel parts with a database each. The file also holds one `backend-tests` with exit 1: eight containers and the Flutter tests ran together, and `test_seed_demo.py::test_demo_data_is_allowed_in_development_and_staging_only[config.settings.prod-False]` hit its own 60 second limit; it passed in the run above with no code change.
- `lint` exit 0 (ruff check and format), `schema` exit 0, `makemigrations` exit 0 (no changes).
- `analyze` exit 0 (no issues), `feature-tests` exit 0 (336 tests), `full-test` exit 0 (1357 tests), with Flutter 3.50.2.

What was built:
- `GET /api/v1/diagnoses/{id}/supervisors/`: `{id, name_ar, name_en}` of the supervisors submit accepts, by Arabic name. The diagnosis' student only: another student gets 404, also one who treats the patient; other roles 403.
- `backend/apps/diagnosis/application/reviewers.py` holds the rule for both the list and `SubmitDiagnosis`. A test submits to every user in turn and compares the ones accepted with the list.
- In the app, `DiagnosisRepository.supervisors(diagnosisId)` reads the list. The review step offers the names in the app's language (the other name when one is empty) and Submit is available. With an empty list it says that the clinic has no supervisor yet and what to do, and Submit stays disabled.
- No facade changed. No new backend text needs a translation.

Not done: the app was not run against a live server, and no emulator screenshot in Arabic was taken (no Android emulator on this machine); both are left for the developer once the wizard has a route (P2.4f). The Arabic review step is covered by widget tests only.
