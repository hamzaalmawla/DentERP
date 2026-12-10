# T-AJZAJ3Z3387GF: Resolve the two open pull requests (#16 Damascus-time test fix, #19 Windows .\run)

## Status

Done

## Specification status

Specified

## Phase

01-release1-wrapup

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

N/A

## Priority

P1

## Risk

Low

## Assignee

worker-2

## Requirements

NFR-12

## Objective

Pull requests #16 and #19 are either merged with green CI or closed with a comment saying where their change already lives, and Windows developers can start everything with one command if #19 is kept.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Project status](../../docs/project-status.md)

## In scope

- Compare #16 with the later fixes already on main (`9dbd54c`, `e42c1c5`); merge only what is still missing
- Rebase #19 (`run.cmd`, `.gitattributes`, Dockerfile change, README) on main and check it starts the stack on Windows

## Out of scope

- Any other startup tooling

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/patients/tests/test_repositories.py`
- `backend/apps/patients/testing/fakes.py`
- `run.cmd`
- `.gitattributes`
- `backend/Dockerfile`

## Implementation steps

1. Read both pull requests and the commits on main that touched the same tests
2. Rebase or close each one; write the reason in the pull request

## Required tests

- The patients repository tests pass at 21:00–24:00 UTC (run with a frozen clock at 22:30 UTC)
- `.\run` brings the stack up and `/health/` answers 200 on Windows

## Acceptance criteria

- Neither pull request is open
- Main's CI is green after the merge

## Checks

- `make test ARGS="apps/patients"`

## Evidence

Records: [tri/evidence/T-AJZAJ3Z3387GF-20261210.md](../../tri/evidence/T-AJZAJ3Z3387GF-20261210.md).
Checks ran on Windows 11 with Docker Desktop, compose project `spu-w2` (web on port 8102).

What main was missing: neither `9dbd54c` (PR #16) nor `e42c1c5` (PR #19, second commit) is on
main (`git branch -r --contains` lists only the PR branches). `e42c1c5` changes only the
`test_counts` line, and `9dbd54c` contains the same change plus the 22:30 UTC regression test,
the Damascus-year file number check, the queue entry day and the patients fake. None of these
files changed on main since the PR bases, so this task takes `9dbd54c`'s two files as they are,
and `run.cmd`, `.gitattributes` and `backend/Dockerfile` from `3091c5b`. `run.cmd` still matches
the compose file (services `web worker beat`, image `spu-dental-backend:dev`, `WEB_PORT`) and
the commands it runs (`seed_defaults`, `seed_academics`, `create_demo_users`) still exist.

- `patients-tests` (image build + `pytest apps/patients`): exit 0.
- `frozen-clock-2230-utc`: `test_counts`, `test_a_registration_after_21_utc_counts_for_the_next_damascus_day`
  (clock frozen at 22:30 UTC, counts on the next Damascus day), `test_queue_entries_by_status_and_day`
  and the concurrent file number test: 4 passed.
- `ruff`: `ruff check` all checks passed; `ruff format --check` 551 files already formatted.
- `full-backend-tests`: 2343 passed, 52 skipped (SRS doc not in checkout, Garage-only test), exit 0.
- `windows-run-health`: `.\run` from PowerShell built and started the stack, seeded, created the
  demo users and printed "Ready"; `/health/` answered 200 and `/dashboard/` 302 (to login).
  The first two attempts (exit 7 and 2) were harness quoting mistakes, not `run.cmd` failures.
  `.\run stop` then stopped the stack (exit 0, no containers left).

Per pull request:

- PR #16: merge-equivalent included in this task — close after this task merges.
- PR #19: merge-equivalent included in this task (`e42c1c5` is a subset of #16's fix; README
  text below) — close after this task merges.

### README text for integration

Insert under "Running everything", after the paragraph that ends with "`make help` lists them
all.":

```markdown
### One command (Windows, no make needed)

Open Docker Desktop, open the repository in VS Code, and in its terminal run:

    .\run

`run.cmd` creates `deploy/.env` if it is missing, builds and starts every service with the web
server on port **8018**, runs `seed_defaults`, `seed_academics` and `create_demo_users`, then
opens http://localhost:8018/dashboard/ (log in as `demo_dean`, password `Spu-Demo-2026`). It is
safe to run again. On a slow connection the image build retries once, and if it still cannot
finish it starts with the image built last time. Every checkout and worktree shares the same
containers, so running it from a different folder recreates them from that folder. `.\run stop`
stops everything (data is kept). Set `WEB_PORT` in your shell first to use another port.
```

Also mention `run.cmd` in the README's folder or command table, and the Dockerfile's
`UV_HTTP_TIMEOUT=300`, `UV_HTTP_RETRIES=10` and uv cache mount if the README describes the image.
