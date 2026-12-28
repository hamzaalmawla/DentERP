# T-1E3GRJH8SWJW4: Tell the students and supervisors when a chair goes out of service

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SYS-03; BR-12; MT-04; MT-07; SV-11

## Objective

The people who planned to use a chair hear at once that it went out of service.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- When a chair goes out of service, for any reason and by any path, a notification to the students planned on it from now until seven days later, to the students sitting there now, and to the clinic's supervisors (gap G10)
- The supervisor's notification opens Clinic today in the app; the student's opens their schedule

## Out of scope

- Moving the students automatically
- Ending the seating of the students who sit there: the supervisor moves them
- A notification when the chair is back

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/scheduling/
- backend/apps/setup/
- backend/apps/notifications/
- backend/apps/maintenance/tests/
- backend/tests/
- backend/locale/
- docs/system-design.md
- docs/contracts.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/lib/features/notifications/
- mobile/test/

## Implementation steps

1. The use case in scheduling, given through its facade. 2. Setup's SetChairStatus calls it after the commit. 3. Texts in both languages. 4. The app opens the right screen. 5. Documents.

## Required tests

A chair goes out by a blocking ticket, by hand and on the dashboard: planned students, seated students and the clinic's supervisors are told once. Not told: the person who did it, other clinics' supervisors, students whose session ended today or is more than seven days away, anyone when the chair was already out or comes back.

## Acceptance criteria

- A planned student and the supervisor get a notification that names the chair and the clinic
- Nobody is told twice for the same chair

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

2026-12-27, structured records in `tri/evidence/T-1E3GRJH8SWJW4-20261227.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
- mobile-analyze: no issues. mobile-tests: all passed.
- After the branch was put on top of the merged T-AKDW19MMXEVE5, the tests of scheduling, setup, notifications,
  maintenance and the contracts were run again and passed.

The new tests failed before the code was written. Not run on a phone, and no push message was sent to one.
