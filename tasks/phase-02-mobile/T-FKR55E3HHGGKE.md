# T-FKR55E3HHGGKE: The app reads sensor images from the server

## Status

Done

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

Zainab19hm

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

Structured evidence: `tri/evidence/T-FKR55E3HHGGKE-20261227.md`, all exit 0: `analyze` (`flutter analyze`) and the full `flutter test` in three parts that together cover `mobile/test/`: `test-student` (300 passed), `test-supervisor` (supervisor and sensor, 469 passed), `test-rest` (808 passed).

Required tests, in `mobile/test/features/sensor/` with a fake server; nothing in the feature asks for a Wi-Fi network or the clinic's computer any more. The same three were also seen by hand, below.

By hand on 2026-12-27, in Arabic, right to left, on an Android 13 phone with mobile data and no Wi-Fi, against a local backend with made-up images. The phone reached that backend through the USB cable:

- Student: the list shows newest first; a new image appeared by itself within 5 seconds; an image opened in full; it was attached to a step, once when taken twice; the step was submitted and the server has its media id; freeing the chair closed the open image and emptied the list within about 4 seconds.
- Supervisor: the list opens from "Clinic today"; an image opens without an attach button; a removed image left the list.

Not checked: the server over the real internet (there is none yet), a real sensor or clinic computer, an iPhone or the PWA. So the acceptance criterion holds for a phone without the clinic's Wi-Fi, but the 5 seconds were not measured over mobile data. Checked by widget tests only: English, the clinic choice of a supervisor with two clinics, attaching in the diagnosis wizard.

Blocking decision: the default was taken, the clinic Wi-Fi way is removed with its package (`docs/decisions.md`).

Outside Expected files: `mobile/packages/nanopix_bridge_client/` (removed), `mobile/pubspec.yaml` and `pubspec.lock`, `mobile/lib/app.dart`, `mobile/lib/features/supervisor/` (the entry point and its route), a comment in the Android manifest, `.github/workflows/mobile-ci.yml` (the package's test step), `README.md`, `mobile/README.md`, `docs/decisions.md`, `docs/acceptance-r1.md`, ADR-C5SVB6GZV3TAM (superseded).
