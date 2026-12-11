# T-3KFAVBBA8KHHX: P2.3c Notifications list, unread badge and push routing

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.3

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

SYS-03; US-24 (mobile)

## Objective

Users see their notifications newest first with an unread badge on the home tab, mark them read, and tapping a notification or a push opens its target screen.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/notifications/`: list, mark read, badge provider, target parser ('case:123' → case route, and so on), firebase_messaging and local notifications

## Out of scope

- The target screens themselves

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/notifications/`
- `mobile/test/features/notifications/`
- `mobile/l10n/notifications/`

## Implementation steps

1. Repository and list
2. Badge
3. Push handling

## Required tests

- Target routing for each target type
- Unread badge count
- Mark read single and all

## Acceptance criteria

- US-24 mobile criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/notifications`

## Evidence

N/A
