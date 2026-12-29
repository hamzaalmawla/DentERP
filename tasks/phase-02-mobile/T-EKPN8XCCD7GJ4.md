# T-EKPN8XCCD7GJ4: P2.11b Client agreement on the PWA, and the SRS and design changes

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A and B together

## Build prompt

P2.11 (PWA handoff, 2026-12-22)

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

NFR-11, NFR-14; SRS, supported platforms and push notifications

## Objective

The client has answered on the PWA, the decision is no longer "proposed", and the SRS, the design and the other documents describe an Android app and an iPhone PWA.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions](../../docs/decisions.md): 2026-12-25, "iPhone as a PWA (proposed)"
- [SRS](../../docs/SRS.md)
- [System design](../../docs/system-design.md)
- [Acceptance script](../../docs/acceptance-r1.md)

## In scope

- The three questions to the client, with the answers written in `docs/decisions.md`:
  1. Is a PWA instead of a native iPhone app acceptable?
  2. Is it acceptable that the iPhone has no direct Nanopix sensor images?
  3. Is iOS 16.4 acceptable as the minimum? The SRS says iOS 15
- `docs/SRS.md`: the description of the app, supported platforms, NFR-11, NFR-14, push notifications
- `docs/system-design.md`: push, app builds (TestFlight), the `mobile-release` workflow, web storage and security
- `docs/acceptance-r1.md`: the PWA in place of the iOS build, the iPhone version, US-27 on Android only
- `docs/project-status.md`, `docs/build-prompts.md`, `README.md`, `mobile/README.md`: "Android and iOS"

## Out of scope

- App code
- Removing `mobile/ios/`: it stays, so the App Store is possible later

## Dependencies

- T-3EAZ668WHB202 (P2.11a PWA trial on a real iPhone in Syria)

## Blocking decisions

The answers of the client. Nobody on the team can give them.

## Applicable ADRs

N/A

## Expected files

- `docs/decisions.md`
- `docs/SRS.md`
- `docs/system-design.md`
- `docs/acceptance-r1.md`
- `docs/project-status.md`
- `docs/build-prompts.md`
- `README.md`
- `mobile/README.md`

## Implementation steps

1. A person asks the client
2. Record the answers
3. Change the documents to match them

## Required tests

- A search for "iOS", "TestFlight" and "App Store" in the documents finds nothing that contradicts the decision

## Acceptance criteria

- The three answers are in `docs/decisions.md` with their date
- Every document in Expected files matches them

## Checks

- `node ~/.tri/scripts/tri.mjs validate`

## Evidence

Answers of the faculty, passed on by Hamza on 2026-12-29 and written in `docs/decisions.md`: yes to the web app, yes to iOS 16.4. The question about sensor images fell away on 2026-12-27.

- The SRS and the design are at version 1.6. A search for "TestFlight", "App Store", "iOS 15" and "Android and iOS" finds only history and later releases.
- `docs/acceptance-r1.md`: US-27 stays for both phones, because sensor images reach the iPhone too.
