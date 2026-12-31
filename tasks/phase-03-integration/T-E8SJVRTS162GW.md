# T-E8SJVRTS162GW: P3.2f One name for a chair on every screen

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

B: Operations (Zainab)

## Build prompt

P3.2

## Priority

P2

## Risk

Low

## Assignee

N/A

## Requirements

SV-13, MT-03, MT-05, DB-22

## Objective

A chair has the same name everywhere. Today the student's schedule and the live board say "B2" (the label of the floor plan), while the fault form, the round, the tickets and the technician's chair list say "chair 6" for the same chair.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [What was seen on the phone](../../docs/phone-check.md)
- `mobile/lib/shared/models/clinics.dart`: `Chair` has only a number; the chair board already gets `display_name`

## In scope

- The display name of the chair in `GET /clinics/?with=chair_status` and wherever a ticket or round names its chair
- The app's fault form, round, tickets and technician's chairs use it; a chair without a label keeps its number

## Out of scope

- Changing labels or the floor plan editor

## Dependencies

- T-EBPRBGETRPCVJ (P3.2d Try the untested app screens on a real Android phone)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/setup/`
- `docs/openapi.yaml`
- `docs/contracts.md`
- `mobile/lib/shared/models/clinics.dart`
- `mobile/lib/shared/models/clinics.freezed.dart`
- `mobile/lib/shared/models/clinics.g.dart`
- `mobile/lib/features/maintenance/`
- `mobile/lib/features/supervisor/report_fault/`
- `mobile/l10n/maintenance/`
- `mobile/l10n/supervisor/report_fault/`
- `mobile/test/features/maintenance/`
- `mobile/test/features/supervisor/report_fault/`

## Implementation steps

1. The API
2. The four screens

## Required tests

- A labelled chair shows its label and one without a label shows its number, on each of the four screens

## Acceptance criteria

- The same chair has the same name on the student's schedule, the board, the fault form, the round and the ticket

## Checks

- `make test`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
