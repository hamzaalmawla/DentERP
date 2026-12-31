import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/local_work/local_work.dart';

/// Everything on this phone that its user has not submitted (P2.2h), oldest first: what the
/// logout warns about, and the images that name no user.
class UnsentViewModel extends AsyncNotifier<List<KeptWork>> {
  @override
  Future<List<KeptWork>> build() async {
    final works = ref.watch(localWorkProvider);
    final userId = await ref.watch(loggedInUserProvider)();
    if (userId == null) return const [];
    return [for (final work in works) ...await work.kept(userId)]
      ..sort((a, b) => a.since.compareTo(b.since));
  }

  /// Reads the list again (retry).
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // The failure is shown from the state.
    }
  }

  /// Deletes [work] for good, once the user has confirmed; false when it did not work.
  Future<bool> delete(KeptWork work) => _change(work.delete);

  /// Makes [work], which names no user, the logged-in user's; false when it did not work.
  Future<bool> claim(KeptWork work) => _change(() async => work.claim?.call());

  Future<bool> _change(Future<void> Function() action) async {
    try {
      await action();
    } on Object {
      return false;
    }
    if (ref.mounted) await refresh();
    return true;
  }
}

/// Dropped with the screen, so nothing of it is left for the next user of the phone.
final unsentViewModelProvider = AsyncNotifierProvider.autoDispose<UnsentViewModel, List<KeptWork>>(
  UnsentViewModel.new,
  retry: (_, _) => null,
);

/// The picture of the work with this key; null when there is none to show.
final unsentPreviewProvider = FutureProvider.autoDispose.family<Uint8List?, String>((
  ref,
  key,
) async {
  final list = await ref.watch(unsentViewModelProvider.future);
  return list.where((work) => work.key == key).firstOrNull?.preview?.call();
}, retry: (_, _) => null);
