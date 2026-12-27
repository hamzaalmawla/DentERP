# T-4ES6X48E8P8DT: Small texts: diagnosis button, language of names and codes, one kind of digits, dean's figure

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

P2

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

ST-04; ST-06; DB-14; DB-16; DB-17; DB-22; NFR-09

## Objective

The screens say what they mean, in the reader's language.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- The student's record names the diagnosis button by what it does: start, continue, open the sent one, or start a new one (gap G17)
- The chair status board, the audit log, the live board's path and the names in English forms are in the page's language (gap G18)
- The app writes dates and times with one kind of digits (gap G18)
- The home of the system administrator, the dean and management shows the approvals waiting (gap G19)

## Out of scope

- The text the user typed
- The figures of the supervisor's home, which do not change

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/core/
- backend/apps/*/models.py
- backend/apps/*/admin.py
- backend/apps/maintenance/templates/
- backend/apps/diagnosis/
- backend/apps/workcards/
- backend/apps/reports/
- backend/locale/
- docs/contracts.md
- docs/decisions.md
- docs/flows-and-gaps.md
- mobile/lib/core/l10n/
- mobile/lib/main.dart
- mobile/lib/features/student/patients/
- mobile/l10n/student/patients/
- mobile/test/

## Implementation steps

1. Names and labels in the page's language. 2. The audit log's labels. 3. The home figure. 4. The app's button and digits. 5. Documents.

## Required tests

Names in both languages, with a missing English name. Every audit action in the code has a label. The status board in Arabic. The live board's path. The figure for the administrator, the dean and management. The button for each state of the diagnosis. Dates in Arabic use the digits 0 to 9.

## Acceptance criteria

- No English code is shown on the Arabic status board or audit log
- The dean's home shows how many approvals wait
- No screen of the app mixes two kinds of digits
- The record does not offer to continue a diagnosis that was sent or approved

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn
- mobile-tests: flutter test
- mobile-analyze: flutter analyze

## Evidence

N/A
