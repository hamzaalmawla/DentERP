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
- `mobile/lib/core/router/`
- `mobile/lib/shared/widgets/`
- `mobile/lib/features/profile/view/`
- `mobile/lib/features/notifications/view/`
- `mobile/lib/features/supervisor/`
- `mobile/lib/features/maintenance/`
- `mobile/l10n/core/router/`
- `mobile/test/core/router/`
- `mobile/test/features/`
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

Run on 31 December 2026 in this worktree. `tri evidence` is not recorded: tri refuses to claim this task while T-1NR5XN4EPZDDW and
T-1TQFG1A368JNX, whose files overlap, are open.

- `flutter analyze`: no issues.
- `flutter test`: 1,834 passed, none failed. 12 fewer than before: the tests of the notifications on the home and of the notifications and
  account tabs went with those parts. Opening a notification and the unread count are tested on the icons and the notifications page.
- Pictures of every student page in Arabic and English at 360 x 740 were looked at: no text is cut off.
- After the test run only formatting changes in 28 files were taken back; the next full run covers that.
- Not checked: a real phone.

The navigation of the supervisor and maintenance changed here too, because all roles share the shell.
