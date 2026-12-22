# T-CXP91CXJKJ6E0: P3.1c Staging deploy workflow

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

N/A

## Objective

A merge to main builds and pushes the image and deploys staging over SSH (compose pull, up, migrate), with secrets only in the GitHub staging environment.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 12](../../docs/system-design.md)
- [Build prompts, Phase 3](../../docs/build-prompts.md)

## In scope

- `.github/workflows/deploy-staging.yml`

## Out of scope

- Production deploy (a person does it)

## Dependencies

- T-6Z12RDTAD8B6H (P3.1b Production compose, nginx with HTTPS, nightly encrypted backups)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `.github/workflows/deploy-staging.yml`

## Implementation steps

1. Workflow with environment secrets

## Required tests

- actionlint passes
- Dry run against a local SSH target or to be confirmed when the server exists

## Acceptance criteria

- Workflow exists and is valid

## Checks

- `actionlint .github/workflows/deploy-staging.yml`

## Evidence

N/A
