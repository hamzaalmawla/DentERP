# T-16J7XK4FFPDXZ: New look: the maintenance screens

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

US-19; US-20

## Objective

Maintenance staff do rounds and tickets on calm pages in the same design.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- Clinics, chairs, rounds and tickets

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

- `mobile/lib/features/maintenance/`
- `mobile/l10n/maintenance/`
- `mobile/test/features/maintenance/`
- `mobile/l10n/supervisor/report_fault/`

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
- `flutter test`: 1,837 passed, none failed. New: a ticket on a chair's page opens with its history and the chair loads again after it.
- Pictures of the clinics, a chair, the round, the tickets and one ticket were looked at in Arabic, and the clinics and a chair in English:
  no text is cut off.
- The Arabic texts of the round and the fault report now say "بلاغ" for a ticket, as the other pages do.
