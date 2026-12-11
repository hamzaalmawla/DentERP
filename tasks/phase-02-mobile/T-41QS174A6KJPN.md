# T-41QS174A6KJPN: P2.3a Lookups repository cached in drift

## Status

Done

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

Structured evidence: `tri/evidence/T-41QS174A6KJPN-20261211.md` (11 Dec 2026, Flutter 3.50.2).

- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed.
- `analyze` (`flutter analyze`): the first run reported 5 hints in the new code (`use_null_aware_elements`, `prefer_initializing_formals`, `unawaited_futures`). After the fixes, the rerun reports no issues.
- `lookups-tests` (`flutter test test/shared/lookups`): 10 tests passed:
  - served from cache while under a day old;
  - after a day, it asks with If-None-Match and a 304 keeps the cache;
  - refreshed on a new version only;
  - `refresh()` checks now;
  - works offline from cache, even an old one;
  - offline with no cache is `network_error`;
  - one cache per language;
  - a cache row that no longer parses is fetched again;
  - the provider reloads when the language changes.
- `api-tests` (`flutter test test/core/api`): 23 tests passed, including 3 new ones for `ApiClient.getIfChanged`.
- `all-tests` (`flutter test`): 373 tests passed.

Notes for integration:
- Files outside Expected files, agreed with the developer (11 Dec 2026):
  - `mobile/lib/core/api/api_client.dart`: new `getIfChanged` and `ConditionalResult` (If-None-Match, ETag, 304);
  - `mobile/test/core/api/fake_adapter.dart`: `FakeResponse` takes response headers;
  - `mobile/test/core/api/api_client_conditional_test.dart`.
- One cache row per language (`lookups:<ar|en>`), because the names and the ETag (`"lookups-<version>-<language>"`) depend on the language.
- README: no change. No new command, service, port or variable.
