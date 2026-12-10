# T-0JXQJ2AFJH83V: P2.1b API client: dio, headers, token refresh, error-code mapping, environments

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.1

## Priority

P0

## Risk

High

## Assignee

worker-1

## Requirements

SYS-01, SYS-07, NFR-10

## Objective

Every request leaves through one dio client that adds the auth, X-Active-Role and Accept-Language headers, refreshes an expired token once while queuing other requests, logs out when refresh fails, and turns every API error code into one localized message.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/core/api/`: environment config (dev, staging base URL), dio client, auth / role / language interceptor, refresh interceptor with a request queue, `ApiError` from the error format of design section 7, error code → localized message map in one place
- Token storage port (implemented later by auth) so this task does not depend on the auth feature

## Out of scope

- Login screens (P2.2a)
- Generated API models (P2.1f)

## Dependencies

- T-87JBFKMGQ1V3C (P2.1a Flutter project skeleton, pinned packages and mobile CI)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/core/api/`
- `mobile/test/core/api/`
- `mobile/l10n/core/api/`

## Implementation steps

1. Write the interceptors against a mocked dio adapter
2. Write the error map for every code in docs/openapi.yaml and contracts.md

## Required tests

- An expired token refreshes once and replays all queued requests
- A refresh failure clears tokens and emits logged-out
- Headers are on every request
- Every known error code maps to an Arabic and an English message; an unknown code maps to a generic message

## Acceptance criteria

- All tests above pass
- No other folder calls dio directly

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/api`

## Evidence

Captured with `tri.mjs evidence` in `tri/evidence/T-0JXQJ2AFJH83V-20261210.md`, all exit 0:

- `merge-arb`: `dart run tool/merge_arb.dart && flutter gen-l10n` wrote `app_ar.arb` / `app_en.arb` with the new `l10n/core/api/api_*.arb` fragments.
- `analyze`: `flutter analyze` reported no issues.
- `test`: `flutter test test/core/api`: 20 tests passed. One expired token refreshed once while 3 requests were waiting, and a 4th request made during the refresh was held, then all 4 replayed with the new token. A late 401 after a refresh is replayed without a second refresh. A refused refresh (400 `token_invalid`) clears the tokens and emits logged-out once. A refresh that cannot reach the server keeps the tokens. A replayed 401 is not refreshed again. Bearer, `X-Active-Role` and `Accept-Language` are on every method and follow the providers. All 122 codes map to Arabic and English, and an unknown code maps to the generic message. No file outside `lib/core/api/` imports dio.
- `test-full`: `flutter test`: 33 tests passed (the existing app and tool tests too).

Notes for integration (README / docs/decisions.md):

- README "Running everything" (mobile): `--dart-define=APP_ENV=dev|staging` picks the backend (dev = `http://10.0.2.2:8000/api/v1/`, the emulator's host). `--dart-define=API_BASE_URL=...` overrides it, for example for a phone on the LAN. The staging URL is a placeholder (`staging.to-be-confirmed.invalid`) until the domain is confirmed.
- Decision: a refresh that fails because the server cannot be reached keeps the tokens and fails only the request; only a refresh the server refuses logs the user out (weak network, design section 10).
- Error map: the 74 codes named in docs/openapi.yaml and contracts.md, plus 36 codes the backend raises on API paths the app calls that the docs do not name yet (for example `active_role_required`, `role_not_held`, `password_change_required`, `app_not_allowed`, `invalid_device`, the diagnosis body `unknown_*` codes), plus DRF/simplejwt and transport codes. The Arabic texts reuse backend/locale/ar where a code has a single message. The OpenAPI descriptions could list those undocumented codes.
