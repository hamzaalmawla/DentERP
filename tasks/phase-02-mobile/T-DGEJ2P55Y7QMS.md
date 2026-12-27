# T-DGEJ2P55Y7QMS: Create a referral on the dashboard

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

DB-21; SV-05; US-14; BR-04

## Objective

A supervisor can create a referral on the dashboard, as in the app.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- On an approved diagnosis of the supervisor's clinics, 'Refer to a clinic': choose the plan items that are not referred yet, a treatment clinic, the procedure and a note (part of gap G8)
- The service is the one the app uses

## Out of scope

- Any change of the rules
- Seating students: its own task

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/referrals/
- backend/apps/diagnosis/
- backend/locale/
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md

## Implementation steps

1. The open plan items and the clinics to choose from, in a query. 2. The page, and the button on the diagnosis. 3. Arabic. 4. Documents.

## Required tests

A supervisor creates a referral; only planned items are offered; the clinic's department must fit; a refusal of the service shows on the form; other roles, other clinics and a diagnosis that is not approved are refused; the page opens in Arabic.

## Acceptance criteria

- A referral created on the dashboard appears on the referral board and the receiving supervisors are told

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn

## Evidence

2026-12-27 and 28, structured records in `tri/evidence/T-DGEJ2P55Y7QMS-*.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
- After the branch was put on top of the merged T-D1V5PPTV1C4DN, the tests of referrals, diagnosis, the patients
  pages, the contracts and the import rules were run again and passed.

The new tests failed before the code was written (the new names did not exist). The pages are opened by the tests
in Arabic and English; nobody looked at them in a browser. No app code changed, so the app tests were not run.
