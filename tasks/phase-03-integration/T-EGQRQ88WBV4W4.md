# T-EGQRQ88WBV4W4: 3D mouth and gums in the diagnosis, loaded only when needed

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

A

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

N/A

## Requirements

US-11, ST-05, NFR-01

## Objective

The student examines the mouth and the gums on 3D models, like the teeth, and the 3D engine no longer slows the login of the web app.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [docs/decisions.md](../../docs/decisions.md), 2027-01-02

## In scope

- The 3D mouth and gum pages of the diagnosis
- The place of each soft tissue site on the model, in the API and the dashboard
- Loading the engine only when a 3D page needs it

## Out of scope

- Primary teeth in 3D
- The mouth and gums in 3D in the supervisor's review

## Dependencies

- T-1TQFG1A368JNX

## Blocking decisions

N/A

## Applicable ADRs

- ADR-8AG67XFP6MNRH

## Expected files

- `backend/apps/setup/`
- `backend/config/settings/base.py`
- `backend/locale/ar/LC_MESSAGES/django.po`
- `docs/openapi.yaml`
- `docs/decisions.md`
- `README.md`
- `mobile/assets/`
- `mobile/l10n/shared/clinical/`
- `mobile/lib/main_teeth_preview.dart`
- `mobile/lib/features/student/diagnosis/view/`
- `mobile/lib/shared/clinical/tooth3d/`
- `mobile/lib/shared/models/`
- `mobile/test/`

## Implementation steps

1. Give each soft tissue site its place in the model, the API, the dashboard, the seed and a migration.
2. Build the mouth and gum scenes behind one deferred import.
3. Put them on the two pages and keep the pages as they are where 3D is not available.

## Required tests

The migration, the seed and the API field; the areas of the model; what the pages ask of the models; a slow load; the engine is only
reached by the deferred import.

## Acceptance criteria

- Every default site turns the mouth to its own place, and a tap on that place opens the site.
- A score shows on the tooth at once.
- Without 3D, both pages can be filled as before.
- The login page does not download the 3D engine.

## Checks

- `cd backend && uv run pytest`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

Run on 2 January 2027 in this worktree. The checks were run directly and are not recorded with `tri evidence`.

- Backend: `ruff check`, `ruff format --check` and `makemigrations --check` are clean; `pytest`: 2,879 passed, 68 skipped.
- App: `flutter analyze` is clean; `flutter test`: 1,929 passed, none failed.
- Web app on a slow line (4 Mbit/s, 150 ms, one run in Chrome): login after 10.8 s on the first opening (11.5 s before) and 2.8 s on the next ones.
  No file of the 3D engine is fetched before the login.
- All eight areas of the mouth and the gum pages were looked at in Arabic in a phone-size Chrome; teeth, one gum tooth and one mouth area
  also in the release app on the Android emulator.
- A new student and a new patient were taken from the dashboard to a graded first treatment step, with the real server.
- Not checked: a real Android phone. On the emulator the calculus looks grainy close up.
