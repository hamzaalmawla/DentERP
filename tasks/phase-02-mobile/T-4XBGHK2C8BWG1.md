# T-4XBGHK2C8BWG1: Warn when a student is seated outside their course or a chair gets too many

## Status

In Progress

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

SV-15; BR-15; BR-05; US-26

## Objective

A supervisor who seats a student outside the plan sees it before confirming.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- In the app's seating screen, a warning when a chosen student is not enrolled in a course of the clinic, and when more students are chosen than their course allows per chair (gap G15)
- The course's number of students per chair in the list of students that can be seated

## Out of scope

- Refusing the seating: the limit of three students stays (BR-15)
- The chair distribution, which checks both already

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/scheduling/
- docs/openapi.yaml
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/lib/shared/models/scheduling.dart
- mobile/lib/shared/models/scheduling.freezed.dart
- mobile/lib/shared/models/scheduling.g.dart
- mobile/lib/features/supervisor/chairs_now/
- mobile/l10n/supervisor/
- mobile/test/

## Implementation steps

1. The number in the API. 2. The warnings in the app. 3. Documents.

## Required tests

The API gives the number of the student's course in this clinic, the largest when there are several, and nothing for a student of no course here. The app warns for a student of no course, for two students when the course allows one, for both at once, and not otherwise; seating still works with a warning.

## Acceptance criteria

- A student of no course in the clinic is seated only after the screen said so
- Two students on a chair whose course allows one show a warning and can still be seated

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

N/A
