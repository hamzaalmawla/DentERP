# T-00J2FFGCZZKT2: P2.10a Nanopix Bridge client package

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab); Hamza Almawla reviews first (new package)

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

- ADR-C5SVB6GZV3TAM (Proposed: Hamza Almawla has not agreed yet)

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
- The pull request waits for Hamza Almawla's review

## Checks

- `cd mobile && flutter pub get --enforce-lockfile`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test packages/nanopix_bridge_client/test`
- `cd mobile && flutter test`

## Evidence

N/A
