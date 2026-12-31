# T-41ZADYAC3D030: Nanopix Bridge marks an image Done when it was taken in the app

## Status

In Progress

## Specification status

Specified

## Phase

03-integration

## Lane

B

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

DB-25, ST-16; BR-16; US-27

## Objective

When an image is attached in the app, Nanopix Bridge on the clinic's PC moves its file to "Taken (backup)" and marks the patient Done, with nobody touching the PC.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS: DB-25, ST-16, BR-16, US-27 and section 9](../../docs/SRS.md)
- [Bridge set-up guide](../../docs/nanopix-bridge-setup.md)

Seen on 2026-12-29 at the clinic: a student attached an X-ray in the app, but Nanopix Bridge on the
clinic's PC still showed it as Waiting and left the file in the export folder. Students work on the
phone and do not open the Bridge, so nobody marks it there and the waiting list only grows.

The Bridge can already move a file and mark it taken (`take_export` in `desktop/bridge/engine.py`); it
only needs to hear about it. Its source, now 1.3.1, is not in any Git
repository: it is the `dental-prog/nanopix-bridge` folder on `Zainab19hm`'s laptop. Whoever claims
this task asks for a copy first.

## In scope

- While uploads are on and sent images are still waiting, the Bridge asks the server every few seconds which were taken, and files them like the Done button does
- A patient with several images is marked Done only when all of them were taken
- After an outage, or a restart of the PC, it catches up with what was taken meanwhile
- A file that is open in another program is tried again; an older server without the route changes nothing
- The Bridge's log says that the image was taken in the app
- A new version and installer, and the set-up guide in this repository

## Out of scope

- The server route (the task this one depends on)
- Erasing files: they are moved, never deleted
- Any change in NanoPix

## Dependencies

T-D3E3EY4WEWXG2

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- docs/nanopix-bridge-setup.md

## Implementation steps

1. The provider asks the server; the sync worker files what comes back.
2. Tests, then the installer.
3. On the clinic's PC: install, attach one test image on a phone, see it move. A person does this.

## Required tests

In the Bridge: one image, several images of one patient, an outage, a restart, a locked file, a file already moved by hand, an old server that answers 404, a refused key, uploads switched off.

## Acceptance criteria

- Within 15 seconds of the attach on the phone, the file is in "Taken (backup)" and the patient is Done
- An image nobody attached stays Waiting
- No file is lost or moved twice in any of the tests
- Checked on a real PC with a real phone

## Checks

- bridge-tests: pytest in the nanopix-bridge desktop folder

## Evidence

Structured evidence: `tri/evidence/T-41ZADYAC3D030-20261230.md`.

Built as Nanopix Bridge 1.4.0, in the `dental-prog/nanopix-bridge` folder on `Zainab19hm`'s laptop (installer
`desktop/dist/NanopixBridgeSetup.exe`, SHA-256 `757909321b565e245641dd154d0c7291dfb1afbae09c67aca8ff532a4aad4e91`; not signed).

- `bridge-tests`: the whole Bridge suite, 139 tests pass, 35 of them new (every case in Required tests).
- The built 1.4.0 program against a real DentERP server with demo data, images attached through the app's API by a
  supervisor: filed and Done 1.3 to 4.2 seconds after the attach; a patient with two images Done only after the
  second; an image nobody attached stayed Waiting; a file open in another program moved 4.9 seconds after it was
  closed, with no second copy; caught up after the Bridge was killed (1.0 second after the start) and after the
  server was down (14.5 seconds; up to 30).
- Found and fixed on the way: a refused move left a copy in the backup folder, and an image arriving at the same
  moment could drop off its patient's entry.

- With a real phone (2026-12-30): Zainab attached an image in the app on an Android 13 phone, connected by cable to a
  test server on the laptop, where 1.4.0 ran. The file was in "Taken (backup)" and the patient Done 3 seconds after
  the attach; the image nobody attached stayed Waiting. The images were made up, not NanoPix exports.

**Not done: the same on the clinic's PC** (step 3). Hamza decided on 2026-12-31 to close the task without it; it is now part of
T-4MWZMZN6ZQAMF (docs/decisions.md). The steps: install 1.4.0 over 1.3.1, set Provider
to `rest` with a valid key, export one test image, attach it on the phone, and see the file move to "Taken (backup)"
and the patient turn Done within 15 seconds.

Known limit: the server allows 120 requests a minute from one internet address, and each PC with waiting images uses
12. About ten such PCs behind one address would reach it.
