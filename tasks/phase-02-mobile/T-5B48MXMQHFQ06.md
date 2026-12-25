# T-5B48MXMQHFQ06: P2.10 Sensor image list from Nanopix Bridge

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.10

## Priority

P2

## Risk

High

## Assignee

hamzaalmawla

## Requirements

ST-16, SV-16, BR-16; US-27

## Objective

A seated student or a clinic supervisor finds the clinic's Nanopix Bridge by number, pairs with the code (kept in secure storage), on Android sees the image list newest first with previews and attaches an image as an X-ray through the upload queue; the list and cache clear when the chair is freed.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)
- [Project status](../../docs/project-status.md)

## In scope

- `features/sensor/` with a `SensorRepository` wrapping the Nanopix Bridge client (`BridgeClient`, `WaitList`, discovery)
- Entry points from the diagnosis X-ray step and the step submit screen, on Android only

## Out of scope

- The bridge program itself
- The iPhone PWA (proposed, decisions.md 2026-12-25): a browser cannot search the local network, and an HTTPS page normally cannot call an HTTP device. iPhone users upload the X-ray as a photo. To be confirmed by the client; the Android work does not wait for the answer

## Dependencies

- T-BYZYVAW08R03S (P1.13 Nanopix sensor bridge link (recover or rebuild))
- T-FW8GN2CTJ7ACP (P2.3b Upload queue for photos and X-rays)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)
- T-00J2FFGCZZKT2 (P2.10a Nanopix Bridge client package)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/sensor/`
- `mobile/test/features/sensor/`
- `mobile/l10n/sensor/`

## Implementation steps

1. Bring in the bridge client package (new dependency: write an ADR)
2. Repository, list view, attach action

## Required tests

- Pairing code stored securely and never logged
- Attach queues an upload with kind xray
- Cache cleared when the chair is freed

## Acceptance criteria

- US-27 criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/sensor`

## Evidence

Structured evidence: `tri/evidence/T-5B48MXMQHFQ06-20261225.md`, all exit 0: `mobile-strings`, `mobile-analyze`, `mobile-test-sensor`, `mobile-test` (the full `flutter test`, 1581 passed).

Required tests, in `mobile/test/features/sensor/`; the repository tests use the real client and store against a fake bridge on this computer:

- Pairing code stored securely and never logged: `sensor_store_test.dart`, `test_us27_the_code_is_never_logged`
- Attach queues an upload with kind xray: `sensor_entry_points_test.dart` (diagnosis and step), `test/core/uploads/upload_service_test.dart`
- Cache cleared when the chair is freed: `test_br16_a_freed_chair_clears_the_list_the_session_and_the_code`, `test_br16_a_freed_chair_closes_the_image_and_empties_the_list`

By hand, without a record: the list in Arabic, right to left, on an Android 36 emulator with made-up images.

Not checked: a real Nanopix Bridge, a real sensor image and the clinic's Wi-Fi, so also not the 5 seconds of US-27. A person tries it in the clinic with an Android phone.

Not built: a supervisor cannot attach an image (T-DR12B8G3DP4TA); no entry on the student's home.

Outside Expected files: the entry points (`student/diagnosis/`, `student/cases/`, `supervisor/clinic_today/`, `supervisor_routes.dart`, `app.dart`), `core/uploads/` (queue an image from memory), the `INTERNET` permission in the main Android manifest (release builds had no network without it), their tests, `README.md`, `mobile/README.md`, `docs/decisions.md`.
