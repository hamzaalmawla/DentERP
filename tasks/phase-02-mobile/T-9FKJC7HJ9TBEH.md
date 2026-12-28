# T-9FKJC7HJ9TBEH: P1.10b File numbers read left to right in push notifications

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (built by Zainab)

## Build prompt

N/A

## Priority

P2

## Risk

Low

## Assignee

Zainab19hm

## Requirements

SYS-03, NFR-08

## Objective

A patient's file number reads `2026-000013` in a push notification that arrives while the app is closed. Before this
task Android drew it from the server's Arabic text as `000013-2026`.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS, SYS-03, NFR-08](../../docs/SRS.md)
- [T-C7HNB2SX01PN5, the same in the app](T-C7HNB2SX01PN5.md)

## In scope

- The body of every push gives each file number in it its own direction (Unicode U+2068 and U+2069), as the app does

## Out of scope

- The stored notification, the API and the wording: they keep the plain number
- The mobile app and the dashboard

## Dependencies

- T-C7HNB2SX01PN5 (P2.12d Patient file numbers read left to right in the Arabic app)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/notifications/domain/notification.py`
- `backend/apps/notifications/application/services.py`
- `backend/apps/notifications/tests/test_services.py`

## Implementation steps

1. Tests with the fake push sender
2. A domain function that isolates the file numbers, called where the push is sent

## Required tests

- The push of a transferred patient has the isolated number; the stored row has the plain one
- Every file number in a text is isolated; years, dates, longer numbers and other texts are unchanged

## Acceptance criteria

- The push body has U+2068 and U+2069 around each file number, and nothing else changes
- ruff, `makemigrations --check` and the whole backend suite pass

## Checks

- `make lint`
- `make test`

## Evidence

Structured evidence: `tri/evidence/T-9FKJC7HJ9TBEH-20261228.md`, all exit 0: `checks` (ruff check and format,
`compilemessages`, `makemigrations --check`) and `test`, the whole backend suite in six parts against PostgreSQL and
Redis: 2,823 passed, 62 skipped.

- The new tests failed before the change. They check that the push has the isolated number while the stored row keeps
  the plain one, and that years, dates and longer numbers are left alone.
- No existing test was changed.

Not checked: a real push from Firebase on a phone. While the app is open it isolates the number again, which draws the
same.
