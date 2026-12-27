# T-FKR55E3HHGGKE: The app reads sensor images from the server

## Status

Planned

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

ST-16, SV-16, BR-16; US-27

## Objective

The app shows the sensor image list from the server, so it works on any network, on Android and in the iPhone PWA.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions, 2026-12-27, Sensor images go through the server](../../docs/decisions.md)
- [Contracts](../../docs/contracts.md)

## In scope

- `SensorRepository` reads `GET /sensor-images/`, refreshed every few seconds while the list is open
- Taking an image calls `POST /sensor-images/{id}/attach/` and gives its media id to the diagnosis or the step; a supervisor removes a wrong image
- API models for the new endpoints

## Out of scope

- Push for new images
- A supervisor attaching an image (T-DR12B8G3DP4TA)

## Dependencies

- T-6R35ZM9XHXRMV (X-ray sensor images through the server)
- T-5B48MXMQHFQ06 (P2.10 Sensor image list from Nanopix Bridge)

## Blocking decisions

To be confirmed: keep the clinic Wi-Fi connection on Android as a backup for when the clinic has no internet? Default: remove it with its package, so there is one way for both platforms.

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/sensor/`
- `mobile/lib/shared/models/`
- `mobile/lib/features/student/`
- `mobile/test/`
- `mobile/l10n/sensor/`
- `docs/SRS.md`
- `docs/system-design.md`

## Implementation steps

1. Models and repository
2. View model and views
3. Remove what is no longer used
4. ST-16, SV-16 and section 9 of the SRS, section 10 of the design

## Required tests

- The list appears without the clinic Wi-Fi
- The list closes when the chair is freed
- Taking an image twice attaches it once

## Acceptance criteria

- US-27 passes on a phone that uses mobile data

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

N/A
