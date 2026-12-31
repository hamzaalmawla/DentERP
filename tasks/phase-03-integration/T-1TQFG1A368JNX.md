# T-1TQFG1A368JNX: New look: the theme and shared components of every screen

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

US-01; NFR-09

## Objective

Every screen of every role has the approved clean look: white pages, a quiet header, soft blue fills in place of boxes and borders, and large buttons.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- The theme and tokens; the shared rows, cards, notices, empty states and bars
- The header of the main pages in the faculty blue
- The decision in docs/decisions.md

## Out of scope

- New features, API changes and new packages
- Any change to what a role may see or do

## Dependencies

- T-1NR5XN4EPZDDW

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/core/theme/`
- `mobile/lib/shared/widgets/`
- `mobile/lib/core/router/`
- `mobile/lib/features/profile/view/signed_in_title.dart`
- `mobile/test/core/theme/`
- `mobile/test/shared/widgets/`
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

[tri/evidence/T-1TQFG1A368JNX-20261231.md](../../tri/evidence/T-1TQFG1A368JNX-20261231.md): `flutter analyze` is clean and all 1,841 tests
pass. Pictures of the screens of the supervisor and maintenance roles were looked at in Arabic. The two tests removed belong to the book
page edge, which is gone.
