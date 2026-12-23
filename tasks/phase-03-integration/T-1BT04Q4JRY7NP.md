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
- T-AN9VXEFED95FH (P3.1f Sentry packages in the backend and the app)

## Blocking decisions

N/A

## Applicable ADRs

- ADR-B1MV69Z2CRVTJ (Proposed)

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

**Not done yet.** Error reports are not connected: the Sentry packages wait for T-AN9VXEFED95FH and the review of ADR-B1MV69Z2CRVTJ. The page and the uptime check are finished.

Structured evidence: `tri/evidence/T-1BT04Q4JRY7NP-20261223.md` (on the branch merged with `main` at e46f40f) and `-20261222.md` (before the merge). In the first, one `make-test` record has exit 1: the containers did not start because Windows had reserved the database port, so no test ran. The record after it is the full run.

- `make-test`: the full pytest suite, in six parts at once, each with its own database: 2488 passed, 57 skipped.
- `make-lint`, `make-schema`, `make-openapi`, `openapi-no-diff`, `migrations-check`: exit 0.
- `mobile-test`: the full `flutter test`, 1525 passed, and `flutter analyze` without issues.
- `actionlint` on the uptime workflow: no findings. Its script was run by hand: 200 passes; 404, plain HTTP and an unknown host fail.
- `/privacy/` was checked in a browser: Arabic right to left (desktop and phone width) and English.
- By hand, without a record: `start_error_reports` and `scrub_event` with the real `sentry-sdk` 3.1.0 in a throwaway container and nothing sent. No personal data was left in the events.

What is there: `/privacy/`; `error_reports.py` and `error_reports.dart` (start guard and what a report may contain; nothing calls them yet); `uptime-check.yml`.

Left, when the packages are in: call the start functions (backend settings; `mobile/lib/main.dart`, which is outside Expected files), add `SENTRY_DSN` to the settings and `deploy/.env.example`, report logged errors too (the ADR says how), and add a sentence about error reports to `/privacy/`.

To be confirmed, by a person: the privacy text, how long patient records are kept and the contact (faculty); the Sentry project and its DSN; the repository variable `HEALTH_URL` once the server exists. Until then the uptime check has not run on GitHub.

Outside Expected files: `.github/workflows/uptime-check.yml` (there was no place for it), `README.md`, `docs/decisions.md`, the ADR and the new task.
