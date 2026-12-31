# T-BK0VYWWDRZJW7: Tooth letters E, U and P mean what the paper F1 says

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

N/A

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

DB-06

## Objective

The tooth letters E, U and P mean in the app and the dashboard what they mean on the paper form F1, also in databases that already have the list.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions, 2026-12-31, The tooth letters E, U and P](../../docs/decisions.md)
- Paper form M-09-Den-F1, page 2 (not in the repository)

## In scope

- The default list
- A migration that corrects databases where the first default is still in place, and makes phones load the list again

## Out of scope

- The other seven letters, the colours and the 3D tooth chart
- Changing tooth findings that are already saved

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/setup/seed/defaults.json`
- `backend/apps/setup/migrations/0005_tooth_letters_as_on_f1.py`
- `backend/apps/setup/tests/test_tooth_letters.py`
- `docs/decisions.md`

## Implementation steps

1. Tests
2. Seed and migration
3. Decision

## Required tests

- The seed has the meanings of the form
- The first defaults are corrected and the version of the lists goes up
- A meaning changed in the dashboard is kept; a deactivated letter stays deactivated
- An empty database, or a second run, changes nothing

## Acceptance criteria

- E is root canal treated, U is impacted and P is a primary tooth, in Arabic and English, in new and in existing databases
- A meaning edited in the dashboard is not overwritten

## Checks

- lint: `ruff check` and `ruff format --check`
- migrations: `makemigrations --check`
- backend-tests: `make test`

## Evidence

`tri/evidence/T-BK0VYWWDRZJW7-20261231.md`

- `backend-tests`: 2,873 passed, 68 skipped. `lint` and `migrations`: pass.
- Also run by hand on PostgreSQL (not recorded with tri): a database at `setup.0004` with the three first defaults, then `migrate`. The three
  letters had the meanings of the form and the version of the lists went from 1 to 2; `seed_defaults` after it left them as they were.
- The development database has no tooth finding with E, U or P.
- **Not checked:** the dental chart on a phone, and a server with real diagnoses.
