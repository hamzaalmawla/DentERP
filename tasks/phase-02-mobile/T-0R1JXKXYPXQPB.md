# T-0R1JXKXYPXQPB: P1.14 Student read of a patient's diagnoses, referrals and media; course and term names on work cards

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.4, P2.5

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

ST-04 (patient record), ST-07 (work cards: one per course and term); US-12; NFR-06; BR-03

## Objective

A student can read, within their scope, the diagnoses with their plan, the referrals and the photos and X-rays of a patient assigned to them, and `WorkCard` carries the names of its course and term. The patient record (P2.4b) and the work cards list (P2.5a) can then show real data instead of "Not available from the server yet" and card numbers.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- [System design, sections 5, 7 and 8](../../docs/system-design.md)
- Evidence follow-ups in T-0XB4GDRT5NB5Z and T-B9PABZPTK3C5R
- T-24AJ9M8AD7BSN (P1.17): the same way of adding names, read in one batch
- `PatientFile` in `mobile/lib/features/student/patients/model/patient_file.dart`: the record screen already draws `Diagnosis`, `Referral` and `Media` lists

What the API gives a student today: `GET /patients/{id}/` sends the details, alerts and active assignments with names (P1.17); `GET /diagnoses/{id}/` and `GET /media/{id}/` read one record whose id is already known; every `/referrals/` endpoint is for supervisors. Nothing lists a patient's diagnoses, referrals or media. `WorkCard` has only `course_id` and `term_id`, and `/lookups/` has no courses or terms.

## In scope

Three reads for students (`IsStudent`), each in the module that owns the rows. The answer is a plain list, newest first, of the body the API already uses for one row, so no new schema:

- `GET /api/v1/patients/{id}/diagnoses/` (diagnosis): `Diagnosis`, with the plan items and their status
- `GET /api/v1/patients/{id}/referrals/` (referrals): `Referral`, with its status
- `GET /api/v1/patients/{id}/media/` (media): `Media`, without links; `GET /media/{id}/` gives the signed links

The scope is the one of section 8 and of the existing query services, not a new rule:

- The patient must be in the student's scope (`PatientsFacade.can_read_patient`: an active assignment, BR-03), else 404, also for a missing patient and for a student who treated the patient before
- Diagnoses: the rule of `DiagnosisQueries.covers`: those the student wrote in any status, and the approved ones. Another student's draft, submitted or returned diagnosis is left out
- Referrals: every referral of the patient (ST-04)
- Media: exactly the attached files `GET /media/{id}/` lets the student open. An upload not attached to a record yet is not part of the patient's record and is left out, also for its uploader

`WorkCard` (in `GET /workcards/` and `GET /workcards/{id}/`) gets `course_name_ar`, `course_name_en` and `term_name`; a term has one name. Empty strings when the course or term cannot be read.

No query per row. For that:

- `DiagnosisFacade.readable_diagnoses(actor, ids)`, `WorkcardsFacade.readable_cases(actor, ids)` and `readable_steps(actor, ids)`: the ids the actor may read, the batch form of `can_read_...` and the same rule in one place
- `AcademicsFacade.get_courses(ids)`: the active courses by id, in one read

Also: `docs/openapi.yaml`, `docs/contracts.md`, the endpoint table and section 8 of `docs/system-design.md`, `docs/decisions.md`, README, and the shared mobile model `WorkCard` with the test bodies that build one (the drift check requires it).

## Out of scope

