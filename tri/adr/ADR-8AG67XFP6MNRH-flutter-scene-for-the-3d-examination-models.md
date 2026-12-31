# ADR-8AG67XFP6MNRH: flutter_scene for the 3D examination models

- Status: Proposed
- Date: 2026-12-31

## Context

The teeth, mouth and gum examinations of form F1 become 3D models (approved as a web prototype on
2026-12-31). The app is Flutter, for Android and as a web app on the iPhone, and has no 3D engine. The
model must run on the phones students own, and a phone that cannot draw it must not stop a diagnosis.

## Decision

1. **`flutter_scene` 0.25.1**, pinned. It draws inside Flutter on Android and the web. New direct
   dependencies with it: `vector_math` (its vector types) and `hooks` (its build step).
2. **Flutter GPU is switched on** in the Android manifest, which the engine needs there. The iPhone uses
   the web app, which needs no switch; there is no native iPhone build.
3. **The flat chart stays.** It is used for the primary teeth, which the model does not have, for
   screen readers, when the user chooses it, and whenever the model does not load within 12 seconds.
4. **The findings do not change.** The model only shows and picks teeth; the records, the API and the
   codes stay as they are. The look of a tooth follows the letter of its code (form F1); an unknown
   letter shows only its badge.
5. **Nothing is drawn while nothing moves**, and the engine may lower its resolution on a slow phone.

## Alternatives

- **The three.js prototype in a web view:** a second runtime in the app, slower to open, and it needs
  its own bridge for the findings.
- **`model_viewer_plus`:** shows a model but cannot pick a tooth or change one.
- **Pictures drawn from the model beforehand:** no turning, and one picture for every condition.

## Consequences

- The engine is before version 1.0: each update is its own task, tested on a phone.
- The first build on a machine compiles the engine's shaders and takes several minutes longer.
- The tooth models are CC BY 4.0: the credit under the model must stay.

## Reconsideration

Less than 30 frames a second while turning on a mid-range Android phone (NFR-01), or a Flutter update
the engine does not follow.
