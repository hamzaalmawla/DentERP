import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/diagnoses.dart';
import '../../models/enums.dart';
import '../../models/lookups.dart';
import 'tooth_scene.dart' deferred as scene;

/// Draws the loaded 3D teeth.
typedef ToothModelBuilder = Widget Function({
  required List<ToothCode> codes,
  required List<ToothFinding> findings,
  int? selected,
  ValueChanged<int>? onTooth,
});

/// Draws the loaded 3D mouth, turned to `area`.
typedef MouthModelBuilder = Widget Function({
  required MouthArea? area,
  required Set<MouthArea> findings,
  ValueChanged<MouthArea>? onArea,
});

/// Draws one tooth in its gum. `plaque` and `calculus` go from 0, none, to 1, the whole crown.
typedef GumModelBuilder = Widget Function({
  required int tooth,
  required bool lingual,
  required double plaque,
  required double calculus,
});

/// The 3D teeth, or null where they cannot be drawn: an old phone or browser, or a
/// load that takes too long. The chart then shows the teeth as squares, so the
/// student can always go on.
final toothModelProvider = FutureProvider.autoDispose<ToothModelBuilder?>(
  (ref) => _load(ref, () => scene.loadToothScene()),
  retry: (_, _) => null,
);

/// The 3D mouth, or null where it cannot be drawn. The areas then show by name only.
final mouthModelProvider = FutureProvider.autoDispose<MouthModelBuilder?>(
  (ref) => _load(ref, () => scene.loadMouthScene()),
  retry: (_, _) => null,
);

/// The teeth of the gum scores in 3D, or null where they cannot be drawn.
final gumModelProvider = FutureProvider.autoDispose<GumModelBuilder?>(
  (ref) => _load(ref, () => scene.loadGumScene()),
  retry: (_, _) => null,
);

Future<T?> _load<T>(Ref ref, Future<T> Function() model) async {
  // Kept while the app runs: loading it again would make each visit wait.
  final kept = ref.keepAlive();
  try {
    return await scene.loadLibrary().then((_) => model()).timeout(const Duration(seconds: 45));
  } on TimeoutException {
    // A slow network: the next visit tries again, with what has arrived by then.
    kept.close();
    return null;
  } catch (error) {
    // Holds no patient data: only why the engine did not start.
    debugPrint('A 3D model is not available: $error');
    return null;
  }
}
