# T-D1V5PPTV1C4DN: Assign and transfer patients on the dashboard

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

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

DB-21; SV-03; SV-09; US-10; US-17

## Objective

A supervisor can assign a waiting patient and transfer a patient on the dashboard, as in the app.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- On the diagnosis queue, 'Assign' on a waiting row: choose a student of the clinic's courses, with their progress (part of gap G8)
- On a patient's page, 'Transfer to another student': choose the new student, the old one when several have the patient, and write the reason
- Both use the services the app uses

## Out of scope

- Creating a referral and seating students: their own task
- Any change of the rules

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/patients/
- backend/locale/
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md

## Implementation steps

1. The students to choose from, in a query. 2. The two pages. 3. Arabic. 4. Documents.

## Required tests

A supervisor assigns and transfers; the choices hold only the students the service accepts; a refusal of the service shows on the form; other roles and other clinics' supervisors are refused; the pages open in Arabic.

## Acceptance criteria

- A waiting patient assigned on the dashboard appears in the student's list and the student is told
- A transfer on the dashboard moves the open cases and asks for a reason

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn

## Evidence

2026-12-27 and 28, structured records in `tri/evidence/T-D1V5PPTV1C4DN-20261227.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
- After the branch was put on top of the merged T-4XBGHK2C8BWG1, the tests of patients, the seating queries and the
  contracts were run again and passed.

The new tests failed before the code was written (the new names did not exist). The pages are opened by the tests
in Arabic and English; nobody looked at them in a browser. No app code changed, so the app tests were not run.
