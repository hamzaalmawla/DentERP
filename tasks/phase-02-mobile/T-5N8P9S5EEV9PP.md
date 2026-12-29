# T-5N8P9S5EEV9PP: P2.11i Faster first opening and smoother screens of the iPhone web app

## Status

Planned

## Specification status

Unrevised

## Phase

02-mobile

## Lane

N/A

## Build prompt

N/A

## Priority

P2

## Risk

Medium

## Assignee

N/A

## Requirements

NFR-01

## Objective

The iPhone web app opens faster the first time and its screens feel smoother, measured before and after on the same phone and network.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [The trial](../../docs/pwa-trial.md): the first opening takes about 10 s; the tester (Hamza, 2026-12-29) found the app usable and wants it faster in general, not now

## In scope

- Measure first: which part of the first opening and which screens are slow. Which screens: to be confirmed by Hamza
- The size of what is downloaded, and what is compressed or kept on the phone. The nginx part is shared with T-BWF811EGP9SXY

## Out of scope

Android, unless the same change helps it.

## Dependencies

- T-6ET3TQT13SQ77
- T-EKPN8XCCD7GJ4

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

N/A

## Implementation steps

1. 

## Required tests

Positive, negative, and failure-path tests for the change.

## Acceptance criteria

Binary, independently verifiable criteria.

## Checks

N/A

## Evidence

N/A
