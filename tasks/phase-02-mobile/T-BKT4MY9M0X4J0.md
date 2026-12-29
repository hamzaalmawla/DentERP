# T-BKT4MY9M0X4J0: P2.11g Web device type in the backend, the API schema and the app models

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.11 (PWA handoff, 2026-12-22)

## Priority

P1

## Risk

Low

## Assignee

hamzaalmawla

## Requirements

SYS-03

## Objective

A browser can be registered as a push device: the API accepts the platform `web`, and the app models know it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions](../../docs/decisions.md): 2026-12-25, "iPhone as a PWA (proposed)"
- [OpenAPI schema](../../docs/openapi.yaml)
- `backend/apps/accounts/domain/devices.py` (`DevicePlatform`)
- `backend/apps/notifications/infrastructure/push.py`

## In scope

- `web` in `DevicePlatform`, the model and its migration, the serializer, `docs/openapi.yaml` and the app models
- What the push adapter must send differently to a browser
- Every API answer says `Cache-Control: no-store` unless its endpoint sets something else (point 5 of the ADR)

## Out of scope

- Asking for the permission, the service worker and the screens: T-56ZAJAV1SY9N4

## Dependencies

- T-EKPN8XCCD7GJ4 (P2.11b Client agreement on the PWA, and the SRS and design changes)

## Blocking decisions

The client agrees to the PWA and the trial passes (T-3EAZ668WHB202, T-EKPN8XCCD7GJ4). A change of the API is reviewed by the other developer first (AGENTS.md, section 3).

## Applicable ADRs

- [ADR-7ZADWZVWJH4CF](../../tri/adr/ADR-7ZADWZVWJH4CF-login-and-patient-data-in-the-browser.md)

## Expected files

- `backend/apps/accounts/`
- `backend/apps/core/`
- `backend/config/settings/base.py`
- `backend/apps/notifications/infrastructure/push.py`
- `backend/apps/notifications/tests/`
- `docs/openapi.yaml`
- `mobile/lib/shared/models/`
- `mobile/test/shared/models/`

## Implementation steps

1. Tests
2. Domain, model and migration
3. Schema and app models

## Required tests

- A device with the platform `web` is registered; an unknown platform is still refused
- A push to a `web` device is built as the browser needs it; Android is unchanged

## Acceptance criteria

- Every case in Required tests passes; `docs/openapi.yaml` matches the API

## Checks

- `make lint`
- `make test`
- `make openapi (no diff in docs/openapi.yaml)`
- `cd mobile && flutter test test/shared/models`

## Evidence

`tri/evidence/T-BKT4MY9M0X4J0-20261229.md`: the whole backend suite in four parts at once (2,867 passed, 67 skipped), lint, the API schema without a difference, 270 app model tests.

- A push to a browser gets the app's icon and high urgency; what Android gets did not change. No push was sent to a real browser: the Firebase project has no web app or web push key yet, and T-56ZAJAV1SY9N4 builds the receiving side.
- Outside the expected files: `backend/locale/`, for the Arabic name of the new device type.
