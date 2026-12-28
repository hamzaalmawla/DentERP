# T-869HSYS0FMBTM: P2.12b Open book design: student home, case and step screens

## Status

Done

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

Structured evidence: `tri/evidence/T-869HSYS0FMBTM-20261228.md` (28 Dec 2026, Flutter 3.50.2).

- `l10n`: passed; the new texts are in Arabic and English.
- `analyze` (`flutter analyze`): no issues.
- `tests-1-of-2`, `tests-2-of-2` (`flutter test`, the whole suite in two shards): the first run had one failure, the
  wizard's test of the alert banner's colour. The banner was changed, not the test; the rerun passed 880 + 810 = 1,690
  tests.
- On a real phone (Android 13) in Arabic, as a demo student against the local server: the home without a session today,
  a case with 7 steps and its next step. Nothing was sent.
- Rendered from the real widgets and looked at, because the phone's data has none: a session today, two sessions, and
  returned items on the home, the case and the step.

Changes to existing tests: the session's name, times, clinic and chair are looked for in the header panel; the order
test now says that returned items come first under today's session (docs/decisions.md); the case's header has the
patient's name; the alert banner's icon is 32 pixels from the screen's edge instead of 16. No test was removed.

Notes for the pull request:
- `PatientAlertBanner` changed for every patient screen, the supervisor's too.
- The texts `studentHomeSession` and `studentHomeClinicChair` were no longer used and are removed.
- The bell in the mockup's header was left out: the Notifications tab shows the same count on the same screen.
- README: no change.
