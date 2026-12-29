# T-6ET3TQT13SQ77: P2.11c Flutter web build: manifest, icons, drift in the browser, CI

## Status

In Progress

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.11 (PWA handoff, 2026-12-22)

## Priority

P1

## Risk

High

## Assignee

hamzaalmawla

## Requirements

NFR-01, NFR-11

## Objective

`flutter build web` gives an installable app from the same code as Android, with nothing loaded from another server, and CI builds it on every change.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions](../../docs/decisions.md): 2026-12-25, "iPhone as a PWA (proposed)"
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- `mobile/lib/core/db/app_database.dart` (`driftDatabase`, which needs `sqlite3.wasm` and a worker in a browser)
- `.github/workflows/mobile-ci.yml`

## In scope

- `mobile/web/`: `index.html` (Arabic, right to left), the manifest and the icons, the iPhone Home Screen tags
- The drift files for the browser (`sqlite3.wasm`, the drift worker), of the versions in `pubspec.lock`
- The engine (CanvasKit) and every font, Arabic included, from our own server, not from Google's
- The build runs under its own path (`--base-href`), the one T-BWF811EGP9SXY serves
- What starts with the app and does not exist in a browser (`dart:io`, Firebase without its file) does not stop it
- A web build step in `mobile-ci`

## Out of scope

- Photos: T-45R33J6D30Y0T
- Tokens and patient data in the browser: T-D71A9AC81HQ76
- nginx: T-BWF811EGP9SXY
- Push: T-56ZAJAV1SY9N4

## Dependencies

- T-3EAZ668WHB202 (P2.11a PWA trial on a real iPhone in Syria)
- T-EKPN8XCCD7GJ4 (P2.11b Client agreement on the PWA, and the SRS and design changes)

## Blocking decisions

The client agrees to the PWA and the trial passes (T-3EAZ668WHB202, T-EKPN8XCCD7GJ4).

## Applicable ADRs

N/A

## Expected files

- `mobile/web/`
- `mobile/lib/core/db/`
- `mobile/lib/core/startup/`
- `mobile/lib/core/theme/`
- `mobile/lib/main.dart`
- `mobile/pubspec.yaml`, `mobile/pubspec.lock` (fonts; a new package needs an ADR)
- `mobile/test/core/`
- `.github/workflows/mobile-ci.yml`

## Implementation steps

1. The web folder and the first build
2. drift in the browser
3. Engine and fonts from our server
4. CI

## Required tests

- The web build succeeds in CI
- In a browser the login screen shows in Arabic RTL with the app's own font
- The network list of the browser shows no request to another host
- A draft saved in the browser is there after a reload
- The Android tests pass unchanged

## Acceptance criteria

- Every case in Required tests passes; `flutter analyze` is clean
- The Android build is unchanged

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter build web --release --no-web-resources-cdn`
- `cd mobile && flutter test`

## Evidence

`tri/evidence/T-6ET3TQT13SQ77-20261229.md` (2026-12-29). Built before the trial and the client's answer, decided by Hamza (docs/decisions.md, 2026-12-29).

- `flutter test`: 1,758 passed, together with T-45R33J6D30Y0T. `flutter analyze`: clean. The web build and `flutter build apk --debug` succeed.
- In Google Chrome on a computer, at the size of an iPhone, with demo data: the login shows in Arabic, right to left, in Readex Pro. While the app loads no other host is asked. A diagnosis changed without a connection is there after a reload. First load 11.7 s and second 1.5 s on 4 Mbit/s with 150 ms delay.
- Not tried in Safari or on an iPhone: that is T-3EAZ668WHB202.
- `sqlite3.wasm` and `drift_worker.js` are copies out of the locked drift package; a test compares them.
- Outside Expected files: `.gitattributes` (the two copies keep their bytes), `mobile/l10n/core/db/` and `mobile/lib/app.dart` (a message when the browser keeps nothing), `mobile/README.md`, `README.md`, `docs/decisions.md`. `pubspec.yaml`, `core/startup/` and `core/theme/` did not have to change.
