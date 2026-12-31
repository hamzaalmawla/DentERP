# T-5VA6XGMK5PGDE: P3.1k Many logins at once stop the server for everyone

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

P2

## Risk

Low

## Assignee

N/A

## Requirements

NFR-01, NFR-02

## Objective

A photo link is signed by a storage client that is made once for each process, not once for each request.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [The load test](../../deploy/loadtest/README.md)

Measured in T-8GN4KZPCEGTA1 on 2026-12-31: `GET /media/{id}/` takes 125 to 145 ms on an idle server, of which 3 ms are in
the database; `GET /patients/{id}/media/`, which signs nothing, takes 12 ms. With 300 users it was the second largest user of the
web workers' time, after the list of T-31N0SAX3NRB50. `S3FileStorage.from_settings()`
(`backend/apps/core/infrastructure/storage.py`) makes a new `S3Storage` for the public address each time, and each of those makes a
new boto3 client for its first link. Only staging and production are affected: in development both addresses can be the same.

## In scope

- One storage adapter for each process, safe with threads, and tests that change the settings still work

## Out of scope

- How long a link is valid, and who may ask for one

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `backend/apps/core/infrastructure/storage.py`
- `backend/apps/core/tests/test_s3_storage.py`

## Implementation steps

1. A test that two links are signed by one client; then the change.

## Required tests

- Two calls make one client; the link still names the public address

## Acceptance criteria

- `GET /media/{id}/` takes under 40 ms on the same idle PC

## Checks

- backend-tests: `make test ARGS="apps/core apps/media"`
- lint: `make lint`

## Evidence

N/A
