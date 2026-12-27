# T-FHM8SN6ZA73MD: The flow document and the list of gaps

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

P1

## Risk

Low

## Assignee

Zainab19hm

## Requirements

US-03; DB-12

## Objective

Both developers can read in `main` how each role works today and which gaps are left, with their order.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- `docs/flows-and-gaps.md`: the flow of each role, the gaps found on 2026-12-27, what was not tested, and the questions for the clinic
- G1 and G2 marked as solved

## Out of scope

- Fixing the other gaps: each is its own task

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- docs/flows-and-gaps.md

## Implementation steps

1. Bring the document up to date with `main`.

## Required tests

None: a document only.

## Acceptance criteria

- The document is in `docs/` and has no secret, no real person and no patient data
- Every gap named in the text is described in section 4

## Checks

- gaps-described: every G number used in the document has its description

## Evidence

Structured evidence: `tri/evidence/T-FHM8SN6ZA73MD-20261227.md`.

- `gaps-described`: all 20 gaps are described.
- Read through by hand: no secret, no real person, no patient data. The gaps were found on demo data.
