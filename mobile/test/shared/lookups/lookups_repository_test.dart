import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_client.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/auth_session_events.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/core/db/app_database.dart';
import 'package:spu_dental/shared/grading/grading.dart';
import 'package:spu_dental/shared/lookups/lookups_repository.dart';

import '../../core/api/fake_adapter.dart';
import 'lookups_fixtures.dart';

String etagOf(int version, String language) => '"lookups-$version-$language"';

/// A fake backend for GET /lookups/ that answers like the real view: 304 when
/// If-None-Match matches the current version and language, else the lists and the ETag.
class LookupsServer {
  int version = 1;
  bool offline = false;

  late final FakeAdapter adapter = FakeAdapter((options) async {
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final language = options.headers['Accept-Language'] as String;
    final etag = etagOf(version, language);
    if (options.headers['If-None-Match'] == etag) {
      return FakeResponse(304, null, {'etag': etag});
    }
    final department = language == 'ar' ? 'التشخيص' : 'Diagnosis';
    return FakeResponse(200, lookupsBody(version, department: department), {
      'etag': etag,
    });
  });

  int get calls => adapter.to('lookups/').length;
}

void main() {
  late LookupsServer server;
  late AuthSessionEvents events;
  late AppDatabase db;
  late DateTime now;
  late String language;
  late LookupsRepository repository;

  setUp(() {
    server = LookupsServer();
    events = AuthSessionEvents();
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 11, 8);
    language = 'ar';
    final api = ApiClient(
      createApiDio(
        baseUrl: 'http://api.test/api/v1/',
        tokenStore: InMemoryTokenStore(
          const AuthTokens(access: 'acc', refresh: 'ref'),
        ),
        sessionEvents: events,
        activeRole: () => null,
        language: () => language,
        adapter: server.adapter,
      ),
    );
    repository = CachedLookupsRepository(
      api: api,
      database: db,
      language: () => language,
      clock: () => now,
    );
  });

  tearDown(() async {
    await events.close();
    await db.close();
  });

  Future<CachedLookup?> row(String language) => (db.select(
    db.cachedLookups,
  )..where((t) => t.key.equals('lookups:$language'))).getSingleOrNull();

  test(
    'the first load fetches the lists and keeps them with their ETag',
    () async {
      final lookups = await repository.load();

      expect(lookups.version, 1);
      expect(lookups.departments.single.name, 'التشخيص');
      expect(server.calls, 1);
      final cached = await row('ar');
      expect(cached!.version, etagOf(1, 'ar'));
      expect(cached.fetchedAt.isAtSameMomentAs(now), isTrue);
    },
  );

  test('served from cache while less than a day old', () async {
    await repository.load();
    now = now.add(const Duration(hours: 23));
    server.version = 2;

    final lookups = await repository.load();

    expect(lookups.version, 1);
    expect(server.calls, 1);
  });

  test('after a day it asks with If-None-Match; a 304 keeps the cache for another day', () async {
    await repository.load();
    now = now.add(const Duration(days: 1, minutes: 1));

    final lookups = await repository.load();

    expect(lookups.version, 1);
    expect(server.calls, 2);
    expect(
      server.adapter.requests.last.headers['If-None-Match'],
      etagOf(1, 'ar'),
    );
    final cached = await row('ar');
    expect(cached!.fetchedAt.isAtSameMomentAs(now), isTrue);

    now = now.add(const Duration(hours: 12));
    await repository.load();
    expect(server.calls, 2);
  });

  test('refreshed on a new version only', () async {
    await repository.load();
    now = now.add(const Duration(days: 2));
    server.version = 2;

    final lookups = await repository.load();

    expect(lookups.version, 2);
    final cached = await row('ar');
    expect(cached!.version, etagOf(2, 'ar'));
    expect(cached.payload, contains('"version":2'));
  });

  test(
    'refresh() checks the version now, even when the cache is fresh',
    () async {
      await repository.load();
      now = now.add(const Duration(minutes: 5));

      expect((await repository.refresh()).version, 1);
      expect(
        server.adapter.requests.last.headers['If-None-Match'],
        etagOf(1, 'ar'),
      );

      server.version = 3;
      expect((await repository.refresh()).version, 3);
      expect(server.calls, 3);
    },
  );

  test('works offline from cache, even an old one', () async {
    await repository.load();
    now = now.add(const Duration(days: 5));
    server.offline = true;

    final lookups = await repository.load();

    expect(lookups.version, 1);
    expect(lookups.toothCodes.single.letter, 'C');
    expect((await repository.refresh()).version, 1);
  });

  test('offline with nothing cached is a network error', () async {
    server.offline = true;

    expect(
      repository.load,
      throwsA(
        isA<ApiError>().having((e) => e.code, 'code', ApiError.networkError),
      ),
    );
  });

  test('each language has its own cache, since the names differ', () async {
    await repository.load();
    language = 'en';

    final english = await repository.load();

    expect(english.departments.single.name, 'Diagnosis');
    expect(server.calls, 2);
    expect(
      server.adapter.requests.last.headers.containsKey('If-None-Match'),
      isFalse,
    );
    expect((await row('ar'))!.payload, contains('التشخيص'));
  });

  test('a cache row that no longer parses is fetched again', () async {
    await db
        .into(db.cachedLookups)
        .insert(
          CachedLookupsCompanion.insert(
            key: 'lookups:ar',
            version: const Value('"lookups-1-ar"'),
            payload: '{"version": "broken"}',
            fetchedAt: now,
          ),
        );

    final lookups = await repository.load();

    expect(lookups.version, 1);
    expect(server.calls, 1);
    expect(
      server.adapter.requests.single.headers.containsKey('If-None-Match'),
      isFalse,
    );
  });

  test('test_p115_the_lists_carry_the_grading_schemes', () async {
    final lookups = await repository.load();

    expect(lookups.gradingSchemes.map((s) => s.id), [1, 2, 3]);
    final numeric = lookups.gradingScheme(1)!;
    expect(numeric.type, GradingType.numeric);
    expect((numeric.min, numeric.max), (0, 100));
    expect(lookups.gradingScheme(2)!.codes, ['A', 'B', 'C']);
    expect(lookups.gradingScheme(3)!.type, GradingType.passFail);
    expect(lookups.gradingScheme(9), isNull);
  });

  test(
    'test_p115_a_cache_from_before_the_grading_schemes_is_fetched_again',
    () async {
      final old = Map<String, Object?>.of(lookupsBody(1))
        ..remove('grading_schemes');
      await db
          .into(db.cachedLookups)
          .insert(
            CachedLookupsCompanion.insert(
              key: 'lookups:ar',
              version: Value(etagOf(1, 'ar')),
              payload: jsonEncode(old),
              fetchedAt: now,
            ),
          );

      final lookups = await repository.load();

      expect(lookups.gradingSchemes, hasLength(3));
      expect(server.calls, 1);
      expect(
        server.adapter.requests.single.headers.containsKey('If-None-Match'),
        isFalse,
      );
    },
  );
}
