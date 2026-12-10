import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_source.dart';

export 'connectivity_source.dart';

/// The [ConnectivitySource]; tests override it with a fake.
final connectivitySourceProvider = Provider<ConnectivitySource>((ref) => ConnectivityPlusSource());

/// Online / offline, emitting only when the status changes.
final connectivityStatusProvider = StreamProvider<ConnectivityStatus>(
  (ref) => ref.watch(connectivitySourceProvider).watch().distinct(),
);
