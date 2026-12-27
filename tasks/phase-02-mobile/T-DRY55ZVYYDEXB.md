# T-DRY55ZVYYDEXB: Limit logins by username and address, not by address alone

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A

## Build prompt

N/A

## Priority

P0

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

NFR-02; NFR-06

## Objective

A whole class can log in together on the clinic Wi-Fi, while guessing one person's password stays limited.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Flows and gaps](../../docs/flows-and-gaps.md)

## In scope

- Login limited to 10 a minute for one username from one address
- A second, much higher limit per address, 300 a minute

## Out of scope

- The lock after 5 wrong passwords, which stays as it is
- The limits of the other endpoints

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- backend/apps/accounts/api/
- backend/apps/accounts/tests/test_api_auth.py
- backend/config/settings/base.py
- docs/openapi.yaml
- docs/system-design.md
- docs/decisions.md
- docs/flows-and-gaps.md

## Implementation steps

1. Tests. 2. The two throttles and their rates. 3. Documents.

## Required tests

Thirty users from one address log in; one username is stopped after 10 whatever its letter case or spaces; the same username from another address is not; the address limit stops the rest; a body without a usable username is a validation error, not a crash; the account lock still works.

## Acceptance criteria

- Many different users log in from one address in one minute
- The 11th login of one username from one address in a minute answers 429 with Retry-After
- An address is stopped after 300 logins in a minute

## Checks

- backend-tests: pytest
- backend-static: ruff, makemigrations --check, spectacular --validate --fail-on-warn

## Evidence

N/A
