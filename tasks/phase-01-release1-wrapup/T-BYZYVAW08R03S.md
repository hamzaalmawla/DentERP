# T-BYZYVAW08R03S: P1.13 Nanopix sensor bridge link (recover or rebuild)

## Status

Done

## Specification status

Specified

## Phase

01-release1-wrapup

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P1.13

## Priority

P1

## Risk

High

## Assignee

worker-5

## Requirements

DB-25, ST-16, SV-16, BR-16, US-27

## Objective

The clinic record holds the X-ray sensor bridge's number and pairing code, and GET /api/v1/sensor-bridges/ gives them only to students seated in that clinic now and to the clinic's supervisors, exactly as described for P1.13 in docs/project-status.md.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Project status](../../docs/project-status.md)
- [Module contracts](../../docs/contracts.md)
- [SRS](../../docs/SRS.md)

## In scope

- First look for the existing branch `claude/nanopix-bridge-mobile-integration-d4fef0` on every developer machine; if it exists, push it and use it as the starting point
- `Clinic.sensor_number` and `Clinic.sensor_pairing_code` (both or neither; number unique when set) with migration `setup/0003_clinic_sensor_bridge`
- Facilities → Clinics → X-ray sensor on the dashboard; a sensor column in the list that never shows the code
- Setup facade `sensor_bridges`; `GET /api/v1/sensor-bridges/` with `Cache-Control: no-store`
- decisions.md entry (7 Dec 2026), SRS 1.3, design 1.4, contracts.md, OpenAPI export and Arabic strings

## Out of scope

- The Nanopix Bridge program itself (kept outside this repository)
- The app screens (P2.10)

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/setup/`
- `backend/apps/scheduling/`
- `backend/apps/accounts/`
- `backend/locale/ar/LC_MESSAGES/django.po`
- `backend/tests/`
- `docs/openapi.yaml`
- `docs/contracts.md`
- `docs/SRS.md`
- `docs/system-design.md`
- `docs/decisions.md`
- `docs/project-status.md`

## Implementation steps

1. Ask both developers whether the P1.13 branch exists locally; push it if found
2. Otherwise build the fields, migration, facade, endpoint and dashboard screen from the P1.13 description
3. Run `make openapi` and commit `docs/openapi.yaml`

## Required tests

- Facade and service tests: allowed path, both-or-neither and unique-number guards
- API tests: seated student gets their clinic only; supervisor gets their clinics; reception, technician and an unseated student get an empty list; response is `no-store`
- Dashboard list never renders the pairing code

## Acceptance criteria

- `GET /api/v1/sensor-bridges/` returns the number and code only to the users in BR-16
- The traceability test covers DB-25, ST-16, SV-16, BR-16 and US-27
- CI is green

## Checks

- `make lint`
- `make test`
- `make schema`
- `make openapi (no diff in docs/openapi.yaml)`

## Evidence

Structured records: `tri/evidence/T-BYZYVAW08R03S-20261210.md` (all checks run in Docker, compose project `spu-w5`).

- Starting point: the existing branch `origin/claude/nanopix-bridge-mobile-integration-d4fef0` (commit `2906a64`, made on `082bfcd`) was found and cherry-picked onto `main` `8642d36`; no rebuild was needed.
- Conflict decisions: `README.md` keeps main's newer P2.x row ("In progress", task register) and adds P1.13's row and its dashboard URL row; `docs/decisions.md` keeps both main's 10 Dec tri entries and P1.13's 7 Dec entry, placed before them in date order; `docs/build-prompts.md`, `docs/contracts.md`, `docs/SRS.md`, `docs/system-design.md` merged cleanly; `django.po` regenerated with `makemessages` (no new msgid without Arabic, no `#, fuzzy`, no obsolete entries); `docs/openapi.yaml` regenerated from the code with the `make openapi` command and equals the recovered file.
- Migration: `main` has only `setup/0001` and `0002`, so `setup/0003_clinic_sensor_bridge` keeps its number and dependency.
- Review fixes: added API tests that reception, technician and super admin get no pairing code (403, code absent) and that a supervisor's response is `no-store`; the service test also covers the technician; the traceability test now asserts that DB-25, ST-16, SV-16, BR-16 and US-27 are read from the SRS (they are named by `test_sensor_bridges.py` and `test_dashboard.py`). The endpoint refuses roles other than student and supervisor with 403 (as built and as in contracts.md) rather than an empty list; an unseated student gets an empty list.
- `lint` (ruff check and format --check): pass. `makemigrations-check`: no changes. `compilemessages`: pass, no fuzzy. `openapi-up-to-date`: export then `git diff --exit-code docs/openapi.yaml`: pass.
- `tests`: full backend suite with `docs/` and `deploy/` mounted as in CI: 2374 passed, 49 skipped (parameter sets, Garage), 0 failed; traceability, OpenAPI export and `.env.example` tests ran.
- Outside Expected files: `README.md` and `docs/build-prompts.md` carry the recovered commit's P1.13 edits, merged with `main`; this task goes to its own pull request.
