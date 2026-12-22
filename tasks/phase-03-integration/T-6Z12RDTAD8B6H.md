# T-6Z12RDTAD8B6H: P3.1b Production compose, nginx with HTTPS, nightly encrypted backups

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

High

## Assignee

Zainab19hm

## Requirements

NFR-04, NFR-05

## Objective

deploy/docker-compose.prod.yml runs nginx (HTTPS, static files, upload limit), web, worker, beat, db, redis, Garage and a nightly encrypted backup kept 30 days, with a runbook in deploy/README.md.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 12](../../docs/system-design.md)
- [Build prompts, Phase 3](../../docs/build-prompts.md)

## In scope

- `deploy/docker-compose.prod.yml`, `deploy/nginx/`, `deploy/backup/`, `deploy/README.md`

## Out of scope

- The server itself (to be confirmed)

## Dependencies

- T-7Y90GPYM5T64V (P3.1a Production backend image: multi-stage, non-root, gunicorn)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `deploy/docker-compose.prod.yml`
- `deploy/nginx/`
- `deploy/backup/`
- `deploy/README.md`
- `deploy/.env.example`

## Implementation steps

1. Compose file
2. nginx config
3. Backup job
4. Runbook

## Required tests

- HTTP redirects to HTTPS (local certificate)
- A backup is made and restored once into a scratch database
- Unsigned photo URL refused

## Acceptance criteria

- Stack starts locally with the prod compose file

## Checks

- `docker compose -f deploy/docker-compose.prod.yml config`

## Evidence

N/A
