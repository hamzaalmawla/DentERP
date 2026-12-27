# T-9XYTTK7VYKMD6: List the cases to confirm, and grade in two taps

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

SV-07; SV-08; US-07; US-16; NFR-08

## Objective

A case whose steps are all approved cannot be forgotten, and a normal grade takes one tap.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- `GET /cases/to-complete/`: the open cases of the supervisor whose steps are all approved (gap G14)
- Their number on the supervisor's home and a list that opens the case at "Confirm case complete"
- Quick grades above the number pad, so that a normal approval takes two taps (gap G13)

## Out of scope

- The dashboard, which has the list already

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/workcards/
- docs/openapi.yaml
- docs/contracts.md
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/lib/shared/grading/
- mobile/lib/shared/models/workcards.dart
- mobile/lib/shared/models/workcards.freezed.dart
- mobile/lib/shared/models/workcards.g.dart
- mobile/lib/features/supervisor/step_review/
- mobile/lib/features/supervisor/home/
- mobile/lib/features/supervisor/supervisor_routes.dart
- mobile/l10n/supervisor/
- mobile/l10n/shared/
- mobile/test/

## Implementation steps

1. The query and the endpoint. 2. The list and the home figure in the app. 3. The quick grades. 4. Documents.

## Required tests

The list: by clinic, by course, not another supervisor's, not with a step left, not completed or cancelled, not my own work, oldest first, names, other roles 403. The app: the figure, the list, empty, failure, a row opens the case and the list loads again. The grades: which ones a range gives, one tap chooses, two taps approve.

## Acceptance criteria

- Leaving the last step without confirming keeps the case on the supervisor's home
- A normal two-digit grade is given and approved in two taps
- Any other grade can still be typed

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

2026-12-27, structured records in `tri/evidence/T-9XYTTK7VYKMD6-20261227.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
- mobile-analyze: no issues. mobile-tests: all passed.
- The first mobile-tests record failed: the test tool itself hung in a file this task does not change
  (`round_repository_test.dart`), and the run was stopped by hand. That file then passed three times alone,
  and the whole run was repeated and passed.

The 16 new backend tests failed before the code was written. The quick grade tests were written together with
the code and were not seen failing first. Not run on a phone.
