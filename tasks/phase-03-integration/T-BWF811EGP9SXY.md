# T-BWF811EGP9SXY: P3.1g Serve the PWA from nginx

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P3.1 (PWA handoff, 2026-12-22)

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

NFR-04, NFR-05, NFR-11

## Objective

The production compose serves the PWA over HTTPS on the domain of the API, under a path of its own, and a new release reaches the users without a reinstall.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions](../../docs/decisions.md): 2026-12-25, "iPhone as a PWA (proposed)"
- [System design, section 12](../../docs/system-design.md)
- [deploy/README.md](../../deploy/README.md)
- `deploy/nginx/templates/`, `deploy/nginx/release.sh`

## In scope

- A path of its own (`/app/` unless something speaks against it), on the same domain as the API, so no CORS setup is needed
- How the web build reaches nginx, and how a release replaces it
- Caching: the entry files (`index.html`, the bootstrap file, the manifest, the service worker) are asked for each time; the rest may be kept
- The right types for `.wasm` and the headers that drift and the engine need, without changing those of the dashboard
- A strict `Content-Security-Policy` for `/app/` (point 9 of the ADR), tried with the engine, drift and the photo upload

## Out of scope

- The web build itself: T-6ET3TQT13SQ77
- The staging server: T-DEMJ96XJNZTEG

## Dependencies

- T-6ET3TQT13SQ77 (P2.11c Flutter web build: manifest, icons, drift in the browser, CI)

## Blocking decisions

The client agrees to the PWA and the trial passes (T-3EAZ668WHB202, T-EKPN8XCCD7GJ4).

## Applicable ADRs

- [ADR-7ZADWZVWJH4CF](../../tri/adr/ADR-7ZADWZVWJH4CF-login-and-patient-data-in-the-browser.md)

## Expected files

- `deploy/nginx/`
- `deploy/docker-compose.prod.yml`
- `deploy/README.md`
- `deploy/.env.example`
- `.github/workflows/deploy-staging.yml`

## Implementation steps

1. The path and the headers
2. The build in the release
3. An update, tried with two builds

## Required tests

- The app opens at its path, and again when a page inside it is reloaded
- `/dashboard/`, `/api/`, `/static/` and the photo links answer as before
- After a second release a browser that had the first one gets the second

## Acceptance criteria

- Every case in Required tests passes on the production compose, run locally

## Checks

- `docker compose -f deploy/docker-compose.prod.yml config --quiet`
- `docker compose -f deploy/docker-compose.prod.yml exec nginx nginx -t`

## Evidence

`tri/evidence/T-BWF811EGP9SXY-20261229.md`, and tried on the production compose on this computer, with a self-signed certificate and Chrome:

- `/app/` opens and opens again after a reload; login, the database and a photo upload work under the Content-Security-Policy without a violation, and only our own host is called.
- `/dashboard/`, `/api/`, `/static/`, `/health/` answer as before; a photo link answers with its signature only.
- With a second image the same browser got the second release at its next start and stayed logged in.
- The workflow passes actionlint. It has not run on GitHub: it runs on `main` only.
- Outside the expected files: `backend/Dockerfile` (the app is inside the backend image) and `mobile/web/`, `mobile/test/core/web/` (no inline script).
