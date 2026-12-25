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

- ADR-B1MV69Z2CRVTJ (Accepted)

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

Structured evidence: `tri/evidence/T-1BT04Q4JRY7NP-20261225.md` for the finished task (the two earlier files cover the page and the uptime check), all exit 0:

- `make-test`: the full pytest suite, in nine parts at once, each with its own database and cache: 2492 passed, 57 skipped
- `make-lint`, `make-schema` (with `makemigrations --check`), `make-openapi-no-diff`
- `mobile-analyze`, `mobile-test` (the full `flutter test`, 1533 passed)

Required tests:

- `/privacy/` renders in both languages: `test_privacy_page.py`. In a browser on 2026-12-22, Arabic right to left and English; the sentence about error reports was added later and is covered by the tests only
- No Sentry call without a DSN: `test_error_reports.py` starts the real staging settings in a process of its own, where Sentry is not even imported; `error_reports_test.dart`
- With a DSN, the real libraries send raised and logged errors without personal data: `test_error_reports.py`, `sentry_reports_test.dart`

By hand, without a record: a debug build with a local server in place of Sentry, on an Android 36 emulator. A failed future and a failed timer were reported, and the personal data in their messages was not. This found that `sentry_flutter` hands reports to the Android SDK, which is off; the app now sends them over HTTP itself.

To know:

- A report made without a network is lost
- An error in a timer reaches Sentry without its type, as `UncaughtError`, with its place in the code

Left for a person: the faculty confirms the privacy text, how long patient records are kept and the contact; the Sentry project, its DSN and "Prevent Storing of IP Addresses"; the repository variable `HEALTH_URL` once the server exists. Until then the uptime check has not run on GitHub.

Outside Expected files: `mobile/lib/main.dart`, `.github/workflows/uptime-check.yml`, `README.md`, `mobile/README.md`, `deploy/README.md`, `docs/decisions.md`.
