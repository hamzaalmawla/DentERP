# T-9YEZ9ZY1S6DEP: Taking a chair out of service fails after the save

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A

## Build prompt

N/A

## Priority

P0

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SYS-03; BR-12; MT-04; MT-07

## Objective

Taking a chair out of service works outside a test: the request succeeds and the people are told.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- The notice added by T-1E3GRJH8SWJW4 reads the chair's students with a row lock after the commit; PostgreSQL refuses that outside a transaction, so the request ends in an error and nobody is told
- A test that runs with real commits, for a ticket, a technician and the dashboard's service

## Out of scope

- Any change of who is told

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/scheduling/
- backend/apps/setup/

## Implementation steps

1. A test with real commits that fails. 2. Read without a lock.

## Required tests

With real commits: a chair goes out of service, the call succeeds, and the seated student and the supervisors have a notification.

## Acceptance criteria

- seed_demo runs to its end on an empty database

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn

## Evidence

2026-12-28, structured records in `tri/evidence/T-9YEZ9ZY1S6DEP-*.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
- The new test runs with real commits. Before the repair it failed with "select_for_update cannot be used
  outside of a transaction".
- `seed_demo` on a new, empty database: before the repair it ended with the same error; after it, it runs to
  its end, and 5 students and 1 supervisor have the notification.

No app code changed, so the app tests were not run.
