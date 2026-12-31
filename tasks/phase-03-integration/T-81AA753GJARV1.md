# T-81AA753GJARV1: New look: login, notifications, account and unsent work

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

US-01; US-02

## Objective

Login, notifications, the account page and unsent work match the approved design.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- The login, password, role choice, notifications, account and unsent work pages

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

- `mobile/lib/features/auth/`
- `mobile/lib/features/notifications/`
- `mobile/lib/features/profile/`
- `mobile/lib/features/unsent/`
- `mobile/l10n/auth/`
- `mobile/test/features/`
- `mobile/lib/app.dart`
- `mobile/lib/core/router/role_picker_view.dart`
- `mobile/lib/core/theme/app_theme.dart`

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

Run on 31 December 2026 in this worktree. `tri evidence` is not recorded: tri refuses to claim this task while T-1NR5XN4EPZDDW and
T-1TQFG1A368JNX, whose files overlap, are open.

- `flutter analyze`: no issues.
- `flutter test`: 1,834 passed, none failed.
- Pictures of the login, a wrong password, the new password, the role choice, the account and the notifications in Arabic and English at
  360 x 740 were looked at: no text is cut off. The unsent work and sensor pages keep their layout and take the look from the theme.
- Not checked: a real phone.
