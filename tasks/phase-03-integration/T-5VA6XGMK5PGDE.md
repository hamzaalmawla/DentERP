# T-5VA6XGMK5PGDE: P3.1k Many logins at once stop the server for everyone

## Status

In Progress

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

hamzaalmawla

## Requirements

NFR-01, NFR-02, NFR-05

## Objective

When a whole class logs in at the start of a session, the others can go on working, and nobody waits 10 seconds.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [The load test](../../deploy/loadtest/README.md)

Measured in T-8GN4KZPCEGTA1 on 2026-12-31, the server and the load on one PC, the stack on 4 of its CPUs:

- Checking a password (PBKDF2, 1,000,000 rounds, Django's default) takes about 0.6 s of one CPU. The web service has 3 workers
  that do one thing at a time (`--workers 3` in `backend/Dockerfile`), so it checks about 5 passwords a second and does nothing
  else meanwhile. The login limit allows 300 a minute from one address, which is as much as the server can do.
- 100 students who log in within 10 seconds: no failures, a login takes 6.3 s in the middle and 11.5 s at worst, and every
  other request waits up to 10 s as well.
- When all 300 logged in within 150 s on a busy PC, half of the logins ran into the 60 s limit. A phone whose refresh gets no
  answer has lost its session, because the token was already used, and it must log in again: more logins at the worst moment.
- **Threads alone did not help.** With 3 workers of 4 threads the same burst took 7.9 s in the middle and 15.9 s at worst. The PC
  was somewhat busier in that run, so repeat it before deciding.

## In scope

- A decision, in `docs/decisions.md`, between: more workers for the CPUs of the real server; a cap on how many passwords are
  checked at once, so that a worker stays free for the rest; a separate service for logins; Argon2, which NFR-05 allows
- The change, and the number of workers as a setting in `deploy/.env.example`

## Out of scope

- Fewer hashing rounds than Django's default, or a higher login limit
- The list of T-31N0SAX3NRB50

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/Dockerfile`
- `deploy/docker-compose.prod.yml`
- `deploy/.env.example`
- `deploy/README.md`
- `docs/decisions.md`

## Implementation steps

1. Run the load test with `-e MODE=burst` for each option, on staging if it exists; then decide and change.

## Required tests

- The load test with `-e MODE=burst`, before and after

## Acceptance criteria

- While 100 students log in within 10 seconds, 95% of the other requests are answered within 1 second, and no login fails
- The login limits and the hashing strength are not lower than today

## Checks

- load-test: `deploy/loadtest/load.js` with `MODE=burst` against the production stack

## Evidence

N/A
