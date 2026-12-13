# T-2GS0TE1F53FWG: P2.6a Supervisor home

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.6

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-02

## Objective

The supervisor home shows approvals waiting by type, my clinics today, new referrals and patients waiting for diagnosis.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/home/` (no endpoint of its own: KNOWN_GAPS SV-02)

## Out of scope

- Linked screens

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-3KFAVBBA8KHHX (P2.3c Notifications list, unread badge and push routing)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/home/`
- `mobile/test/features/supervisor/home/`
- `mobile/l10n/supervisor/home/`

## Implementation steps

1. Repository combining endpoints, ViewModel, view

## Required tests

- Counts per type
- Loading, empty, error

## Acceptance criteria

- SV-02 covered

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/home`

## Evidence

N/A
