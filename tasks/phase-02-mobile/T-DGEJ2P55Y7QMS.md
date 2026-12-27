# T-DGEJ2P55Y7QMS: Create a referral on the dashboard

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

N/A
