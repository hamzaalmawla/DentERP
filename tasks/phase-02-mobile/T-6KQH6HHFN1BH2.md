# T-6KQH6HHFN1BH2: P1.18 Supervisor names on case steps

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.5

## Priority

P2

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

ST-08; US-08

## Objective

Each step of `GET /cases/{id}/` and `GET /workcards/{id}/`, and each answer of `POST /steps/{id}/submit|approve|return/`, carries `supervisor_name_ar` and `supervisor_name_en` (empty while no supervisor decided on it). The student's Case screen (P2.5b) then shows the supervisor's name (ST-08) instead of "Supervisor no. {id}". The names are read in one batch per request through `accounts.get_users`, like P1.16 and P1.17.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/contracts.md](../../docs/contracts.md), [docs/openapi.yaml](../../docs/openapi.yaml)
- T-D90Q2R4AHEKBQ (P1.16) and T-24AJ9M8AD7BSN (P1.17): the same change for approval items, referrals and assignments
- `mobile/lib/features/student/cases/view/step_summary.dart` (`casesSupervisor`)

## In scope

- workcards: the two fields on the step read model and its serializer, filled with one accounts read
- `docs/openapi.yaml` regenerated; `docs/contracts.md` notes the read
- mobile: `CaseStep` regenerated; the Case and step screens show the name in the app's language (the other when it is empty), or the number when both are empty; every fixture that builds a step sends the fields

## Out of scope

- Any write path
- The name of who completed the case

## Dependencies

- T-A54KH4615ZDA4 (P2.5b Case screen and step submit with photos)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/workcards/`
- `docs/contracts.md`
- `docs/openapi.yaml`
- `mobile/lib/shared/models/workcards.dart`
- `mobile/lib/shared/models/workcards.freezed.dart`
- `mobile/lib/shared/models/workcards.g.dart`
- `mobile/lib/features/student/cases/view/`
- `mobile/l10n/student/cases/`
- `mobile/test/features/student/cases/`
- `mobile/test/features/student/workcards/workcards_fixtures.dart`
- `mobile/test/features/supervisor/step_review/step_review_fixtures.dart`

The implementer may add the closest test or fake file the contract and drift checks need, and says so in the PR.

## Implementation steps

1. Backend tests first, then the read model, query, serializer and container
2. Regenerate openapi.yaml; contracts.md
3. Mobile model, fixtures, the two screens and their tests

## Required tests

- A case with several decided steps names each supervisor with one accounts read; a step nobody decided on, or a missing user, gives empty strings
- `GET /cases/{id}/` and a step action answer return the two fields
- `tests/test_contracts.py` and the mobile drift check pass
- The Case screen shows the name in Arabic and English, and falls back to the number

## Acceptance criteria

- The Case screen names the supervisor of each decided step
- No query per step
- Backend tests, ruff, the schema build and the mobile tests pass

## Checks

- `make test`
- `make lint`
- `make schema`
- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
