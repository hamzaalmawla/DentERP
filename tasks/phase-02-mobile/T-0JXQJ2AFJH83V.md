# T-0JXQJ2AFJH83V: P2.1b API client: dio, headers, token refresh, error-code mapping, environments

## Status

Planned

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

N/A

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

N/A
