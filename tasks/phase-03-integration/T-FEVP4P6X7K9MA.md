# T-FEVP4P6X7K9MA: Nanopix Bridge uploads to DentERP: settings, retries and setup guide

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

A and B

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

ST-16; US-27

## Objective

A clinic's PC is set up to upload to DentERP by following a guide, and no image is lost when the internet or the server is down.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions, 2026-12-27, Sensor images go through the server](../../docs/decisions.md)
- [Contracts](../../docs/contracts.md)

## In scope

- In the bridge's own project (outside this repository): do not give up on an image while the server cannot be reached (today it stops after 8 failed attempts), and check the DentERP server instead of 1.1.1.1 to know it is online
- `docs/nanopix-bridge-setup.md`: the settings (`provider`, `rest_upload_url`, `rest_api_key`), export as JPEG or PNG, renewing the key (written with T-48YVRTBE9MP09; correct it after the try)
- Also in the bridge's own project: a redirect answer (301) is taken for a success, so the image is lost
- A try on a real clinic PC against staging

## Out of scope

- The server and the app

## Dependencies

- T-6R35ZM9XHXRMV (X-ray sensor images through the server)
- T-DEMJ96XJNZTEG (staging)

## Blocking decisions

The university provides the server and its domain (to be confirmed).

## Applicable ADRs

N/A

## Expected files

- `docs/nanopix-bridge-setup.md`

## Implementation steps

1. Bridge changes in its project
2. Guide
3. Try on staging

## Required tests

- Server down for a day, then up: every image arrives once

## Acceptance criteria

- An image exported in Nanopix is on a phone on mobile data within 5 seconds

## Checks

N/A

## Evidence

N/A
