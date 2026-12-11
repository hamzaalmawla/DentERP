# T-41QS174A6KJPN: P2.3a Lookups repository cached in drift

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

P0

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

SYS-06, NFR-10

## Objective

GET /lookups/ is cached in the local database and refreshed at most once a day or when the server's version (ETag) changes; every screen reads lookups from this repository.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `lib/shared/lookups/`: repository, Riverpod provider, ETag handling

## Out of scope

- Screens that show lookups

## Dependencies

- T-0JXQJ2AFJH83V (P2.1b API client: dio, headers, token refresh, error-code mapping, environments)
- T-07A48986G1CEB (P2.1d Local database (drift) and connectivity watcher)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/shared/lookups/`
- `mobile/test/shared/lookups/`

## Implementation steps

1. Repository with cache and ETag

## Required tests

- Served from cache when fresh
- Refreshed on a new version only
- Works offline from cache

## Acceptance criteria

- Tests pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/lookups`

## Evidence

N/A
