# T-7Y90GPYM5T64V: P3.1a Production backend image: multi-stage, non-root, gunicorn

## Status

In Progress

## Specification status

Specified

## Phase

03-integration

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P3.1

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

NFR-04

## Objective

The backend Dockerfile builds a multi-stage non-root production image with gunicorn and collected static files, and the full backend test suite passes inside it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 12](../../docs/system-design.md)
- [Build prompts, Phase 3](../../docs/build-prompts.md)

## In scope

- `backend/Dockerfile` prod target
- gunicorn pinned in pyproject and uv.lock

## Out of scope

- Compose and nginx (P3.1b)

## Dependencies

- T-AJZAJ3Z3387GF (Resolve the two open pull requests (#16 Damascus-time test fix, #19 Windows .\run))

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/Dockerfile`
- `backend/pyproject.toml`
- `backend/uv.lock`
- `backend/.dockerignore`

## Implementation steps

1. Add the prod stage
2. Run the tests in the prod image

## Required tests

- Container runs as a non-root user
- Tests pass inside the production image

## Acceptance criteria

- Image builds and tests pass in it

## Checks

- `docker build --target prod backend`
- `make test`

## Evidence

N/A
