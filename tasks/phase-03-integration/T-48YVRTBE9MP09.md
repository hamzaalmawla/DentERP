# T-48YVRTBE9MP09: Setup guide for Nanopix Bridge on a clinic PC

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

B

## Build prompt

N/A

## Priority

P2

## Risk

Low

## Assignee

Zainab19hm

## Requirements

ST-16; SV-16; DB-25

## Objective

Somebody who has never seen Nanopix Bridge can connect a clinic's PC to DentERP by following one page.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- `docs/nanopix-bridge-setup.md`: the upload key, the settings on the PC, export as JPEG or PNG, a try, renewing the key, what to do when images do not arrive
- README links to it

## Out of scope

- Changes in Nanopix Bridge itself and the try on a real clinic PC: they stay in T-FEVP4P6X7K9MA
- The server and the app

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `docs/nanopix-bridge-setup.md`
- `README.md`
- `docs/flows-and-gaps.md`
- `tasks/phase-03-integration/T-FEVP4P6X7K9MA.md`

## Implementation steps

- Read the settings the bridge really has
- Write the guide
- Follow it against a local server

## Required tests

- The bridge's own upload code sends an image to a local server with the settings of the guide; with the server stopped the image waits, and arrives once when the server is back

## Acceptance criteria

- Every setting named in the guide exists in the bridge, and every dashboard field exists in DentERP

## Checks

- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn

## Evidence

2026-12-28, structured records in `tri/evidence/T-48YVRTBE9MP09-*.md`:

- backend-static: ruff, formatting, no missing migration, translations compile, OpenAPI schema valid.
- The try, by hand, with the bridge's own queue and upload code and the settings of the guide, against a local
  server: an image arrived in under a second; a file that is no image was refused; with the server stopped an
  image waited without using up attempts and arrived once when the server was back; with a replaced key an image
  was refused, and arrived after "retry failed uploads".
- An upload URL without the last `/` gives a redirect (301), which the bridge's code takes for a success.

Not tried: the bridge's own window, Nanopix, and a real clinic PC (T-FEVP4P6X7K9MA). Only documents changed.
