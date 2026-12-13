# ADR-DS9AA4EBQNDGB: Grading schemes in the lookups: setup reads academics, academics bumps the lookups version

- Status: Proposed (review with T-0ZFBKS1WMD8VT, before P2.6d T-AHS5H81K9SGD3 is claimed)
- Date: 2026-12-14

## Context

The step review (P2.6d) builds its grade input (P2.6b) from the step's grading scheme: a number
range, a list of codes, or pass / fail. The API sends a step only its `grading_scheme_id`, and no
endpoint returns the scheme. Grading schemes belong to academics (DB-05, `GradingScheme`);
`GET /lookups/` belongs to setup, and the app caches it by its ETag
(`"lookups-<version>-<language>"`), re-downloading only when setup's lookups version changes.
Until now setup uses no other module (docs/contracts.md).

## Decision

1. `GET /lookups/` gains `grading_schemes`: every active scheme as `{id, type, min_value,
   max_value, codes}` (`min_value` / `max_value` as decimal strings or null), ordered by id.
2. Academics publishes `AcademicsFacade.list_grading_schemes() -> Sequence[GradingSchemeDTO]`
   (active schemes by id). Setup's `GetLookups` reads it through that facade, passed lazily by
   setup's container (`core.lazy(academics.facade)`), like the other mutual containers.
3. Setup publishes `SetupFacade.bump_lookups_version() -> int`. Academics calls it in the same
   unit of work whenever a grading scheme is created, changed (any stored value), deactivated or
   activated again, through the dashboard or `seed_academics`. Other academic tables do not bump
   it: they are not in the lookups.
4. `LookupsDTO.grading_schemes` holds academics' `GradingSchemeDTO` (setup's dtos import
   academics' dtos, which the import rules allow).
5. The mobile `Lookups` model reads `grading_schemes` as the shared `GradingScheme` and requires
   the key, so a cache written before this change fails to parse and is fetched again.

## Alternatives

- A separate `GET /grading-schemes/` in academics with its own ETag: no change to setup, but a
  second cached list, a second refresh path in the app and a second version to keep.
- Schemes embedded in each step (`Step.grading_scheme`): repeats the scheme on every step and
  every case, and the work-card and approval payloads grow for data that rarely changes.
- A composite ETag (setup's version plus an academics schemes version) instead of a bump: setup
  still reads academics, the `version` field in the body would no longer match the ETag, and every
  `GET /lookups/` would read both modules even for a 304.

## Consequences

- Setup now uses academics (read) and academics already used setup; both directions go through
  facades, with the lazy container pattern.
- Two facade additions, each with Protocol, service, fake and docs/contracts.md
  (`tests/test_contracts.py`); the other track reviews them before P2.6d starts.
- A scheme change on the dashboard now makes every app re-download the lookups once.

## Reconsideration

If lookups grow per-course data (step templates, requirements) or the payload becomes heavy, move
the academic configuration to its own cached endpoint.
