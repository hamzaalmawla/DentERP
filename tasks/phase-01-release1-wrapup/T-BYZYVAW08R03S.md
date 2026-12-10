# T-BYZYVAW08R03S: P1.13 Nanopix sensor bridge link (recover or rebuild)

## Status

Planned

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

N/A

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

N/A
