# T-0ZFBKS1WMD8VT: P1.15 Grading schemes in the lookups, for the step review grade input

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab), the consumer; the backend module's owner is in docs/contracts.md

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-07 (grade by scheme)

## Objective

`GET /lookups/` returns `grading_schemes`: every active grading scheme as `{id, type, min_value, max_value, codes}` (decimal strings or null for the range), ordered by id, so the step review (P2.6d) can build the grade input (P2.6b) from a step's `grading_scheme_id`. Creating, changing, deactivating or activating a scheme (dashboard or `seed_academics`) bumps the lookups version, so the app's cached lookups are fetched again. The app's `Lookups` model carries the schemes, and a cache from before this change is fetched again. Design in ADR-DS9AA4EBQNDGB.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- `mobile/lib/shared/grading/grading_scheme.dart`: `GradingScheme.fromJson` already reads these field names (T-4H8GFWBXXNK6W)
- Evidence follow-up in T-4H8GFWBXXNK6W

## In scope

- academics: `AcademicsFacade.list_grading_schemes()` (Protocol, service, fake, repository `list_active`); `SaveRecord`, `SetRecordActive` and `SeedAcademics` bump the lookups version through setup when a grading scheme changes.
- setup: `SetupFacade.bump_lookups_version()` (Protocol, service, fake); `GetLookups` reads the schemes from academics; `LookupsDTO.grading_schemes`; the serializer; the container passes academics lazily.
- docs/contracts.md (both functions, setup now uses academics), docs/openapi.yaml regenerated, ADR-DS9AA4EBQNDGB.
- mobile: `Lookups.gradingSchemes` (required key in JSON, empty by default in code) and its generated files; `Lookups.gradingScheme(id)`.

## Out of scope

Any write path through the API; names of schemes; the step review screen (P2.6d).

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/academics/application/facade.py`
- `backend/apps/academics/application/ports.py`
- `backend/apps/academics/application/services.py`
- `backend/apps/academics/infrastructure/repositories.py`
- `backend/apps/academics/testing/fakes.py`
- `backend/apps/academics/testing/stores.py`
- `backend/apps/academics/container.py`
- `backend/apps/academics/tests/conftest.py`
- `backend/apps/academics/tests/test_facade.py`
- `backend/apps/academics/tests/test_record_services.py`
- `backend/apps/academics/tests/test_seed.py`
- `backend/apps/academics/tests/test_repositories.py`
- `backend/apps/setup/application/facade.py`
- `backend/apps/setup/application/dtos.py`
- `backend/apps/setup/application/ports.py`
- `backend/apps/setup/application/queries.py`
- `backend/apps/setup/api/serializers.py`
- `backend/apps/setup/api/views.py`
- `backend/apps/setup/container.py`
- `backend/apps/setup/testing/fakes.py`
- `backend/apps/setup/tests/test_api.py`
- `backend/apps/setup/tests/test_facade.py`
- `docs/contracts.md`
- `docs/openapi.yaml`
- `tri/adr/ADR-DS9AA4EBQNDGB-grading-schemes-in-the-lookups-setup-reads-academics-academi.md`
- `mobile/lib/shared/models/lookups.dart`
- `mobile/lib/shared/models/lookups.freezed.dart`
- `mobile/lib/shared/models/lookups.g.dart`
- `mobile/lib/shared/grading/grading_scheme.dart`
- `mobile/test/shared/grading/grading_scheme_test.dart`
- `mobile/test/shared/models/model_registry.dart`
- `mobile/test/shared/lookups/lookups_fixtures.dart`
- `mobile/test/shared/lookups/lookups_repository_test.dart`

## Implementation steps

1. ADR, then the two facade functions with their fakes and contracts.md
2. The bump in the academics record services and the seed
3. `GetLookups`, DTO and serializer; regenerate the schema
4. Mobile `Lookups` model, generated files, tests

## Required tests

- academics: `list_grading_schemes` returns active schemes by id with range and codes, not deactivated ones (service with fakes, repository against PostgreSQL)
- academics: saving, deactivating and activating a grading scheme bumps the lookups version once; an unchanged save, and saving another table (a course), do not; seeding a new scheme bumps it, re-seeding an existing one does not
- setup: `bump_lookups_version` adds one and returns it (fake and service)
- API: `GET /lookups/` lists `grading_schemes` for every app role (numeric with decimal strings, code with codes, pass/fail), leaves deactivated ones out, and a scheme change turns the old ETag's 304 into a 200
- contracts: `tests/test_contracts.py` passes with both new functions
- mobile: `Lookups.fromJson` reads the schemes; a cached payload without `grading_schemes` is fetched again; `gradingScheme(id)` finds one or gives null

## Acceptance criteria

- `GET /lookups/` carries `grading_schemes` in the format above, active schemes only, and `docs/openapi.yaml` shows it
- Any change to a grading scheme changes the lookups version and the ETag; changes to other academic records do not
- Setup and academics call each other only through `SetupFacade.bump_lookups_version` and `AcademicsFacade.list_grading_schemes`; Protocol, service, fake and docs/contracts.md match (`test_contracts.py`, `test_import_rules.py` pass)
- The app's `Lookups` gives the scheme of a step by id; an old cache without schemes is replaced on the next load
- ruff, `makemigrations --check` (no migration), the schema check, the backend tests, `flutter analyze` and the mobile tests pass

## Checks

- `make test`
- `make lint`
- `make schema`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/shared/lookups`

