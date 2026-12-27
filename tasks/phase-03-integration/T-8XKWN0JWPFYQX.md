# T-8XKWN0JWPFYQX: Student import runs as a background job and never loses passwords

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

High

## Assignee

Zainab19hm

## Requirements

DB-03; US-03; SYS-04; NFR-05

## Objective

The super admin can import 200 or more new students on the production server, and always gets their one-time passwords, even when the browser is closed or the server stops half way.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions, P1.2 items 3 to 5](../../docs/decisions.md)
- [Contracts, accounts](../../docs/contracts.md)

Found on 2026-12-27 on Gunicorn with its default 30-second limit: 200 new students ended in an
error after 32 seconds with 144 accounts already created, and their passwords were never shown.
Importing again reports those students as already there.

## In scope

- The student import runs in the Celery worker, in small batches; each batch and its progress are saved together or not at all
- A page for one import: progress, result, rejected rows, the new passwords
- The passwords can be shown again until the administrator confirms they are saved, or for 24 hours, without being stored in clear
- An import that stopped can be continued; one that failed says so and the same file can be imported again
- `AccountsFacade.import_students` takes the import's password key; `temporary_passwords` is new

## Out of scope

- The enrollment import: it hashes no passwords and stays in the request
- Printing or sending the passwords

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/academics/**
- backend/apps/accounts/application/**
- backend/apps/accounts/container.py
- backend/apps/accounts/infrastructure/passwords.py
- backend/apps/accounts/testing/fakes.py
- backend/apps/accounts/tests/**
- backend/config/settings/base.py
- backend/locale/ar/LC_MESSAGES/django.po
- docs/contracts.md
- docs/decisions.md
- README.md

## Implementation steps

1. Accounts: derive an import's passwords from the server secret and the import's key.
2. Academics: the `StudentImport` record, the services, the Celery task, the hourly clean-up.
3. The dashboard page, in Arabic and English.
4. Try 200 students on the production image with Gunicorn's default limit.

## Required tests

Every service: the allowed path, each refusal and the permission scope, with fakes. The repository against PostgreSQL: one running import at a time, a batch that fails leaves nothing behind, the clean-up. The page end to end.

## Acceptance criteria

- The upload answers at once and 200 new students are imported in under 1 minute (US-03)
- Every created student's password on the page logs them in
- No password is stored in clear; after the confirmation, or 24 hours, it cannot be shown again
- If the worker stops half way, continuing creates every student once and shows every password
- A second import is refused while one is running
- Only the roles that may import can open the page

## Checks

- backend-tests: pytest
- lint: ruff check and ruff format --check
- migrations: makemigrations --check
- schema: spectacular --validate --fail-on-warn

## Evidence

Structured evidence: `tri/evidence/T-8XKWN0JWPFYQX-20261227.md`.

- `lint`, `migrations`, `schema`: clean.
- `backend-tests`: 2587 passed, 60 skipped. The tests that need `docs/` were run again with the repository mounted (`backend/tests`): 395 passed, 55 skipped, none for a missing document.
- By hand, without a record, on a developer's laptop: Gunicorn started with the production command (3 workers, default 30-second limit), on the development image and settings, with a real Celery worker.
  - 200 new students through the dashboard: the upload answered in 1.2 s, all were imported in 31.5 s. All 200 passwords match their accounts; three were also tried on the login API.
  - The worker killed at 40 of 100 rows: 40 accounts and 40 rows done. Continued from the page: 100 accounts, 100 matching passwords. This was repeated on the final code (with the development server).
  - After "I have saved the passwords" the page no longer shows them.
- The pages were checked in Arabic, right to left, in the browser.

Not done: not run on the production image, nor on a real server.
