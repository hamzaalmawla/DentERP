# T-D3E3EY4WEWXG2: Tell the clinic's PC which sensor images were taken in the app

## Status

Done

## Specification status

Specified

## Phase

03-integration

## Lane

B

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

DB-25, ST-16, SV-16; BR-16; US-27

## Objective

When a student or supervisor attaches a sensor image in the app, the server remembers it and tells the clinic's PC that sent the image, if the PC asks with its upload key.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [SRS: DB-25, ST-16, BR-16, US-27 and section 9](../../docs/SRS.md)
- [Bridge set-up guide](../../docs/nanopix-bridge-setup.md)

Seen on 2026-12-29 at the clinic: a student attached an X-ray in the app, but Nanopix Bridge on the
clinic's PC still showed it as Waiting and left the file in the export folder. Students work on the
phone and do not open the Bridge, so nobody marks it there and the waiting list only grows.

The server has no such route today: the PC can only send images. The Bridge side is T-41ZADYAC3D030.

## In scope

- The first time an image is attached, by a student or a supervisor, its row keeps when that was
- A route for the PC, with the clinic's upload key: the export ids of its clinic's images taken since a given moment, and the moment to ask from next time
- An image that was removed by a supervisor, or whose 24 hours ended, before anyone attached it is not reported; one attached in time is still reported afterwards, so a PC that was offline can catch up
- The answer holds export ids and times only: no names, users or patients

## Out of scope

- The change in Nanopix Bridge (T-41ZADYAC3D030)
- Hiding a taken image from the other students' list
- Changes in the mobile app

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/media/models.py
- backend/apps/media/migrations/
- backend/apps/media/application/sensor.py
- backend/apps/media/application/ports.py
- backend/apps/media/application/records.py
- backend/apps/media/infrastructure/repositories.py
- backend/apps/media/container.py
- backend/apps/media/api/urls.py
- backend/apps/media/api/views.py
- backend/apps/media/api/serializers.py
- backend/apps/media/testing/
- backend/apps/media/tests/
- docs/openapi.yaml
- docs/SRS.md
- docs/decisions.md

## Implementation steps

1. Model and repository: the time an image was first taken, with a migration.
2. TakeSensorImage sets it in the same transaction as the X-ray copy. A new query service answers the PC.
3. The route, the schema and the documents.

## Required tests

With fakes: taken by a student and by a supervisor, taken twice keeps the first time, a failed attach marks nothing, a removed and an expired image, a wrong or old key, another clinic's images, asking again from the returned moment misses nothing and two images taken at the same moment are both reported. Against PostgreSQL: the repository and the route.

## Acceptance criteria

- After an attach in the app, the PC's next request with the right key lists that image's export id
- A PC never sees another clinic's images, and a wrong or replaced key is refused with 403
- An image nobody attached is never listed
- The answer holds no patient name, user or link
- Uploading and attaching work as before

## Checks

- backend-tests: pytest
- lint: ruff check and ruff format --check
- migrations: makemigrations --check
- schema: spectacular --validate --fail-on-warn

## Evidence

Structured evidence: `tri/evidence/T-D3E3EY4WEWXG2-20261229.md`.

- `backend-tests`: the whole suite in six parallel parts, each with its own database and cache; 2,899 tests collected and 2,899 run, no failure, 64 skipped by their own conditions
- `lint-migrations-schema`: ruff check and format, `makemigrations --check`, `spectacular --validate --fail-on-warn`
- `mobile-api-models`: the app's models against the new `docs/openapi.yaml`

The route is `GET /api/v1/sensor-bridges/taken/?since=`. For T-41ZADYAC3D030: send `next_since` back as `since` (URL-encoded); it is one minute before the server's time, so an image can be listed twice.

Files changed outside the list above, each needed: `docs/contracts.md` (the list of endpoints), `backend/locale/ar/LC_MESSAGES/django.po` (the name of the new column), `mobile/test/shared/models/model_registry.dart` (the app's test fails on an API answer it does not know).

Not checked: a real clinic PC. Images attached before this change have no time and are not reported.
