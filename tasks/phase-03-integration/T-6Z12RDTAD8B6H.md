# T-6Z12RDTAD8B6H: P3.1b Production compose, nginx with HTTPS, nightly encrypted backups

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

Structured evidence: `tri/evidence/T-6Z12RDTAD8B6H-20261222.md`. Everything ran on a developer's laptop (Docker Desktop) in a copy of `deploy/` laid out as on the server, with throwaway secrets and a host name that exists only there. A local S3 server stood for the off-server storage. Later commits changed only the interval of certbot's health check and the place of the variables in `.env.example`; `compose-config`, `certificate-and-second-stack` and `env-example-test` ran after the first of the two, the last one after both.

- `compose-config` (the task's Check): the prod compose file is valid with a filled `.env`. By hand, without a record: an untouched copy of `.env.example` is refused, and so are development settings and example secrets.
- `stack-starts`: the first setup of the runbook, from empty volumes. All eight services of section 12 healthy; only nginx publishes ports; nginx cannot reach the database; the application containers do not get the backup key or Garage's admin token. The first recorded run has exit status 1: beat needs about 4 minutes to become healthy on a new database and the check waited 90 seconds. It passed with a longer wait.
- `https-static-photos-env-tests`: `/health/` 200 over HTTPS; HTTP answers 301 to HTTPS; the 13 static files of the login page load; an unknown host name gets no answer; a 20 MB upload reaches Django and 22 MB gets 413. A photo uploaded through the API: the worker made its thumbnail (one real job), the signed links open on the public address, and 403 without a signature, with a changed one, with that of another file, for a listing, a write and a delete.
- `backup-and-restore`: the files at the off-server storage show no content and no names; another key cannot restore; the backup restored into a scratch database has the same row count in all 86 tables (4851 rows); restoring over the live database is refused; a deleted photo came back unchanged; the nightly run started by itself at the set time.
- `backup-failure-and-retention`: a backup of 31 days is removed and one of 29 days is kept; with the storage away or no target set, the exit status is not 0, the log says BACKUP FAILED, the service is unhealthy and old backups stay; an empty photo storage does not empty the copy.
- `certificate-and-second-stack`: the runbook's certbot command and a renewal, against Pebble (Let's Encrypt's test server, run locally); nginx loaded both certificates by itself. A second stack with the production settings ran beside the first on another address, with its own data; `seed_demo` is refused there.
- `deploy-roll-back-go-live`: the runbook's deploy, with the static files of the new image, the roll back, and going live with a restored database. The site was away about 6 to 8 seconds while `web` was replaced.
- `env-example-test`: `tests/test_env_example.py` and `tests/test_settings.py`, 22 passed. No backend code changed, so the full suite was left to CI.

Also outside Expected files: `README.md` (where to find the runbook) and `docs/decisions.md`.

Not done: nothing ran on a server, and no real certificate, domain, registry, mail server, Firebase key or off-server storage was used. NFR-04 still needs one restore on the real server before go-live. Two stacks on one server need two IPv4 addresses.
