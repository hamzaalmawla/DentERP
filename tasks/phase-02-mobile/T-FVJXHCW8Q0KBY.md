# T-FVJXHCW8Q0KBY: Cancel a waiting patient and show older waiting patients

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

P0

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

DB-09; DB-20; DB-21; SV-03; US-10

## Objective

A patient who leaves before being seen can be taken out of the diagnosis queue with a reason, and patients still waiting from earlier days stay in sight.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- A new queue status, cancelled, with the reason, who and when
- Reception, the system administrator and the clinic's supervisor may cancel a waiting entry
- The dashboard queue shows today's entries and everyone still waiting, with a cancel button
- `POST /diagnosis-queue/{id}/cancel/` and the button in the supervisor's app

## Out of scope

- Cancelling a patient already given to a student (that is a transfer or a discharge)
- Assigning from the dashboard (gap G8)

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/patients/
- backend/locale/ar/LC_MESSAGES/django.po
- docs/openapi.yaml
- docs/contracts.md
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/l10n/supervisor/queue/
- mobile/lib/features/supervisor/queue/
- mobile/lib/shared/models/enums.dart
- mobile/lib/shared/models/patients.dart
- mobile/lib/shared/models/patients.freezed.dart
- mobile/lib/shared/models/patients.g.dart
- mobile/test/features/supervisor/
- mobile/test/shared/models/

## Implementation steps

1. Backend: status, migration, service, endpoint, dashboard.
2. App: cancel with a reason.
3. Documents.

## Required tests

Service with fakes: each allowed role, each refusal (role, other clinic, not waiting, no reason, reason too long), audit, sending again afterwards. PostgreSQL: the row and the one-waiting rule. Dashboard: default filter, cancel page, who sees the button. API per role. App: the dialog, the request, the errors, both languages.

## Acceptance criteria

- A cancelled patient can be sent to a queue again at once
- Reception sees a patient who has waited since an earlier day without changing the filter
- A supervisor cancels only in their own diagnosis clinics
- Cancelling needs a reason, which is kept and audited

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

2026-12-27, structured records in `tri/evidence/T-FVJXHCW8Q0KBY-20261227.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite, run in seven groups at the same time: all passed.
- mobile-analyze: no issues. mobile-tests: 1,598 passed. The first run of both failed because the
  generated texts were older than the branch; they were built again and the checks run again.

The new tests failed before the code was written. Not run on a phone: the dialog is covered by widget
tests in Arabic (right to left) and English.
