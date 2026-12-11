# T-3KFAVBBA8KHHX: P2.3c Notifications list, unread badge and push routing

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (Hamza Almawla)

## Build prompt

P2.3

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

SYS-03; US-24 (mobile)

## Objective

Users see their notifications newest first with an unread badge on the home tab, mark them read, and tapping a notification or a push opens its target screen.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design](../../docs/system-design.md)
- [Build prompts, Phase 2](../../docs/build-prompts.md)
- [OpenAPI schema](../../docs/openapi.yaml)
- [SRS](../../docs/SRS.md)

## In scope

- `features/notifications/`: list, mark read, badge provider, target parser ('case:123' → case route, and so on), firebase_messaging and local notifications

## Out of scope

- The target screens themselves

## Dependencies

- T-2TRGP926P7EA0 (P2.2b Role routing, guards and the three bottom-navigation shells)
- T-EPGNWW3NJ6JVB (P2.1f API models from docs/openapi.yaml)

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/lib/features/notifications/`
- `mobile/test/features/notifications/`
- `mobile/l10n/notifications/`

## Implementation steps

1. Repository and list
2. Badge
3. Push handling

## Required tests

- Target routing for each target type
- Unread badge count
- Mark read single and all

## Acceptance criteria

- US-24 mobile criteria pass

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test test/features/notifications`

## Evidence

Structured evidence: `tri/evidence/T-3KFAVBBA8KHHX-20261211.md` (12 Dec 2026, Flutter 3.50.2).

- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed; new fragment
  `l10n/notifications/notifications/notifications_{ar,en}.arb`.
- `analyze` (`flutter analyze`): no issues.
- `test` (`flutter test test/features/notifications`): 42 tests passed. They cover target
  routing for each target type and role (diagnosis, case, referral, patient, ticket; unknown kind
  and no screen fall back to the Notifications tab; a push that starts the app waits for the
  role), the unread badge count (server count across pages, 99+, hidden at 0, zero when logged
  out), mark read single and all (and failures), paging, the repository's API calls, push
  handling (foreground push shown in the tray and refreshes the badge, tapping a push, a tray
  notification or the launch message opens its target) and the list screen in Arabic RTL.
- The full suite (`flutter test`) also passed: 459 tests.

What was built (`mobile/lib/features/notifications/`):
- `model/`: `NotificationsRepository` (GET `notifications/`, POST `notifications/read/` with
  ids or all), `TargetRef` parser (`case:123`), the target location table per role,
  `NotificationOpener` with its `NotificationNavigator` port and go_router adapter (a target
  whose screen does not exist yet opens the Notifications tab), and the push ports with their
  firebase_messaging and flutter_local_notifications adapters plus `NotificationPushHandler`
  (also asks for the notification permission, Android 13+ and iOS).
- `viewmodel/`: `NotificationsViewModel`, `unreadNotificationsCountProvider`,
  `notificationPushProvider`. Push is off unless `PUSH_ENABLED=true`, like the token.
- `view/`: `NotificationsView`, `NotificationsBadge`, `notificationsRoleTab(path)`.

Follow-ups outside this task's Expected files (shared files, for the integration commit or a
small task):
- Wire the tab: in `features/student/student_routes.dart`, `supervisor/supervisor_routes.dart`
  and `maintenance/maintenance_routes.dart`, replace the Notifications `RoleTab` with
  `notificationsRoleTab(<Area>Routes.notifications)`.
- Badge on the tab: `RoleTab.icon` is an `IconData`, so `core/router/role_shell.dart` needs an
  icon builder (or a flag) to wrap the Notifications icon in `NotificationsBadge`. The task says
  "home tab"; the design (section 10) has a Notifications tab in every interface, so the badge
  belongs there; the Student home screen (P2.4) can also show the count from
  `unreadNotificationsCountProvider`.
- `app.dart`: watch `notificationPushProvider` (next to `deviceRegistrationProvider`) so push
  messages are handled for the app's whole life.
- Target screens: the locations in `model/notification_target.dart` (for example
  `/student/work-cards/cases/<id>`, `/supervisor/approvals/diagnoses/<id>`,
  `/maintenance/tickets/<id>`) are the routes the screen tasks (P2.4 to P2.9) should add; until
  then a tap stays on the list. To be confirmed when those screens are built.
- README ("Running everything"): nothing new to run; push handling uses the existing
  `PUSH_ENABLED` define. No `docs/decisions.md` entry needed.
