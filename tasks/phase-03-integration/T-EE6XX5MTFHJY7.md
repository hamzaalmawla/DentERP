# T-EE6XX5MTFHJY7: New look: the student's other screens

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

A

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

ST-02; ST-03; ST-04; ST-07; ST-08

## Objective

The student sees on each page only what they need next, in the approved design.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- Today, my patients, the patient, the work card, the case and its steps, the schedule

## Out of scope

- New features, API changes and new packages
- Any change to what a role may see or do

## Dependencies

- T-1TQFG1A368JNX

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/student/`
- `mobile/l10n/student/`
- `mobile/test/features/student/`

## Implementation steps

1. Compare each screen with the approved prototype (student) or its rules (other roles).
2. Change the view, keep the view model and its rules.
3. Check pictures of every screen in Arabic and English.

## Required tests

The existing tests of the area, changed only where the way through the screens changed; new tests for new behaviour.

## Acceptance criteria

- Nothing that could be done before is missing.
- No text is cut off in Arabic or English on a 360 pixel wide phone.
- Everything that is tapped is at least 48 pixels high.

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
