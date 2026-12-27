# T-CAGWW12G0Z48J: Refer the plan items after approving a diagnosis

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

SV-05; SV-02; US-14

## Objective

A supervisor who approves a diagnosis can refer its plan items at once, and finds every approved diagnosis that still has items to refer in one list.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Gap G3](../../docs/flows-and-gaps.md)
- [Contracts, diagnosis](../../docs/contracts.md)

Seen on 2026-12-27: approving closes the screen and the approvals list shows only waiting items, so
the only way back to "Refer plan items" was an old notification.

## In scope

- After approving in the app, the review stays open with "Refer plan items"
- `GET /diagnoses/to-refer/`: approved diagnoses of the supervisor's clinics with items still planned that a treatment clinic can receive
- A row on the supervisor's home with their number, and the list behind it

## Out of scope

- Creating a referral from the dashboard (gap G8)

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/diagnosis/
- docs/openapi.yaml
- docs/contracts.md
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/l10n/supervisor/approvals/
- mobile/l10n/supervisor/home/
- mobile/lib/features/supervisor/approvals/
- mobile/lib/features/supervisor/home/
- mobile/lib/features/supervisor/supervisor_routes.dart
- mobile/lib/shared/models/diagnoses.dart
- mobile/lib/shared/models/diagnoses.freezed.dart
- mobile/lib/shared/models/diagnoses.g.dart
- mobile/test/features/supervisor/
- mobile/test/shared/models/model_registry.dart

## Implementation steps

1. Backend: the query, its repository read and the endpoint.
2. App: the review stays open after an approve; the home row and the list.
3. Documents.

## Required tests

Backend with fakes: listed after the approval, gone once referred, back after a rejection, only the new version, only the supervisor's clinics, only supervisors, items no clinic can receive. Against PostgreSQL: order, counts, one set of queries whatever the length, the endpoint per role. App: approving stays and the button works, returning still closes, the list, empty, error and retry, both languages, the route from the home to New referral.

## Acceptance criteria

- After approving in the app, "Refer plan items" can be pressed at once
- The home shows how many approved diagnoses are still to refer, and opens the list
- A diagnosis leaves the list when its last item is referred, and returns when the referral is rejected
- A supervisor sees only their clinics; other roles get 403

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

2026-12-27, structured records in `tri/evidence/T-CAGWW12G0Z48J-20261227.md`, all successful:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite, run in seven groups at the same time.
- mobile-analyze: no issues. mobile-tests: 1,591 passed.

The new tests failed before the code was written. Not run on a phone: the screens are covered by
widget tests in Arabic (right to left) and English.

The first CI run failed in an older test, `test_approved_on_reads_the_clinic_and_day`: it used 999 as
"a clinic that does not exist", and the database had just given a real clinic that number. That
number, and the same one in five other repository tests, is now 999,999.