- Any write path
- The mobile screens that show the new data: T-D27V3BNSQ5BEW (P2.4g)
- The same lists for supervisors (their patient record is not built)
- Supervisor names on case steps (T-6KQH6HHFN1BH2, P1.18)
- The queries `GET /workcards/` already makes per card for its progress

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/diagnosis/`
- `backend/apps/referrals/`
- `backend/apps/media/`
- `backend/apps/workcards/`
- `backend/apps/academics/application/facade.py`
- `backend/apps/academics/application/ports.py`
- `backend/apps/academics/infrastructure/repositories.py`
- `backend/apps/academics/testing/`
- `backend/apps/academics/tests/`
- `docs/openapi.yaml`
- `docs/contracts.md`
- `docs/system-design.md`
- `docs/decisions.md`
- `README.md`
- `mobile/lib/shared/models/workcards.dart`
- `mobile/lib/shared/models/workcards.freezed.dart`
- `mobile/lib/shared/models/workcards.g.dart`
- `mobile/test/features/student/workcards/workcards_fixtures.dart`
- `mobile/test/features/student/home/student_home_fixtures.dart`
- `mobile/test/core/router/`

## Implementation steps

1. Tests first, module by module: the query service with the fakes, then the repository and the endpoint against PostgreSQL
2. academics: `CourseRepository.get_many`, `get_courses` in the Protocol, service and fake
3. diagnosis: `of_patient` and `summaries` in the repository; one batch rule behind `covers`, `can_read` and `readable`; the query, facade function, view and route
4. workcards: `get_many` for cases and steps; `readable_cases`, `readable_steps`; the names on the card
5. referrals: `find(patient_id=...)`, the student's read, view and route
6. media: `of_patient` in the repository, the query on the batch facade functions, view and route
7. Export `docs/openapi.yaml`; update the documents
8. `WorkCard` in the shared mobile models and the bodies of its tests

## Required tests

- Each of the three endpoints: a student with an active assignment reads the list; another student, a student whose assignment ended, and a missing patient get 404; supervisor, technician, reception and management are refused (403); no token is 401; an empty list when there is nothing
- Diagnoses: my own draft is listed; another student's draft, submitted or returned one is not; approved ones are; newest version first; plan items carry their status
- Referrals: every status, newest first, only of this patient, with the patient's name read once
- Media: the list is exactly the attached files that `GET /media/{id}/` opens, for a diagnosis, a case and a step; a step of another student's case, another patient's file and an unattached upload are left out
- `readable_...` agrees with `can_read_...` for every role
- The number of queries of each list, and of the names on the work cards, does not grow with the rows
- Work cards: the names on the list and on the card; empty strings for a course or term that cannot be read
- `tests/test_contracts.py`, `tests/test_openapi_export.py` and the mobile drift check pass

## Acceptance criteria

- A student gets everything ST-04 lists for a patient assigned to them, and nothing of any other patient
- No role reads more than before, except a student the three lists
- A work card names its course and term (ST-07)
- No migration, no write path, no query per row in what this task adds
- Backend tests, ruff, the schema build and the mobile tests pass

## Checks

- `make test`
- `make lint`
- `make schema`
- `python manage.py makemigrations --check`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

Captured in `tri/evidence/T-0R1JXKXYPXQPB-20261222.md`, on Windows with Docker. There is no `make` on this machine, so each check is the command behind its `make` target.

- `make-test`: the whole backend suite against PostgreSQL and Redis, 2469 passed, 53 skipped, no failure. It ran as five pytest processes in one container, each with its own database and Redis numbers, on a throwaway PostgreSQL with `fsync` off. 48 of the skips are the dean's walkthrough leaving out endpoints that are not for the super admin, 4 are empty parameter sets, and one needs the Garage container; that one was run on its own (`GARAGE_INTEGRATION=1`, not captured) and passed
- `make-lint`: `ruff check` and `ruff format --check` clean, 557 files
- `make-schema`: the schema builds and validates; `tests/test_openapi_export.py` finds `docs/openapi.yaml` equal to the code
- `makemigrations-check`: no changes detected
- `flutter-analyze`: no issues found
- `flutter-test`: 1422 passed, with the drift check of the shared models
- The first captures of `make-schema` and `makemigrations-check` have exit status 127: a wrong path in the command, nothing ran. The later ones of the same name are the results

The new tests were written before the code but first run after it, so they were not seen failing.

New tests: `test_student_reads.py` in diagnosis, referrals and media; `test_p1_14_...` and `test_st07_...` in workcards and academics. For each endpoint they cover the student's own patient, another student (404), an ended assignment (404), a missing patient (404), every other role (403), no token (401), and that the number of queries does not grow with the rows.

Not done: nothing was looked at in the app, because no screen shows the new data yet (T-D27V3BNSQ5BEW), and nothing ran on staging.

To review: the student reads the note and the rejection reason of a referral, with the body supervisors get.
