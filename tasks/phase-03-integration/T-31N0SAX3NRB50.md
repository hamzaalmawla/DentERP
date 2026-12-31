# T-31N0SAX3NRB50: P3.1j The list of students to seat or assign asks the database once per student

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

A and B together

## Build prompt

P3.1

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

NFR-01, NFR-02; SV-03, SV-05, SV-15

## Objective

The lists of students a supervisor can seat, give a patient to or assign a referral to are read in a fixed number of
queries, however many students are enrolled.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Contracts](../../docs/contracts.md)
- [The load test](../../deploy/loadtest/README.md)

Measured in T-8GN4KZPCEGTA1 on 2026-12-31 with 261 students enrolled: `GET /clinics/{id}/seatable-students/` runs 1,318
queries, 5 for each student. It takes 1.6 seconds on an idle server and 2.2 (median) to 5.9 seconds with 300 users. The other
lists of the app run 3 to 26 queries and take 10 to 65 ms.

`AcademicsFacadeService.eligible_students` (`backend/apps/academics/application/facade.py`) calls
`WorkcardsFacade.progress_of` once for each enrollment, and that reads the card, the course and the counts each time.
The same method serves the students of a queue entry, the candidates of a referral, and the check when a referral is
assigned. The seat list and that check do not use the progress at all. Gunicorn has 3 workers, so three supervisors who
open the list at the same moment stop the system for everyone.

## In scope

- Progress of many enrollments in one call of the workcards facade, used by `eligible_students`
- No progress read where it is not used (seating, the check on assigning a referral)

## Out of scope

- What the lists show, and their order

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/academics/application/facade.py`
- `backend/apps/academics/testing/fakes.py`
- `backend/apps/academics/tests/`
- `backend/apps/workcards/application/facade.py`
- `backend/apps/workcards/application/queries.py`
- `backend/apps/workcards/infrastructure/repositories.py`
- `backend/apps/workcards/testing/fakes.py`
- `backend/apps/workcards/tests/`
- `backend/apps/scheduling/application/queries.py`
- `backend/apps/scheduling/tests/`
- `backend/apps/referrals/application/services.py`
- `backend/apps/referrals/tests/`
- `docs/contracts.md`

## Implementation steps

1. A test against PostgreSQL that counts the queries with 5 and with 50 enrolled students: it fails today.
2. The facade method for many enrollments, with its Protocol, service, fake and contracts.md together.
3. Use it; leave the progress out where nobody shows it.

## Required tests

- The number of queries is the same for 5 and for 50 enrolled students, for the four lists
- Progress and order stay as they are, also for a student with no work card yet

## Acceptance criteria

- `seatable-students` answers within 1 second on a stack with the load test's users
- The existing tests of the four lists pass unchanged

## Checks

- backend-tests: `make test ARGS="apps/academics apps/workcards apps/scheduling apps/referrals apps/patients"`
- lint: `make lint`

## Evidence

N/A
