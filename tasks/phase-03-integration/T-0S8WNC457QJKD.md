# T-0S8WNC457QJKD: New look: the supervisor's screens

## Status

In Progress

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

hamzaalmawla

## Requirements

SV-02

## Objective

The supervisor reviews and decides on calm pages in the same design.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- Home, approvals, reviews, referrals, chairs, transfer and fault reports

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

- `mobile/lib/features/supervisor/`
- `mobile/l10n/supervisor/`
- `mobile/test/features/supervisor/`
- `mobile/lib/shared/clinical/`
- `mobile/lib/shared/widgets/decision_buttons.dart`
- `mobile/l10n/shared/clinical/`
- `mobile/test/shared/clinical/`
- `docs/decisions.md`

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

Run on 31 December 2026 in this worktree. The checks were run directly and are not recorded with `tri evidence`.

- `flutter analyze`: no issues.
- `flutter test`: 1,838 passed, none failed.
- Tests of the review, clinic today and the read-only indices were changed to follow the new layout. New ones: the "no" answers open with
  a tap, the teeth open to look at only, and marks stay while another session is shown.
- Pictures of the approvals, review, clinic today, waiting list, referrals, fault report and chairs now were looked at in Arabic, and most of
  them in English: no text is cut off.
- Android emulator with the demo data: the home, approvals, a review with its teeth in 3D, and clinic today. The five sessions of a real
  day broke a name over two lines there; they are now a row that scrolls, with a test.
- Not checked: a real phone.
