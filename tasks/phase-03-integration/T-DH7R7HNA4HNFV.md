# T-DH7R7HNA4HNFV: Refuse sessions of one clinic whose hours overlap

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

B

## Build prompt

N/A

## Priority

P0

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

DB-04; US-01

## Objective

The setup refuses two active sessions of one clinic, or of one clinic type, whose hours overlap, and says which session is in the way.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Gap G7](../../docs/flows-and-gaps.md)
- [Decisions, setup module (P1.1) and T-0P577Y5C9CHT6](../../docs/decisions.md)
- [Contracts, setup](../../docs/contracts.md)

Seen on 2026-12-27: a clinic accepted 08:30 to 09:15 beside 08:00 to 09:30. The planner no longer
books one student in both (T-0P577Y5C9CHT6), but the setup still accepts such hours.

## In scope

- Creating, changing or activating a session is refused when its hours overlap another active session of the same clinic, or of the same clinic type
- The message names the other session and its hours, in Arabic and English
- Two people saving at the same moment cannot both succeed
- `seed_defaults` stays safe to run again after the sessions were changed by hand

## Out of scope

- Correcting overlapping sessions saved before this change
- Checking saved chair plans again when a session's hours change

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/setup/domain/records.py
- backend/apps/setup/domain/errors.py
- backend/apps/setup/application/services.py
- backend/apps/setup/application/ports.py
- backend/apps/setup/infrastructure/repositories.py
- backend/apps/setup/testing/stores.py
- backend/apps/setup/tests/test_session_hours.py
- backend/apps/setup/README.md
- backend/locale/ar/LC_MESSAGES/django.po
- docs/contracts.md
- docs/decisions.md
- docs/flows-and-gaps.md

## Implementation steps

1. Domain: when two sessions overlap, and the error that names the other one.
2. Services: the check when saving and when activating, under one lock; the seed leaves out a default session whose hours are taken.
3. Arabic text and documents.

## Required tests

With fakes: allowed hours, each kind of overlap, hours that only touch, the session itself, deactivated sessions, activation, clinic beside clinic type, another clinic, who may do it, the seed run again. Against PostgreSQL: the dashboard in both languages, and two saves at the same moment.

## Acceptance criteria

- The dashboard refuses to create, change or activate a session that overlaps another active session of the same clinic or clinic type, and nothing is saved
- The message names the other session and its hours in the page's language
- Sessions that only touch are allowed, and a clinic's own session may overlap one of its clinic type
- Two overlapping sessions saved at the same moment: one is saved
- `seed_defaults` and `seed_demo` still work

## Checks

- backend-tests: pytest
- lint: ruff check and ruff format --check
- migrations: makemigrations --check
- schema: spectacular --validate --fail-on-warn

## Evidence

Structured evidence: `tri/evidence/T-DH7R7HNA4HNFV-20261227.md`. Its first `backend-tests` record failed because the run used the development settings instead of `config.settings.test`; the last one is the result.

- `lint`, `migrations` (none needed), `schema`: clean.
- `backend-tests`: the whole suite in six groups at once, each with its own database and Redis databases, with `docs/` available: 2635 passed, 56 skipped.
- The new tests were seen failing first. By hand, without a record: with the lock removed, both tests of two saves at the same moment fail, three runs out of three.
- By hand, on an empty database: `seed_defaults`, then `seed_demo`, both load; 700 chair assignments, as before.
- In the browser, in Arabic, right to left: 08:30 to 09:15 beside 08:00 to 09:30 is refused under the start time, with the other session and its hours. A session from 15:30, when the last one ends, is saved. Activating a session whose hours were taken is refused with the same message.
