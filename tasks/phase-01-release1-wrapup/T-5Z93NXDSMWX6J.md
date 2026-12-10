# T-5Z93NXDSMWX6J: Turn on the Trello mirror (secrets and board variable)

## Status

Done

## Specification status

Specified

## Phase

01-release1-wrapup

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

N/A

## Priority

P0

## Risk

Low

## Assignee

hamzaalmawla

## Requirements

N/A

## Objective

The GitHub repository has the TRELLO_API_KEY and TRELLO_TOKEN secrets and the TRELLO_BOARD_ID variable, so every tri task appears on the Trello board and moves between lists by itself.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- A person creates the Trello Power-Up key and token (a credential: never typed by an AI tool) and saves them as repository secrets
- Set the variable TRELLO_BOARD_ID to `XPP79w6H`
- Run the `trello-mirror` workflow once by hand and check the board

## Out of scope

- Changing the mirror script

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- N/A

## Implementation steps

1. Create the key at https://trello.com/power-ups/admin, then a token for it with read and write access
2. GitHub → Settings → Secrets and variables → Actions: add the two secrets and the variable
3. Actions → trello-mirror → Run workflow

## Required tests

- The workflow log shows cards created or moved, not the 'mirror skipped' notice

## Acceptance criteria

- Every tri task has a card on the board in the list that matches its state

## Checks

- N/A (manual step by a developer)

## Evidence

- mirror-run (exit 0): the trello-mirror workflow run 48548707971 on main created 45 task cards (5 in To Do, 40 in Backlog) and moved the P2.1 and P3.2 cards to To Do; checked on the board afterwards.
- secrets-present (exit 0): TRELLO_API_KEY and TRELLO_TOKEN secrets and the TRELLO_BOARD_ID variable (XPP79w6H) exist on the repository. A first token was rejected (401); Hamza set a new one and the next run passed.
