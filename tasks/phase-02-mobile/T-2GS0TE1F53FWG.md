# T-2GS0TE1F53FWG: P2.6a Supervisor home

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

B: Operations (Zainab)

## Build prompt

P2.6

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

SV-02

## Objective

The supervisor home shows approvals waiting by type, my clinics today, new referrals and patients waiting for diagnosis.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/supervisor/home/` (no endpoint of its own: KNOWN_GAPS SV-02)

## Out of scope

- Linked screens

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-3KFAVBBA8KHHX (P2.3c Notifications list, unread badge and push routing)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/supervisor/home/`
- `mobile/test/features/supervisor/home/`
- `mobile/l10n/supervisor/home/`

## Implementation steps

1. Repository combining endpoints, ViewModel, view

## Required tests

- Counts per type
- Loading, empty, error

## Acceptance criteria

- SV-02 covered

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/supervisor/home`

## Evidence

Structured evidence: `tri/evidence/T-2GS0TE1F53FWG-20261213.md`. `l10n` exit 0; `analyze` failed once (4 `strict_raw_type` warnings that showed a real bug: Riverpod's `AsyncError` hid `dart:async`'s, so the failed call's error was never unwrapped; fixed by waiting with `Future.wait`, which rethrows the first `ApiError` as it is), then exit 0; `test` exit 0.

- `l10n`: `dart run tool/merge_arb.dart && flutter gen-l10n` merged the new `l10n/supervisor/home/home_{ar,en}.arb` fragments cleanly.
- `analyze`: `flutter analyze` on the whole app, no issues found.
- `test`: `flutter test test/features/supervisor/home`, 22 tests passed: repository (GET `approvals/`, `schedule/`, `referrals/?direction=in&status=sent`, `diagnosis-queue/`; API error), ViewModel with a fake repository (loading, counts per type, unknown types not counted, new referrals and waiting patients counted by status, my clinics today grouped with sessions, students and attendance and sorted by clinic number, empty, one failing call fails the home with its `ApiError`, retry, refresh while failing) and view (counts per type in Arabic RTL, my clinics today, no clinic today, English LTR, each row calls its callback, loading, empty state, error with localized message and retry).
- Full `flutter test` (577 tests, including the directional-layout scan) also passed. Run with Flutter 3.50.2 / Dart 3.14.2 (`C:\dev\flutter-3.50.2`; the `flutter` on PATH on this machine is older and cannot resolve the app).
- Arabic RTL is checked by widget tests only: the screen is not reachable in the app until it is wired (below), so no emulator screenshot yet.

What was built: `features/supervisor/home/` with `SupervisorHomeRepository` (the four lists; SV-02 has no endpoint of its own), `buildSupervisorHome` (counts per approval type, my clinics today from `GET schedule/`, which gives a supervisor their clinics for today, new referrals still `sent`, patients still `waiting`), `SupervisorHomeViewModel` (the four calls at once; no automatic retry; pull to refresh) and `SupervisorHomeView` (sections Waiting for my approval, My clinics today, Patients; each row takes an optional callback so the router decides where it goes).

Follow-ups for integration (shared files outside this task's Expected files):
- Router: `SupervisorHomeView` is not reachable yet. Design section 10 puts "Home and approvals queue" on the Approvals tab, so in `lib/features/supervisor/supervisor_routes.dart` the Approvals tab builds `SupervisorHomeView` with `onOpenApprovals` (queue filtered by type, P2.6c), `onOpenClinic` (Clinic today for that clinic, P2.8a), `onOpenReferrals` (Referrals tab, P2.7b) and `onOpenDiagnosisQueue` (P2.7a), each set once its screen exists.
- README "Running everything": nothing new (no service, port, command or variable). Status table: P2.6a Supervisor home done.
- docs/decisions.md: nothing to record.
