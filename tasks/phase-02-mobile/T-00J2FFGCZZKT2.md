# T-00J2FFGCZZKT2: P2.10a Nanopix Bridge client package

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.10

## Priority

P2

## Risk

High

## Assignee

Zainab19hm

## Requirements

ST-16, SV-16, BR-16; US-27

## Objective

`mobile/packages/nanopix_bridge_client/` is a local package with the client part of the Nanopix Bridge Flutter package (`BridgeClient`, `WaitList`, discovery), tested against a local fake bridge, analyzed and tested by the mobile CI. It writes nothing to disk itself: the app gives it a `BridgeStore`. P2.10 builds the `SensorRepository`, the list and the entry points on it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Sensor image list](../../docs/system-design.md)
- [SRS: ST-16, SV-16, BR-16, US-27, section 9 Sensor bridge](../../docs/SRS.md)
- [Decisions, 2026-12-07 sensor bridge](../../docs/decisions.md)
- [Build prompts, P2.10](../../docs/build-prompts.md)

## In scope

- The client part of the original package, with the disk cache (Hive) replaced by a storage interface and an in-memory implementation
- Pairing code and session token kept out of logs, exception texts and `toString`
- Finding the bridge by clinic number; one clear that empties the connection, the list and the stored data
- Mobile CI tests the package; ADR; README

## Out of scope

- The bridge program and the example app of the original; cloud push; opening screens from an export
- `SensorRepository`, screens, entry points, secure storage and the Android and iOS settings: P2.10 (T-5B48MXMQHFQ06)

## Dependencies

- T-BYZYVAW08R03S (P1.13 Nanopix sensor bridge link (recover or rebuild))

## Blocking decisions

N/A

## Applicable ADRs

- ADR-C5SVB6GZV3TAM (Accepted: Zainab's decision, 2026-12-22)

## Expected files

- `mobile/packages/nanopix_bridge_client/`
- `mobile/pubspec.yaml`
- `mobile/pubspec.lock`
- `mobile/README.md`
- `.github/workflows/mobile-ci.yml`
- `tri/adr/`
- `tasks/phase-02-mobile/T-5B48MXMQHFQ06.md`
- `README.md`

## Implementation steps

1. ADR
2. Package: storage interface, client, list, discovery, with tests against a local fake bridge
3. Path dependency in the app; CI step; README

## Required tests

- Pairing accepted; refused (wrong code, too many attempts, a bridge of another clinic)
- Session token expired: over the WebSocket and over HTTP
- Reconnect after the connection drops; the bridge found again at a new address
- Discovery picks the bridge by clinic number
- The list is newest first; the last list is shown before connecting
- Clearing leaves nothing in memory or in the store, also with a download or a connection under way
- The pairing code and the token are in no log, exception text or `toString`

## Acceptance criteria

- The package has no disk access and no dependency besides `dio` and `web_socket_channel`, pinned exactly
- No version already in `mobile/pubspec.lock` moves
- `flutter analyze` covers the package, and CI runs its tests
- The app's full test suite passes
- The pull request is merged on green CI, without Hamza Almawla's review (Zainab's decision, 2026-12-22)

## Checks

- `cd mobile && flutter pub get --enforce-lockfile`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test packages/nanopix_bridge_client/test`
- `cd mobile && flutter test`

## Evidence

Structured evidence: `tri/evidence/T-00J2FFGCZZKT2-20261222.md`; every run exits 0.

- `pub-get` (`--enforce-lockfile`): `mobile/pubspec.lock` gained the path entry of the package only; no version moved.
- `analyze`: no issues. A line that breaks the app's rules, put in the package for a moment, was reported, so the package is covered.
- `package-tests`: 43 passed, against a fake bridge on this computer.
- `app-tests-1` and `app-tests-2`: the app's full `flutter test` in two halves run side by side, 730 and 784 passed. Together they cover all of `mobile/test/`. They ran while the last change inside the package was being committed; the app does not import the package yet.
- With the session check or the write order taken out of the client for a moment, the "chair is freed" tests failed, as they should.

Not tested: a real bridge, a phone, Android or iOS network permissions (P2.10).

Notes:
- The export history and its payload class were left out: the list carries each image's paths.
- The ADR is accepted on Zainab's decision of 2026-12-22. Hamza Almawla has not reviewed it; the pull request lists the points to read.
