# T-DEMJ96XJNZTEG: P3.1e Staging server up with demo data and a staging app build

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

A and B together

## Build prompt

P3.1

## Priority

P1

## Risk

High

## Assignee

N/A

## Requirements

NFR-04

## Objective

Staging runs on a real server over HTTPS with seed_demo loaded, and a staging build of the app points to it.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 12](../../docs/system-design.md)
- [Build prompts, Phase 3](../../docs/build-prompts.md)

## In scope

- Server provisioning per deploy/README.md
- seed_demo
- Staging app flavour

## Out of scope

- Production

## Dependencies

- T-CXP91CXJKJ6E0 (P3.1c Staging deploy workflow)
- T-1BT04Q4JRY7NP (P3.1d Privacy page, Sentry and uptime check)
- T-E67W4NTZERG0J (P2.2c Profile, switch role, language and FCM device registration)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `deploy/README.md`

## Implementation steps

1. Provision (a person handles the server account and DNS)
2. Deploy
3. Build the staging app

## Required tests

- /health/ is 200 over HTTPS
- The staging app logs in as each demo role

## Acceptance criteria

- Staging reachable and seeded

## Checks

- `curl -fsS https://<staging-host>/health/`

## Evidence

N/A
