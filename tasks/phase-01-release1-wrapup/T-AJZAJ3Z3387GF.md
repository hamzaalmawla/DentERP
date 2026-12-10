# T-AJZAJ3Z3387GF: Resolve the two open pull requests (#16 Damascus-time test fix, #19 Windows .\run)

## Status

Planned

## Specification status

Specified

## Phase

01-release1-wrapup

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

N/A

## Priority

P1

## Risk

Low

## Assignee

N/A

## Requirements

NFR-12

## Objective

Pull requests #16 and #19 are either merged with green CI or closed with a comment saying where their change already lives, and Windows developers can start everything with one command if #19 is kept.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Project status](../../docs/project-status.md)

## In scope

- Compare #16 with the later fixes already on main (`9dbd54c`, `e42c1c5`); merge only what is still missing
- Rebase #19 (`run.cmd`, `.gitattributes`, Dockerfile change, README) on main and check it starts the stack on Windows

## Out of scope

- Any other startup tooling

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/patients/tests/test_repositories.py`
- `backend/apps/patients/testing/fakes.py`
- `run.cmd`
- `.gitattributes`
- `backend/Dockerfile`

## Implementation steps

1. Read both pull requests and the commits on main that touched the same tests
2. Rebase or close each one; write the reason in the pull request

## Required tests

- The patients repository tests pass at 21:00–24:00 UTC (run with a frozen clock at 22:30 UTC)
- `.\run` brings the stack up and `/health/` answers 200 on Windows

## Acceptance criteria

- Neither pull request is open
- Main's CI is green after the merge

## Checks

- `make test ARGS="apps/patients"`

## Evidence

N/A
