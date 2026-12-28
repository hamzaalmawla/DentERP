# T-76WGM4A2GXPNN: P2.12a Open book design: colours, font, header and shared widgets

## Status

Done

## Specification status

Specified

## Phase

02-mobile

## Lane

A: Clinical flow (built by Zainab)

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

Zainab19hm

## Requirements

NFR-09

## Objective

Every screen of the phone app has the "Open book" look made from the seal of the Faculty of Dentistry: its
colours, a bundled font that is easy to read in Arabic, and a header that ends in the pages of the seal's book. The
student and supervisor home screens show the name and the role of the logged-in user.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [System design, section 10 Mobile app design, "Visual identity"](../../docs/system-design.md)
- [Decisions, 2026-12-28 "Open book"](../../docs/decisions.md)

## In scope

- Colour, type and spacing tokens and the one light theme built from them
- The Readex Pro font (SIL Open Font License) and the seal, bundled as assets
- `BookPagesBorder`: the bottom edge of every header, set once in the theme
- `SignedInTitle`: name, role and initial on the student and supervisor homes
- The login header with the seal; the bottom bar; the status chip colours
- The headers the edge does not suit: the tabs of the referrals, and the black photo viewers

## Out of scope

- The layout of the other screens (one task per area, after this one)
- The dashboard's colours
- A dark theme; any change to the wording of existing texts

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/pubspec.yaml`
- `mobile/assets/`
- `mobile/lib/core/theme/`
- `mobile/lib/core/router/role_shell.dart`
- `mobile/lib/shared/widgets/status_chip.dart`
- `mobile/lib/features/profile/view/signed_in_title.dart`
- `mobile/lib/features/profile/viewmodel/profile_view_model.dart`
- `mobile/lib/features/auth/login/view/login_view.dart`
- `mobile/lib/features/student/home/view/student_home_view.dart`
- `mobile/lib/features/supervisor/home/view/supervisor_home_view.dart`
- `mobile/lib/features/supervisor/referrals/view/referrals_view.dart`
- `mobile/lib/features/supervisor/approvals/view/xray_views.dart`
- `mobile/lib/features/supervisor/step_review/view/step_photo_views.dart`
- `mobile/l10n/auth/login/`
- `mobile/test/core/theme/`
- `mobile/test/features/profile/`
- `mobile/test/features/student/home/`
- `mobile/test/features/supervisor/home/`
- `mobile/test/features/supervisor/step_review/`
- `README.md`
- `docs/decisions.md`

## Implementation steps

1. Tokens, font and theme
2. The header edge and the screens that need care with it
3. The name of the logged-in user on the home screens
4. The login header

## Required tests

- Text has a contrast of at least 4.5:1 on every colour of the design
- The header's edge stays inside its room and never touches the title or the body
- The name and role show in Arabic and English; a long name stays on one line; the screen title shows while the profile
  loads

## Acceptance criteria

- All tests above and the whole mobile suite pass
- The home screens show who is logged in
- Every touch target stays at least 48 pixels

## Checks

- `cd mobile && dart run tool/merge_arb.dart && flutter gen-l10n`
- `cd mobile && flutter analyze`
- `cd mobile && flutter test`

## Evidence

Structured evidence: `tri/evidence/T-76WGM4A2GXPNN-20261228.md` (28 Dec 2026, Flutter 3.50.2).

- `l10n` (`dart run tool/merge_arb.dart && flutter gen-l10n`): passed.
- `analyze` (`flutter analyze`): no issues.
- `tests-1-of-2` and `tests-2-of-2` (`flutter test`, the whole suite in two shards): 876 + 806 = 1,682 tests passed.
- Rendered from the real widgets with the bundled font and looked at, in Arabic at 390 and 360 pixels: login, student
  home, supervisor home, chairs now and referrals; the student home in English too.
- On a real phone (Android 13, 1080x2400) in place of the emulator, in Arabic, as a demo student against the local
  server: home, patients, a case, work cards, notifications and profile. This found that a user with one role saw no
  role in the header; fixed, with tests that now use the app's own rule. The supervisor and technician screens and the
  login were not opened on the phone.

Changes to existing tests, none removed: the supervisor home and step review tests use a taller screen, because the
header and texts are larger and the lists build only the rows in view; the theme test now also requires the font.

Notes for the pull request:
- Shared files outside the author's lane: `mobile/pubspec.yaml`, `mobile/lib/core/theme/`, `role_shell.dart`,
  `status_chip.dart`, the login and the student home. T-18Z2GJXY94CXM (in progress) also lists `pubspec.yaml` and
  `mobile/lib/core/`.
- "الملف الشخصي" takes two lines in the bottom bar on a 360 pixel phone. The wording was left as it is.
