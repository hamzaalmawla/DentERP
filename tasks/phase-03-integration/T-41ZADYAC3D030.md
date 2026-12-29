# T-41ZADYAC3D030: Nanopix Bridge marks an image Done when it was taken in the app

## Status

Planned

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

N/A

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

N/A
