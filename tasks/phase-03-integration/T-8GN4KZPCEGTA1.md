# T-8GN4KZPCEGTA1: P3.1h Load test with 300 users and a backup and restore drill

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

Zainab19hm

## Requirements

NFR-01, NFR-02, NFR-04

## Objective

It is known, from measurements on the production stack, how it answers 300 logged-in users at once, and whether a
backup made as the runbook says brings the database and the photos back. Neither was ever tried
([flows-and-gaps.md, section 5](../../docs/flows-and-gaps.md)).

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Runbook: First setup, Backup, Restore](../../deploy/README.md)
- [SRS: NFR-01, NFR-02, NFR-04](../../docs/SRS.md)
- [Flows and gaps, sections 4 and 5](../../docs/flows-and-gaps.md)

There is no staging server yet, so this runs on a developer's PC, with demo data only. The PC runs the load and the
server together: the numbers are indicative and are measured again on staging (T-DEMJ96XJNZTEG).

## In scope

- The production stack on this PC, with generated secrets, its own names and a self-signed certificate
- A load test of 300 different logged-in users, by role: students, supervisors, technicians, reception, and screens
  that show the live chair board; reads and writes, at the pace of a person using the app
- The login limits as they are: nothing is raised or switched off for the test
- A backup to a local rclone target that stands for the storage away from the server, and its restore into a second
  stack, compared row by row count and photo by photo checksum
- A wrong key, a missing key, a missing target and a target that cannot be reached
- Mistakes of the runbook found on the way

## Out of scope

- Fixing what the tests find in the code: each problem becomes its own task
- A real server, a real certificate, real off-server storage, 20,000 patients and 500,000 photos

## Dependencies

- T-6Z12RDTAD8B6H (P3.1b)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `deploy/loadtest/load.js`
- `deploy/loadtest/make_users.py`
- `deploy/loadtest/README.md`
- `deploy/README.md`
- `docs/flows-and-gaps.md`
- `docs/decisions.md`
- `tasks/phase-03-integration/`

## Implementation steps

1. Start the stack as the runbook says and note where the runbook is wrong.
2. Make 300 users, write the load script, run it, record times, errors, CPU and memory.
3. Back up, restore into a second stack, compare; then the failure cases.
4. Correct the runbook, update section 5, file a task for each problem.

## Required tests

The load run and the restore are the tests.

## Acceptance criteria

- 300 different users are logged in and active at the same time for at least 5 minutes, with the login limits
  unchanged; response times by kind of request, errors, CPU and memory are recorded and compared with NFR-01 and NFR-02
- A backup restored into a second stack has the same number of rows in every table and the same checksum for every
  photo, and the second stack answers a login and shows a photo
- With a wrong key, without a key, without a target and with a target that cannot be reached, nothing is lost or
  overwritten, and the message says what is wrong; if not, there is a task for it
- The runbook is right for every command used
- What still needs the real server is written down

## Checks

- load-test: `deploy/loadtest/load.js` in k6 against the production stack
- restore-drill: row counts and photo checksums of both stacks
- validate: `node ~/.tri/scripts/tri.mjs validate`

## Evidence

N/A
