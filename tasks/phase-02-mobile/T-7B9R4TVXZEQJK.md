# T-7B9R4TVXZEQJK: Tell the old student, show only my clinics, run app tests on API changes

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

SYS-03; SV-09; SV-11; SV-15; NFR-09

## Objective

A student is told when their patient goes to another student, a supervisor sees only their own clinics in the app, and an API change always runs the app's tests.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- The old student gets a notification with the file number and the reason (gap G11)
- `GET /clinics/mine/`: the clinics a supervisor works in; Clinic today and Chairs now use it and open the first clinic (gap G12)
- `docs/openapi.yaml` starts the app's checks on GitHub (gap G20)

## Out of scope

- The clinic names of the other screens, which are only labels

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- .github/workflows/mobile-ci.yml
- backend/apps/patients/
- backend/apps/notifications/domain/events.py
- backend/apps/scheduling/
- backend/locale/ar/LC_MESSAGES/django.po
- docs/openapi.yaml
- docs/contracts.md
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/lib/features/supervisor/clinic_today/
- mobile/lib/features/supervisor/chairs_now/
- mobile/test/features/supervisor/

## Implementation steps

1. The workflow. 2. The notification. 3. The endpoint, then the two screens. 4. Documents.

## Required tests

The transfer tells both students, each with their own text, and nobody when it is refused. The endpoint: a supervisor by clinic, by course, with nothing, other roles 403, order by number, inactive clinics left out. The app: only those clinics are offered, the first one opens at once, a chosen one is kept after a reload, none gives the empty text.

## Acceptance criteria

- The old student is notified once, after the transfer is saved
- A supervisor never sees a clinic that answers "not found"
- A pull request that changes only docs/openapi.yaml runs mobile-ci

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

2026-12-27, structured records in `tri/evidence/T-7B9R4TVXZEQJK-20261227.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
- mobile-analyze: no issues. mobile-tests: 1,600 passed.

The new backend tests failed before the code was written. Not run on a phone.
