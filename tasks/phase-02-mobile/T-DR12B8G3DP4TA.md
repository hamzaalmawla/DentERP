# T-DR12B8G3DP4TA: P2.10b A supervisor attaches a sensor image

## Status

Done

## Specification status

Unrevised

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

N/A

## Priority

P3

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-16, BR-16; US-27

## Objective

A supervisor who looks at a sensor image can attach it as an X-ray to a diagnosis or step they review.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS](../../docs/SRS.md), SV-16
- [System design, sections 7 and 10](../../docs/system-design.md)
- [Decisions, 2026-12-25, The sensor image list in the app](../../docs/decisions.md)

## In scope

- API: today only the student changes a diagnosis (`xray_media_ids`) or submits a step (`media_ids`). One service and endpoint each for the supervisor of a submitted diagnosis or step, with the audit entry
- App: "Attach as X-ray" on the supervisor's sensor image list, opened from the diagnosis review and the step review
- `docs/openapi.yaml`, and `docs/contracts.md` if a facade changes

## Out of scope

- Removing or replacing the X-rays the student attached
- Approved diagnoses and steps, which are locked

## Dependencies

- T-5B48MXMQHFQ06 (P2.10 Sensor image list from Nanopix Bridge)

## Blocking decisions

To be confirmed by the clinic: does a supervisor attach images themselves, or do they return the item to the student? If they return it, close this task and change SV-16.

## Applicable ADRs

N/A

## Expected files

- `backend/apps/diagnosis/`
- `backend/apps/workcards/`
- `docs/openapi.yaml`
- `mobile/lib/features/sensor/`
- `mobile/lib/features/supervisor/`
- `mobile/test/features/`

## Implementation steps

1. Get the clinic's answer
2. API with tests
3. App

## Required tests

- The reviewing supervisor attaches an image; another supervisor and a student get a refusal
- An approved item refuses it
- In the app the image is queued as an X-ray and linked to the item

## Acceptance criteria

- SV-16 is met: the image is on the diagnosis or step, and the audit log names the supervisor

## Checks

- `make test`
- `make lint`
- `make schema`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

2026-12-28, structured records in `tri/evidence/T-DR12B8G3DP4TA-*.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- backend-tests: the whole suite in eight groups at the same time: all passed.
- mobile-analyze: no issues. mobile-tests: all passed.

The tests were written together with the code, not seen failing first. The two review screens were tested in
Arabic, right to left, by widget tests; not on a phone or emulator.

Also changed outside the expected files: `backend/apps/media/` (a supervisor may take a sensor image), the
sensor texts in `mobile/l10n/sensor/`, the app models, the Arabic translations and the documents.
