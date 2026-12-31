# T-1NR5XN4EPZDDW: 3D tooth chart in the diagnosis, with the 2D chart as fallback

## Status

In Progress

## Specification status

Specified

## Phase

03-integration

## Lane

A

## Build prompt

N/A

## Priority

P1

## Risk

Medium

## Assignee

hamzaalmawla

## Requirements

US-11; NFR-01

## Objective

A student records the permanent teeth by tapping them on a 3D model that shows each condition, and the flat chart still works everywhere the model does not.

## Context

- [CLAUDE.md](../../CLAUDE.md)
- [AGENTS.md](../../AGENTS.md)
- [ADR-8AG67XFP6MNRH](../../tri/adr/ADR-8AG67XFP6MNRH-flutter-scene-for-the-3d-examination-models.md)

## In scope

- The 3D permanent teeth in the chart step of the diagnosis: front, upper and lower view, turning, roots, tapping a tooth, and a look for each letter of form F1
- The flat chart for the primary teeth, for screen readers, by choice, and when the model cannot be drawn
- A preview entry point without a login, to measure the speed on a phone

## Out of scope

- The mouth and gum models, primary teeth in 3D, the supervisor's review
- The new design of the other screens

## Dependencies

N/A

## Blocking decisions

N/A

## Applicable ADRs

ADR-8AG67XFP6MNRH

## Expected files

- `mobile/pubspec.yaml`, `mobile/pubspec.lock`, `mobile/hook/build.dart`, `mobile/flutter_scene_generated/`
- `mobile/assets/models/`, `mobile/assets/materials/`
- `mobile/lib/shared/clinical/`, `mobile/lib/main_teeth_preview.dart`
- `mobile/lib/features/student/diagnosis/view/chart_step.dart`
- `mobile/l10n/shared/clinical/`
- `mobile/test/shared/clinical/`, `mobile/test/features/student/diagnosis/`
- `mobile/android/app/src/main/AndroidManifest.xml`
- `tri/adr/ADR-8AG67XFP6MNRH-flutter-scene-for-the-3d-examination-models.md`, `README.md`

## Implementation steps

1. Add the engine, the model and the tooth material.
2. Draw the teeth, pick them, and connect them to the chart.
3. Test, and measure the speed on the emulator and on a phone.

## Required tests

- The points and meshes of all 32 teeth, the meaning of each letter, an unknown letter, a tap beside and far from a tooth, and every tooth inside the view on narrow and wide phones
- The chart without a model, and the diagnosis steps, as before

## Acceptance criteria

- Tapping a tooth on the model opens its codes, and the model shows each chosen condition.
- Without the model the chart works as before.
- The page scrolls with a finger on the model.
- Turning the model stays above 30 frames a second on a mid-range Android phone and in the web app on an iPhone.

## Checks

- `cd mobile && flutter analyze`
- `cd mobile && flutter test`
- `cd mobile && flutter build apk --release`
- `cd mobile && flutter build web --release --no-web-resources-cdn --base-href /app/`

## Evidence

[tri/evidence/T-1NR5XN4EPZDDW-20261231.md](../../tri/evidence/T-1NR5XN4EPZDDW-20261231.md): analyze, the full tests, the release apk and
the web build passed.

- Android emulator, the real app with the demo data: the teeth show in the diagnosis and in the supervisor's review, a tapped tooth opens its
  codes, and 36 to 49 frames a second in the test page.
- iPhone, in Safari: about 60 frames a second with drops to 30, before the drawing was made lighter. It was not measured again after it.
- **Still open:** the speed on a real mid-range Android phone. The task stays In Progress until then.
