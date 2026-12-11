# T-E67W4NTZERG0J: P2.2c Profile, switch role, language and FCM device registration

## Status

In Progress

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

N/A
