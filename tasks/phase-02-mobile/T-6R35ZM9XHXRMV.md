# T-6R35ZM9XHXRMV: X-ray sensor images through the server (upload, list, take)

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (built by Zainab)

## Build prompt

N/A

## Priority

P1

## Risk

High

## Assignee

Zainab19hm

## Requirements

DB-25, ST-16, SV-16, BR-16; US-27

## Objective

A clinic's PC can send its sensor images to the server over the internet with the clinic's own key, and a seated student or a supervisor of the clinic can list them from any network; the student takes one as an X-ray of their patient.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions, 2026-12-27, Sensor images go through the server](../../docs/decisions.md)
- [Contracts](../../docs/contracts.md)

## In scope

- Setup: an upload key per clinic, made on the clinic's page, shown once, stored as a hash
- Media: `POST /sensor-bridges/images/` (the PC), `GET /sensor-images/`, `POST /sensor-images/{id}/attach/`, `DELETE /sensor-images/{id}/`
- Scheduling facade: `sensor_clinic_ids`; core `FileStorage.delete`
- An hourly job that deletes images after 24 hours (to be confirmed by the clinic)

## Out of scope

- The app and the PWA (T-FKR55E3HHGGKE)
- The bridge program and its setup guide (T-FEVP4P6X7K9MA)
- Removing the clinic Wi-Fi connection: it stays until T-FKR55E3HHGGKE replaces it

## Dependencies

- T-BYZYVAW08R03S (P1.13 Nanopix sensor bridge link (recover or rebuild))

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/core/`
- `backend/apps/setup/`
- `backend/apps/scheduling/`
- `backend/apps/media/`
- `backend/config/settings/base.py`
- `backend/locale/ar/LC_MESSAGES/django.po`
- `docs/openapi.yaml`
- `docs/contracts.md`
- `docs/decisions.md`
- `docs/system-design.md`
- `README.md`

## Implementation steps

1. Key and facades
2. Services, repository, endpoints, job
3. Schema, translations, contracts

## Required tests

- A wrong, old or missing key, and a clinic without a sensor or deactivated, are refused
- The same export sent twice is one image
- Only seated students of the clinic and its supervisors see or take an image
- A patient outside the student's scope is refused
- After 24 hours the image, its file and its name are gone; a taken X-ray stays

## Acceptance criteria

- The bridge's own upload client sends an image to a running server, and a seated student lists it and takes it as an X-ray
- The key is never stored or logged in clear

## Checks

- `make test`
- `make lint`
- `make schema`

## Evidence

Commands and output: `tri/evidence/T-6R35ZM9XHXRMV-20261227.md`.

- `make` is not on this PC, so the same commands ran through `docker compose`: lint and format clean, no
  missing migrations, schema valid, 2539 tests passed and 56 skipped.
- Tried on a running stack (Garage, worker) with the unchanged engine and uploader of Nanopix Bridge: a
  1.7 MB PNG was listed for the seated student after 5.6 s and not for another student; the student took
  it as an X-ray; an unsigned link answered 403. An image exported while the server was stopped arrived
  about 41 s after it was started again.
- Not tried: a clinic PC with Nanopix itself, a server on the internet. The 5 seconds of US-27 are to be
  measured on staging (this was a development server and a large image of noise).
