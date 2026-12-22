# T-1BT04Q4JRY7NP: P3.1d Privacy page, Sentry and uptime check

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

P2

## Risk

Low

## Assignee

hamzaalmawla

## Requirements

NFR-14

## Objective

The backend serves /privacy/ in Arabic and English, sends errors to Sentry when SENTRY_DSN is set (backend and app), and an uptime check watches /health/.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 12](../../docs/system-design.md)
- [Build prompts, Phase 3](../../docs/build-prompts.md)

## In scope

- Privacy view and template
- Sentry SDK in backend settings and in the app's monitoring module
- Uptime check config

## Out of scope

- Choosing the Sentry account (to be confirmed)

## Dependencies

- T-87JBFKMGQ1V3C (P2.1a Flutter project skeleton, pinned packages and mobile CI)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/core/`
- `backend/config/settings/`
- `backend/config/urls.py`
- `backend/templates/privacy.html`
- `backend/locale/ar/LC_MESSAGES/django.po`
- `mobile/lib/core/monitoring/`
- `mobile/test/core/monitoring/`
- `deploy/.env.example`

## Implementation steps

1. Privacy page
2. Sentry wiring (off without DSN)

## Required tests

- /privacy/ renders in both languages
- No Sentry call without a DSN

## Acceptance criteria

- Tests pass

## Checks

- `make lint`
- `make test`
- `make schema`
- `make openapi (no diff in docs/openapi.yaml)`

## Evidence

N/A
