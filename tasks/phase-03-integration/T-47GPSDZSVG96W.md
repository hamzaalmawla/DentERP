# T-47GPSDZSVG96W: P3.1i Line endings of the files that run inside Linux containers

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

Low

## Assignee

N/A

## Requirements

NFR-05

## Objective

What a Windows checkout gives to a Linux container or server works there: the production image builds, and the stack
refuses the public secrets of `.env.example`.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Runbook](../../deploy/README.md)

Found in T-8GN4KZPCEGTA1 on 2026-12-31. Git on Windows (`core.autocrlf=true`) writes CRLF line endings, except in
`deploy/backup/` and `deploy/nginx/`, which have a `.gitattributes`. Two things break:

1. **The production image does not build on Windows.** `backend/pack_web_app.sh` (T-5N8P9S5EEV9PP) has no such rule, and
   `RUN sh /pack_web_app.sh /srv/web-app` ends with exit code 2.
2. **The check of the secrets passes when it should not.** `deploy/nginx/release.sh` looks for each line of the settings in
   `.env.example` with `grep -Fxq`. In a CRLF copy every line ends with a carriage return, so nothing matches, and a stack
   whose `deploy/` folder came from a Windows checkout starts with the secrets that are published in this repository. With
   the LF file the same settings are refused ("still has the value of .env.example").

A server that gets its files from Git on Linux, and the staging workflow, are not affected.

## In scope

- `eol=lf` for every file that a Linux container or server reads: `backend/*.sh`, all of `deploy/`
- The check in `release.sh` compares without the carriage return, whatever the copy looks like
- A test that fails when a shell script or a file of `deploy/` has no `eol=lf` rule

## Out of scope

- Line endings of the other source files

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `.gitattributes`
- `deploy/nginx/release.sh`
- `backend/tests/test_line_endings.py`

## Implementation steps

1. The test, then the rules, then `release.sh`.
2. On Windows: check the files out again and build the production image.

## Required tests

- `release.sh` refuses the example secrets with an LF and with a CRLF `.env.example`
- `docker build --target prod backend` from a Windows checkout

## Acceptance criteria

- The production image builds from a fresh Windows checkout
- The stack does not start with a secret of `.env.example`, whatever the line endings of the copy

## Checks

- backend-tests: `make test ARGS="tests/test_line_endings.py"`
- lint: `make lint`

## Evidence

N/A
