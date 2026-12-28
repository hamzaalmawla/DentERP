# T-869HSYS0FMBTM: P2.12b Open book design: student home, case and step screens

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (built by Zainab)

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

ST-02, ST-08, ST-09, NFR-09

## Objective

The student home, the case and the step screens have the layout agreed in the "Open book" design: today's session in
the header, returned work first in the list with one clear button, and the steps of a case readable at a glance.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions, 2026-12-28 "Open book"](../../docs/decisions.md)
- [SRS, ST-02, ST-08, ST-09](../../docs/SRS.md)

## In scope

- Student home: session panel in the header, returned cards with the supervisor's note and a button, grouped lists
- Case: patient in the header, progress bar, grouped steps, the next step's button
- Step: patient in the header, the supervisor's note, note and images in cards
- Shared widgets these need, for the screens that follow

## Out of scope

- Any change to the API, the view models' behaviour or the wording of existing texts
- The other screens

## Dependencies

- T-76WGM4A2GXPNN (P2.12a Open book design: colours, font, header and shared widgets)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/widgets/`
- `mobile/lib/core/theme/book_pages_border.dart`
- `mobile/lib/features/profile/view/signed_in_title.dart`
- `mobile/lib/features/student/home/`
- `mobile/lib/features/student/cases/`
- `mobile/l10n/student/home/`
- `mobile/l10n/student/cases/`
- `mobile/test/shared/widgets/`
- `mobile/test/features/student/home/`
- `mobile/test/features/student/cases/`
- `mobile/test/core/router/`
- `docs/decisions.md`

## Implementation steps

1. Shared widgets
2. Student home
3. Case and step

## Required tests

- Every item of ST-02 and ST-08 is still on its screen, in Arabic and English
- The button of the case opens the returned step first, else the next step to send, else is not shown
- Nothing overflows on a 360 pixel phone with large text

## Acceptance criteria

- All tests above and the whole mobile suite pass
- The screens are checked in Arabic on a phone

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
