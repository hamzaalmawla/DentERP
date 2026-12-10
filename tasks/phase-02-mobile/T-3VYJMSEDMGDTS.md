# T-3VYJMSEDMGDTS: P2.2a Login, forced password change, lockout and logout

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.2

## Priority

P0

## Risk

High

## Assignee

hamzaalmawla

## Requirements

ST-01, SV-01, MT-01, SYS-01; US-04 (mobile)

## Objective

A student, supervisor or technician logs in, changes the temporary password when asked, sees the lockout time when locked, stays logged in until logout or 30 days without use, and logs out.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/auth/`: login, password change and lockout views, ViewModels, auth repository; tokens in flutter_secure_storage implementing the token port of P2.1b

## Out of scope

- Role routing (P2.2b)
- Profile (P2.2c)

## Dependencies

- T-0JXQJ2AFJH83V (P2.1b API client: dio, headers, token refresh, error-code mapping, environments)
- T-D4BB5NM6RFKA8 (P2.1e Shared widgets: states, alert banner, status chip, confirm dialog)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/auth/`
- `mobile/test/features/auth/`
- `mobile/l10n/auth/`

## Implementation steps

1. Repository on the auth endpoints
2. ViewModels with Riverpod
3. Views

## Required tests

- ViewModel: success, wrong password, locked (remaining time), password_change_required → change screen
- Tokens stored and cleared on logout
- Repository with mocked dio

## Acceptance criteria

- US-04 mobile criteria pass as widget/ViewModel tests named test_us04_*

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/auth`

## Evidence

- gen-l10n: merge_arb and flutter gen-l10n pass (tri evidence `gen-l10n`).
- analyze: `flutter analyze` no issues (tri evidence `analyze`).
- auth-tests: `flutter test test/features/auth` 20 passed (tri evidence `auth-tests`): repository on a fake dio adapter with the real interceptors; ViewModels for success, wrong password, lockout with remaining time, temporary password to the change screen, saved session, offline start, refused refresh token, logout clearing tokens and active role; widget tests in Arabic RTL (`test_us04_*`). Full `flutter test` 338 passed.
- Emulator (Medium_Phone_API_36.1, Arabic RTL, local backend with `seed_demo`): demo_student_01 logs in, the session survives an app restart, logout asks to confirm and returns to login; five wrong passwords show the lockout notice with minutes and end time.
- Files outside Expected files, needed to run it: `lib/main.dart` (tokenStoreProvider uses the secure store), `lib/app.dart` (home is AuthGate until P2.2b's router), `test/app_test.dart` (placeholder renamed), `android/app/src/debug/AndroidManifest.xml` (debug builds may use plain HTTP to 10.0.2.2), `deploy/.env.example` (10.0.2.2 in DJANGO_ALLOWED_HOSTS so the emulator reaches the dev backend).
- For README at integration: to try the app on the emulator, `make up`, `make seed-demo`, log in as `demo_student_01` (password in "Demo data"); an existing `deploy/.env` needs `10.0.2.2` added to DJANGO_ALLOWED_HOSTS.
