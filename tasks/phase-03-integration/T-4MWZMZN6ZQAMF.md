# T-4MWZMZN6ZQAMF: P3.2c Run the acceptance on staging, RTL pass and targets

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

A and B together

## Build prompt

P3.2

## Priority

P1

## Risk

High

## Assignee

N/A

## Requirements

NFR-09, SV-07, MT-03, DB-22

## Objective

Every story in docs/acceptance-r1.md has been run on staging, every failure has its own task, Arabic RTL is checked on every app and dashboard screen, and the 2-tap approval, 1-minute round and 15-second live board targets are measured.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS](../../docs/SRS.md)

## In scope

- Run the script, record results in docs/acceptance-r1.md
- The PWA on a real iPhone: install it with the Arabic guide, then run the stories of the app, except US-27
- On the same iPhone: the login and an unsent draft survive a restart of the phone and a week without use (left open by T-D71A9AC81HQ76)
- On the same iPhone and network: the first and the next opening before and after the faster build (`docs/pwa-trial.md`, section 6; left open by T-5N8P9S5EEV9PP)
- On the clinic's PC with a real NanoPix export: Nanopix Bridge 1.4.0 marks an image Done within 15 seconds after it was attached on a phone (steps in T-41ZADYAC3D030, which left it open)
- One new tri task per failure

## Out of scope

- Fixing the failures (their own tasks)

## Dependencies

- T-1K470WNNSJ7PX (P3.2a Release 1 acceptance script (docs/acceptance-r1.md))
- T-3RB5HRJYE89PR (P3.2b Flutter integration tests against staging)
- T-56ZAJAV1SY9N4 (P2.11f iPhone notifications and the Arabic install guide)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `docs/acceptance-r1.md`

## Implementation steps

1. Run, record, file tasks

## Required tests

- Results recorded per story, for Android and for the iPhone PWA

## Acceptance criteria

- Acceptance report complete; failures are tasks

## Checks

- N/A (manual run, recorded)

## Evidence

N/A
