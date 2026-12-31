import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tooth_model.dart';

/// The 3D teeth, or null where they cannot be drawn: an old phone or browser, or a
/// load that takes too long. The chart then shows the teeth as squares, so the
/// student can always go on.
final toothModelProvider = FutureProvider.autoDispose<ToothModel?>((ref) async {
  // Kept while the app runs: loading it again would make each visit wait.
  ref.keepAlive();
  try {
    return await ToothModel.load().timeout(const Duration(seconds: 12));
  } catch (error) {
    // Holds no patient data: only why the engine did not start.
    debugPrint('The 3D teeth are not available: $error');
    return null;
  }
}, retry: (_, _) => null);
