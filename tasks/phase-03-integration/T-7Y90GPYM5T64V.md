# T-7Y90GPYM5T64V: P3.1a Production backend image: multi-stage, non-root, gunicorn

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

Structured evidence: `tri/evidence/T-7Y90GPYM5T64V-20261222.md`, every check exit 0, on the code of commit 18e7fea. The claim was renewed after the suites had run (the task had been closed too early), so the four `prod-image-*` checks are recorded again under the new claim; the code did not change in between.

- `prod-image-builds`: `docker build --target prod backend`. The image went from 624 MB to 524 MB.
- `prod-image-non-root`: runs as `app` (uid 1000), which can write only to /tmp, /var/tmp, /run/lock and its home folder. No uv, gettext, compiler, git, pytest or ruff in it. No secret in its variables or history. It refuses to start without the required variables. A `.env`, `.env.prod`, Firebase key, `.git` and `media/` planted in the build folder did not reach the image.
- `prod-image-server`: started with `config.settings.prod` and throwaway values made for the run. The migrations ran; Gunicorn answered `/health/` 200 (database and Redis ok), HTTP redirected to HTTPS, the dashboard login page 200, an unknown host 400. The 187 static files are identical to what `collectstatic` gives under the production settings. The Celery worker reached "ready" on Redis and beat started.
- `prod-image-job`: a real job (`scheduling.end_finished_occupancies`), queued through Redis, was received and finished by the worker of the prod image.
- `suite-in-prod-image`: the full suite in the new `test` target, as the `app` user on the read-only code: 2522 tests, 2469 passed, 53 skipped, 0 failed.
- `make-test`: the `docker compose` command behind `make test` (there is no `make` on this machine), dev target: 2522 tests, 2465 passed, 57 skipped, 0 failed. The 4 extra skips are the tests that read `docs/` and `deploy/`, which that container does not mount.
- `dev-stack`: `docker-compose.yml` starts web, worker, beat and storage as before; `/health/` 200; ruff clean.

What was tested exactly: the prod image has no test libraries, so the suite ran in `test`, a stage built on the same `runtime` stage as `prod` that only adds the 14 test packages. The other 87 packages have the same versions in both. The settings were `config.settings.test`, not the production ones; those are covered by `prod-image-server` and `tests/test_settings.py`. Each suite ran as four separate parts at the same time, each with its own database and cache; the parts add up to the whole collection. The skips are 48 "not a super admin endpoint", 4 empty parameter sets and the Garage integration test.

Found and fixed on the way: in the old production image the Celery worker and beat stopped at once with `No module named 'packaging'`. Celery needs it to use Redis and names it only in its `redis` extra; in development pytest installed it. `pyproject.toml` now asks for `celery[redis]==5.7.0`; no version changed in `uv.lock`.

Also outside Expected files: `README.md` (the prod and test targets).

Not done: nothing ran on a server; compose, nginx and HTTPS are P3.1b.
