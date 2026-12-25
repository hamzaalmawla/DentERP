# T-3RB5HRJYE89PR: P3.2b Flutter integration tests against staging

## Status

Planned

## Specification status

Specified

## Phase

03-integration

## Lane

A and B together

## Build prompt

P3.2

## Priority

P1

## Risk

High

## Assignee

N/A

## Requirements

NFR-12

## Objective

Flutter integration tests cover login per role, diagnosis submit, step approve and a morning round, runnable against staging on Android. A basic check covers the PWA.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `mobile/integration_test/`, on Android
- A basic web check: the PWA opens in a browser, logs in and shows the Home in Arabic RTL

## Out of scope

- UI tests of every screen
- The four flows in a browser: the acceptance run covers the PWA by hand

## Dependencies

- T-DEKN1XH2PSDPH (P2.4e Diagnosis offline draft, sync and resubmit after return)
- T-A54KH4615ZDA4 (P2.5b Case screen and step submit with photos)
- T-AHS5H81K9SGD3 (P2.6d Step review, grading and case complete)
- T-1XF7P2AS6RRZ8 (P2.9b Maintenance round screen)
- T-DEMJ96XJNZTEG (P3.1e Staging server up with demo data and a staging app build)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/integration_test/`
- `mobile/pubspec.yaml`

## Implementation steps

1. Write the four flows

## Required tests

- All four pass on the Android emulator against staging
- The web check passes in Chrome against staging

## Acceptance criteria

- Integration tests green

## Checks

- `cd mobile && flutter test integration_test`

## Evidence

N/A
