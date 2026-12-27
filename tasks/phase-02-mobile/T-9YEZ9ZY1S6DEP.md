# T-9YEZ9ZY1S6DEP: Taking a chair out of service fails after the save

## Status

In Progress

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

N/A
