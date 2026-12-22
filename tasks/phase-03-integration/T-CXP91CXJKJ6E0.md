# T-CXP91CXJKJ6E0: P3.1c Staging deploy workflow

## Status

Done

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

Structured evidence: `tri/evidence/T-CXP91CXJKJ6E0-20261222.md`. Everything ran on a developer's laptop. The `run` scripts were taken from the workflow file unchanged and run step by step; only the throwaway stack's name and address were set differently.

- `actionlint` (the task's Check, from its official Docker image, version 1.7.12): no findings, shellcheck included.
- `image-starts`: the production image, in the production compose stack with staging settings and throwaway secrets: every migration on an empty database, then nginx, web and worker healthy.
- `broken-images-refused`: an image without `packaging` (the worker fault of P3.1a) and one without Gunicorn: the check fails on both.
- `deploy-rehearsal`: the deploy job from a throwaway runner container, over SSH with throwaway keys, to a throwaway server container prepared with the runbook's first setup, with images from a local registry. A good release: new image running, `/health/` 200 from outside over checked HTTPS, `.env` keeps its secrets and mode, a backup was made. A wrong host key, a wrong key: refused, nothing changed. A failing backup: stops there, the old version still runs. A release whose web process does not start: the job fails, and the roll back it describes works. In every case the output has no address, host name or secret (the domain's own mask command aside, which GitHub hides).
- By hand, without a record: a missing secret and a missing `.env` are named; publishing the same tag again keeps the first image; both "skipped" messages.

Found by the rehearsal: a changed `deploy/nginx/` had no effect after the runbook's deploy, because nginx kept running. The runbook and the workflow now restart it.

Also outside Expected files: `README.md` and `deploy/README.md`.

Not done: no real server, GitHub environment, secret, variable or registry package exists, so signing in and pushing to ghcr.io, GitHub's masking of the secrets, and the deploy job on GitHub itself have not run.
