# T-7EB2Y2VYQPFRX: P3.2h Small wording and colour fixes found on the phone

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

P3

## Risk

Low

## Assignee

N/A

## Requirements

NFR-09, SYS-07

## Objective

The app uses one word for one thing, and praise does not look like an error.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [What was seen on the phone](../../docs/phone-check.md)
- `mobile/l10n/supervisor/approvals/approvals_ar.arb`, `mobile/l10n/maintenance/rounds/rounds_ar.arb`, `mobile/l10n/supervisor/report_fault/report_fault_ar.arb`
- `mobile/lib/features/supervisor/step_review/view/step_review_view.dart`

## In scope

- A treatment step is "خطوة" everywhere; the approvals list and the server's notices say "مرحلة"
- A ticket is "بلاغ" everywhere; the messages after a round and a fault report say "تذكرة"
- The supervisor's comment on an approved step is not in the red of an error
- A notice shows its time like the other screens (12:57, not 12:57 م)
- "سينتقل" in the transfer question agrees with a woman's name, or is reworded to fit both

## Out of scope

- New screens or a new layout

## Dependencies

- T-EBPRBGETRPCVJ (P3.2d Try the untested app screens on a real Android phone)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/l10n/supervisor/`
- `mobile/l10n/maintenance/`
- `mobile/l10n/notifications/`
- `mobile/lib/features/supervisor/step_review/view/step_review_view.dart`
- `mobile/lib/features/notifications/view/`
- `mobile/test/features/supervisor/`
- `mobile/test/features/notifications/`
- `backend/locale/ar/LC_MESSAGES/django.po`

## Implementation steps

1. The texts
2. The colour and the time

## Required tests

- An approved step's comment has the neutral style and a returned one keeps the warning style
- A notice's time has the same form as the rest of the app

## Acceptance criteria

- None of the five points can be seen on the phone any more

## Checks

- `make test`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
