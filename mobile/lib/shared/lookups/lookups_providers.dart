import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_providers.dart';
import '../../core/db/database_provider.dart';
import '../models/lookups.dart';
import 'lookups_repository.dart';

/// The app's [LookupsRepository]. Tests override it with a fake.
final lookupsRepositoryProvider = Provider<LookupsRepository>(
  (ref) => CachedLookupsRepository(
    api: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
    language: () => ref.read(apiLanguageProvider),
  ),
);

/// The lookup lists for ViewModels: loaded once, and again when the language changes
/// (the names come in the request language). `ref.invalidate(lookupsProvider)` after
/// [LookupsRepository.refresh] shows a newer version.
final lookupsProvider = FutureProvider<Lookups>((ref) {
  ref.watch(apiLanguageProvider);
  return ref.watch(lookupsRepositoryProvider).load();
});
