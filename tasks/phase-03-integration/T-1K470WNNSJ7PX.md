# T-1K470WNNSJ7PX: P3.2a Release 1 acceptance script (docs/acceptance-r1.md)

## Status

Done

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

Low

## Assignee

worker-3

## Requirements

All Release 1 stories

## Objective

docs/acceptance-r1.md lists, for every Release 1 story, the steps to run it on staging with the demo users in the app and the dashboard and the expected result from SRS section 7.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS](../../docs/SRS.md)
- [Build prompts, Phase 3](../../docs/build-prompts.md)

## In scope

- Stories US-01–US-04, US-07 (clinical), US-08, US-09–US-21, US-22 (F6/F18, F8), US-24–US-27

## Out of scope

- Running them (P3.2c)

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `docs/acceptance-r1.md`

## Implementation steps

1. Write one section per story

## Required tests

- Every story in scope has steps and an expected result

## Acceptance criteria

- Document reviewed by both developers

## Checks

- N/A (document)

## Evidence

- `stories-listed` (exit 0): every story in scope is named in `docs/acceptance-r1.md`: US-01, US-02,
  US-03, US-04, US-07, US-08, US-09 to US-21, US-22, US-24, US-25, US-26, US-27. No story in the list
  is marked deferred by SRS section 7 or build-prompts section 1, so the list was not changed.
- `sections-complete` (exit 0): 24 story sections, each with numbered steps and an expected result
  (headers=24 steps=24 expected=24).
- Notes: US-07 is run on Endodontics clinical steps (labs deferred); US-22 covers F6/F18 and F8 with
  Excel export only (F9 and PDF deferred); US-05, US-06 and US-23 are listed as not in the script.
  US-27 is not yet in SRS section 7 on `main` (it comes with SRS 1.3 in P1.13, T-BYZYVAW08R03S), so
  its expected result is taken from project-status.md and the P1.13 / P2.10 task descriptions and
  marked to be replaced. Staging URL, app build, push setup, Nanopix Bridge PC and the staging reset
  command are written "To be confirmed".
- Not done here: the review by both developers (acceptance criterion) and running the script (P3.2c).
