# T-AN9VXEFED95FH: P3.1f Sentry packages in the backend and the app

## Status

In Progress

## Specification status

Specified

## Phase

03-integration

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P3.1

## Priority

P2

## Risk

Low

## Assignee

Zainab19hm

## Requirements

NFR-14

## Objective

`sentry-sdk` is a backend dependency and `sentry_flutter` a direct dependency of the app, both pinned exactly and locked. Nothing calls them yet: T-1BT04Q4JRY7NP starts them, only when a DSN is set.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md), section 3 (a new package is its own task, reviewed by the other developer)
- [ADR-B1MV69Z2CRVTJ](../../tri/adr/ADR-B1MV69Z2CRVTJ-sentry-packages-for-error-reports.md)
- [T-1BT04Q4JRY7NP](T-1BT04Q4JRY7NP.md)

## In scope

- The two packages, pinned and locked
- Why, in `docs/decisions.md` (at integration)

## Out of scope

- Starting Sentry in the backend and the app, `SENTRY_DSN`: T-1BT04Q4JRY7NP
- The Sentry account and its DSN (to be confirmed, a person)

## Dependencies

N/A

## Blocking decisions

- ADR-B1MV69Z2CRVTJ is Proposed: the other developer reviews it first

## Applicable ADRs

- ADR-B1MV69Z2CRVTJ (Proposed)

## Expected files

- `backend/pyproject.toml`
- `backend/uv.lock`
- `mobile/pubspec.yaml`
- `mobile/pubspec.lock`
- `tri/adr/`

## Implementation steps

1. ADR accepted
2. Add the packages and lock them
3. Android debug build

## Required tests

- The full backend and mobile suites pass with the packages installed
- An Android debug build works

## Acceptance criteria

- Both versions pinned exactly; no version already locked moves without a reason in the pull request
- Nothing is sent anywhere: no code starts Sentry

## Checks

- `make test`
- `flutter analyze`
- `flutter test`
- `flutter build apk --debug`

## Evidence

N/A
