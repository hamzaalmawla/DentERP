# T-AN9VXEFED95FH: P3.1f Sentry packages in the backend and the app

## Status

Done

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

N/A (ADR-B1MV69Z2CRVTJ was reviewed and accepted on 2026-12-23)

## Applicable ADRs

- ADR-B1MV69Z2CRVTJ (Accepted)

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

Structured evidence: `tri/evidence/T-AN9VXEFED95FH-20261223.md`, four records, all exit 0. Run on Windows with Flutter 3.50.2 and Docker.

- `make-test`: 2488 passed, 57 skipped (2545 collected). `make` is not installed on this machine, so a script ran what `make test` runs, in six parts at once with a database each, on an image built from the new lock.
- `flutter-analyze`: no issues.
- `flutter-test`: 1525 passed, and 43 in `packages/nanopix_bridge_client`.
- `flutter-build-apk-debug`: `app-debug.apk` built. Gradle's first attempt failed while downloading artifacts from the network; Flutter's own retry built it.
- Without a record: `ruff check` and `ruff format --check` pass; the image has `sentry-sdk` 3.1.0; no file in `backend/` or `mobile/lib/` imports either package.

Locks: `backend/uv.lock` gains only `sentry-sdk` 3.1.0. `mobile/pubspec.lock` gains `sentry_flutter` 10.9.0, `sentry` 10.9.0, `package_info_plus` 10.2.2 and `package_info_plus_platform_interface` 4.1.0. No version already locked moved.

Not checked: an iOS build, a release build, and the app running on a device.

Outside Expected files: `docs/decisions.md` (in scope at integration). README needs no change: no new command, variable or service.
