import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_error.dart';
import '../../core/db/app_database.dart';
import '../models/lookups.dart';

/// Every lookup list (GET /lookups/): tooth codes, medical history items, sites, treatment
/// types, checklist, fault categories, sessions and settings. Screens read lookups only
/// through this repository (design section 10, "Working on a weak network").
abstract class LookupsRepository {
  /// The lists in the current language: from the local cache while it is less than a day
  /// old, otherwise checked with the server. Without a connection the cache is used however
  /// old it is.
  Future<Lookups> load();

  /// Checks with the server now (one cheap request: a 304 while nothing changed), for a
  /// pull to refresh or the app coming back to the front. Falls back to the cache offline.
  Future<Lookups> refresh();
}

/// [LookupsRepository] on the API and the `cached_lookups` drift table.
///
/// One row per language, because the server sends the names in the request language and
/// its ETag (`"lookups-<version>-<language>"`) changes with the version and the language.
/// The row keeps the body, the ETag and when it was last confirmed by the server.
class CachedLookupsRepository implements LookupsRepository {
  CachedLookupsRepository({
    required this._api,
    required AppDatabase database,
    required this._language,
    this._clock = DateTime.now,
    this.maxAge = const Duration(days: 1),
  }) : _db = database;

  static const _path = 'lookups/';

  final ApiClient _api;
  final AppDatabase _db;
  final String Function() _language;
  final DateTime Function() _clock;

  /// How long the cache is used without asking the server.
  final Duration maxAge;

  @override
  Future<Lookups> load() => _get(force: false);

  @override
  Future<Lookups> refresh() => _get(force: true);

  Future<Lookups> _get({required bool force}) async {
    final key = 'lookups:${_language()}';
    final cached = await _read(key);
    final now = _clock();
    if (cached != null && !force && now.difference(cached.row.fetchedAt) < maxAge) {
      return cached.lookups;
    }

    final ConditionalResult answer;
    try {
      answer = await _api.getIfChanged(_path, etag: cached?.row.version);
    } on ApiError catch (error) {
      if (cached != null && _isOffline(error)) return cached.lookups;
      rethrow;
    }

    if (answer.notModified && cached != null) {
      await (_db.update(
        _db.cachedLookups,
      )..where((t) => t.key.equals(key))).write(CachedLookupsCompanion(fetchedAt: Value(now)));
      return cached.lookups;
    }

    final body = answer.data;
    if (body is! Map<String, dynamic>) {
      throw const ApiError(code: ApiError.unknown, message: 'GET /lookups/ sent no lists');
    }
    final lookups = Lookups.fromJson(body);
    await _db
        .into(_db.cachedLookups)
        .insertOnConflictUpdate(
          CachedLookupsCompanion.insert(
            key: key,
            version: Value(answer.etag ?? '${lookups.version}'),
            payload: jsonEncode(body),
            fetchedAt: now,
          ),
        );
    return lookups;
  }

  /// The cached row of [key] with its lists, or null when there is none or it no longer
  /// matches the model (an app update changed it); the lists are then fetched again.
  Future<({CachedLookup row, Lookups lookups})?> _read(String key) async {
    final row = await (_db.select(
      _db.cachedLookups,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    try {
      final json = jsonDecode(row.payload) as Map<String, dynamic>;
      return (row: row, lookups: Lookups.fromJson(json));
    } on Object {
      return null;
    }
  }

  /// No usable answer from the server: no connection, no answer in time, or a server fault.
  static bool _isOffline(ApiError error) =>
      const {ApiError.networkError, ApiError.timeout, ApiError.serverError}.contains(error.code);
}
