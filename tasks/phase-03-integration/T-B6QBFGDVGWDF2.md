# T-B6QBFGDVGWDF2: New look: the diagnosis as a checklist with one thing on each page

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

US-11; US-12; US-13; ST-05; ST-06

## Objective

A student fills form F1 from one checklist that shows what is done and what comes next, one thing on each page.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- The checklist page in place of the menu of steps and the review step
- Medical history one question at a time; mouth and gums one area or tooth at a time
- Every answer, check, draft and submission rule stays as it is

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

- `mobile/lib/features/student/diagnosis/`
- `mobile/lib/shared/clinical/`
- `mobile/l10n/student/diagnosis/`
- `mobile/l10n/shared/clinical/`
- `mobile/test/features/student/diagnosis/`
- `mobile/test/shared/clinical/`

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
