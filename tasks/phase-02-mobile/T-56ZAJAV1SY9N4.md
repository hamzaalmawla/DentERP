# T-56ZAJAV1SY9N4: P2.11f iPhone notifications and the Arabic install guide

## Status

Planned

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

N/A

## Requirements

SYS-03, ST-14, SV-14, NFR-11; US-24

## Objective

A user with an iPhone installs the PWA by an Arabic guide and gets a push notification from it, or knows that the list in the app is the place to look.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [Decisions](../../docs/decisions.md): 2026-12-25, "iPhone as a PWA (proposed)"
- `mobile/lib/core/startup/push_startup.dart`, `mobile/lib/features/profile/model/push_token_source.dart`, `mobile/lib/features/notifications/model/notification_push.dart`
- [mobile/README.md](../../mobile/README.md), "Push notifications"

## In scope

- Firebase web push: the service worker, the permission asked after a tap, the token registered with the platform `web`
- A tap on a notification opens its item
- It needs iOS 16.4 or later and the app on the Home Screen: anywhere else the app says how to install it, and the list in the app stays the fallback
- An install guide in Arabic and English
- On an iPhone, no login in a Safari tab: the page shows how to add the app to the Home Screen (point 7 of the ADR)
- Whether Firebase push reaches a phone in Syria, tried on staging

## Out of scope

- Another push service, if Firebase does not work in Syria: its own task

## Dependencies

- T-45R33J6D30Y0T (P2.11d Photo uploads in the browser)
- T-D71A9AC81HQ76 (P2.11e Login and local data safety on web)
- T-BWF811EGP9SXY (P3.1g Serve the PWA from nginx)
- T-BKT4MY9M0X4J0 (P2.11g Web device type in the backend, the API schema and the app models)
- T-DEMJ96XJNZTEG (P3.1e Staging server up with demo data and a staging app build)

## Blocking decisions

The client agrees to the PWA and the trial passes (T-3EAZ668WHB202, T-EKPN8XCCD7GJ4). The Firebase project and its web key are created by a person.

## Applicable ADRs

- [ADR-7ZADWZVWJH4CF](../../tri/adr/ADR-7ZADWZVWJH4CF-login-and-patient-data-in-the-browser.md)

## Expected files

- `mobile/web/`
- `mobile/lib/core/startup/`
- `mobile/lib/features/profile/`
- `mobile/lib/features/auth/`
- `mobile/lib/features/notifications/`
- `mobile/l10n/`
- `mobile/test/core/startup/`
- `mobile/test/features/profile/`
- `mobile/test/features/notifications/`
- `docs/install-iphone.md`

## Implementation steps

1. Token and permission
2. Service worker and the tap
3. The guide
4. The run on a real iPhone, by a person

## Required tests

- Without the permission, or not on the Home Screen, the app works and says what to do
- Without a Firebase setup nothing of Firebase starts, as on Android
- On a real iPhone: a notification arrives with the app closed, and a tap opens its item

## Acceptance criteria

- Every case in Required tests passes, in Arabic RTL; `flutter analyze` is clean
- The result in Syria is written in `docs/decisions.md`

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/core/startup test/features/profile test/features/notifications`
- `cd mobile && flutter build web --release --no-web-resources-cdn`

## Evidence

N/A