## Evidence

Structured evidence: `tri/evidence/T-0ZFBKS1WMD8VT-20261213.md`. The `make` targets were run as the same `docker compose` commands (no `make` on this machine), in their own Compose project (`COMPOSE_PROJECT_NAME=spu-t0zfb`, ports 55432 / 53900 / 58000) beside the running main checkout; Flutter 3.50.2 / Dart 3.14.2.

- `test` (`make test`): `pytest` on the whole backend, exit 0: 2389 passed, 53 skipped (SRS traceability needs `docs/SRS.md`, S3 needs the Garage container; both skipped before this task too). New: academics `list_grading_schemes` (fakes and PostgreSQL), the lookups version bumped once on create, change, deactivate and activate of a scheme and not on an unchanged save, a refused save or a course change, seeding new schemes bumps it and re-seeding does not; setup `bump_lookups_version`, `GetLookups` with the schemes; `GET /lookups/` gives `grading_schemes` to every app role (numeric as `"0.00"` / `"100.00"`, codes, pass/fail; deactivated left out) and a scheme change turns the old ETag's 304 into a 200. `tests/test_contracts.py` and `tests/test_import_rules.py` pass with both new facade functions.
- `lint` (`make lint`): `ruff check` and `ruff format --check`, exit 0.
- `schema` (`make schema`): `spectacular --validate --fail-on-warn`, exit 0; `docs/openapi.yaml` exported the same way (`make openapi`): new `GradingScheme`, `GradingSchemeTypeEnum`, `Lookups.grading_schemes`.
- `makemigrations-check`: `makemigrations --check --dry-run`, "No changes detected" (no model changed).
- `mobile-analyze`: `flutter analyze`, no issues.
- `mobile-test-lookups`: `flutter test test/shared/lookups`, 12 passed (the schemes read and found by id; a cache from before the change is fetched again without If-None-Match).
- `mobile-test-all`: full `flutter test`, 689 passed (the drift check and model round trip included). An earlier run failed (exit 1, also in the evidence file): `Lookups` did not write `grading_schemes` back and the new schemas were not mapped; fixed by `GradingScheme.toJson` and the registry entries, then rerun green.

Files outside the first Expected files list, added at implementation (all needed by the project's API-sync checks): `mobile/test/shared/models/model_registry.dart` (the drift check needs every new schema mapped: `GradingScheme`, `GradingSchemeTypeEnum`), `mobile/lib/shared/grading/grading_scheme.dart` (`toJson` in the API format, and `type` / `codes` refused when null like the generated models) and its test.

For the integration commit:
- README "Running everything": nothing new (no service, port, command or variable). Status table: P1.15 grading schemes in the lookups.
- docs/decisions.md: setup now reads academics (grading schemes in `/lookups/`) and academics bumps setup's lookups version: ADR-DS9AA4EBQNDGB, which changes the "setup uses no other module" line of the design's module table.
- P2.6d (T-AHS5H81K9SGD3) now lists this task as a dependency.
