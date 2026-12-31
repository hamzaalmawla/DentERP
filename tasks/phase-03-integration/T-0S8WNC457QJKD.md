# T-0S8WNC457QJKD: New look: the supervisor's screens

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
