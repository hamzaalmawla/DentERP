# T-AKDW19MMXEVE5: Mark a late round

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

MT-03; US-18; DB-14; DB-15

## Objective

A round done after its hours is accepted and everybody sees that it was late.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- A round submitted after the end of its window in the settings is marked late when it is submitted (gap G16)
- The mark in the API, on the dashboard's rounds, in the chair status report and in the app
- The app says before sending that the round's time is over

## Out of scope

- Refusing a round
- The reminder MT-09

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/maintenance/
- backend/apps/reports/
- backend/locale/
- docs/openapi.yaml
- docs/system-design.md
- docs/contracts.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/lib/shared/models/maintenance.dart
- mobile/lib/shared/models/maintenance.freezed.dart
- mobile/lib/shared/models/maintenance.g.dart
- mobile/lib/features/maintenance/
- mobile/l10n/maintenance/
- mobile/test/

## Implementation steps

1. The rule in the domain and the column. 2. API, dashboard and report. 3. The app. 4. Documents.

## Required tests

At the last minute of the window: not late; one minute later: late; before the window: not late; each kind uses its own window; no window set: never late; a later change of the window does not change old rounds. The API, the dashboard, the report and the app show it.

## Acceptance criteria

- A morning round sent at 14:10 is accepted and shown as late
- A round in its window has no mark

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

2026-12-27, structured records in `tri/evidence/T-AKDW19MMXEVE5-20261227.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
  The first record of this check failed: `test_production_settings_refuse_before_touching_the_database` ran
  into its 60 second limit while the app tests ran on the same computer. The task was reopened, and the whole
  suite was run again alone and passed.
- mobile-analyze: no issues. mobile-tests: all passed.

The 12 new backend tests failed before the code was written. The app's tests were written together with the code
and were not seen failing first. Not run on a phone, and the dashboard was checked by tests, not in a browser.
