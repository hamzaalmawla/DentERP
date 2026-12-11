# T-E67W4NTZERG0J: P2.2c Profile, switch role, language and FCM device registration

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

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

ST-15, SYS-03

## Objective

The profile shows the user's name and roles, switches role and language, logs out, and the phone's FCM token is registered with POST /me/devices/ after login.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/profile/`
- FCM token registration (skipped while Firebase files are not configured)

## Out of scope

- Notification list (P2.3c)

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/profile/`
- `mobile/test/features/profile/`
- `mobile/l10n/profile/`

## Implementation steps

1. Profile view and ViewModel
2. Device registration on login and on token refresh

## Required tests

- Switch role changes X-Active-Role and the shell
- Device registered once per token, with Accept-Language

## Acceptance criteria

- Profile works for every app role

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/profile`

## Evidence

Structured evidence recorded with `tri.mjs evidence` (2026-12-11):

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n`: passed.
- `analyze`: `flutter analyze`: no issues found.
- `test-profile`: `flutter test test/features/profile`: 14 tests passed (switch role changes `X-Active-Role` and the shell; device registered once per token with `Accept-Language`; re-registered on a new token and on a language change; nothing while logged out, behind the password gate, or with push off; a failed registration retried; profile for student, supervisor and technician; Arabic RTL; English switch; logout; load error with retry).
- `test-all`: `flutter test`: 410 tests passed.
- Emulator check (Medium Phone API 36.1, dev backend from `docker compose up`): `demo_student` profile loads from `GET /me/` in Arabic RTL; switching to English turns the app LTR at once.

Notes for integration:

- Files outside Expected files, needed to wire the screen and start registration: `lib/app.dart` (watches `deviceRegistrationProvider`), the three `<area>_routes.dart` files (profile tab builder → `ProfileView`), `lib/core/router/placeholder_tab.dart` (removed `PlaceholderProfileTab`; `LogoutTile` stays for the role picker). `supervisor_routes.dart` and `maintenance_routes.dart` are lane B's: a one-line change each.
- Push is off by default. Builds with `--dart-define=PUSH_ENABLED=true` use the FCM adapter, which also needs the Firebase project files and `Firebase.initializeApp()` (`firebase_core`): a follow-up task with an ADR. README "Running everything" should list `PUSH_ENABLED`.
