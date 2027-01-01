# T-6VSC3RYS271XD: The Android app icon: a tooth with the university's name

## Status

Planned

## Specification status

Specified

## Phase

02-mobile

## Lane

N/A

## Build prompt

N/A

## Priority

P1

## Risk

Low

## Assignee

N/A

## Requirements

N/A

## Objective

The Android app shows its own icon instead of Flutter's: a tooth, with the words "Syrian Private University" along the curve that crosses it. Notifications show the same tooth without the words.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)

## In scope

- The launcher icon in every size, and the shaped (adaptive) icon of Android 8 and later
- The small icon of notifications, which Android draws as a shape only
- A test that the files exist in the right sizes

## Out of scope

- The icon of the iPhone web app and the seal inside the app: they stay the faculty's seal
- The name under the icon (to be confirmed by the faculty)

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

N/A

## Expected files

- `mobile/android/app/src/main/res/`
- `mobile/android/app/src/main/AndroidManifest.xml`
- `mobile/lib/features/notifications/model/notification_push.dart`
- `mobile/test/core/android/app_icon_test.dart`

## Implementation steps

1. Draw the icon from the picture the developer gave, with the font of the app
2. Add the files and use the plain tooth for notifications
3. Test, build, and look at it on a phone

## Required tests

- Every icon file exists with the size of its density
- The shaped icon and the notifications name files that exist

## Acceptance criteria

- The phone's home screen shows the tooth with the words, and nothing is cut off
- The app builds and every test passes

## Checks

- analyze: `flutter analyze`
- mobile-tests: `flutter test`

## Evidence

N/A
