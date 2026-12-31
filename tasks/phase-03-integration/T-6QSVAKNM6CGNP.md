# T-6QSVAKNM6CGNP: P3.2g The student's notice of a finished case has the wrong text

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

SYS-03, SV-08; US-16, US-24

## Objective

When a supervisor confirms a case complete, the student who treated it reads that their case is complete. Today they get the text meant for the clinic that referred the patient: "The treatment of a patient you referred is complete."

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [What was seen on the phone](../../docs/phone-check.md)
- `backend/apps/workcards/application/services.py`: the complete-case service sends one event, `case_completed`, to the student and to the referring clinic's supervisors
- `backend/apps/notifications/domain/events.py`

## In scope

- A text of its own for the student, in Arabic and English; the supervisors keep the present one

## Out of scope

- Who is told, and when

## Dependencies

- T-EBPRBGETRPCVJ (P3.2d Try the untested app screens on a real Android phone)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/workcards/application/services.py`
- `backend/apps/workcards/tests/`
- `backend/apps/notifications/domain/events.py`
- `backend/apps/notifications/tests/`
- `backend/locale/ar/LC_MESSAGES/django.po`

## Implementation steps

1. A new event for the student, and its texts

## Required tests

- The student gets the new text and the referring supervisors the present one
- A case without a referral tells the student only

## Acceptance criteria

- The notice of the student names their case, not a referral

## Checks

- `make test`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
