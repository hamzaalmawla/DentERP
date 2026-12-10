import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/features/auth/session/model/secure_session_store.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_providers.dart';

import '../../core/api/fake_adapter.dart';

export '../../core/api/fake_adapter.dart';

/// A fake backend for the auth endpoints: [routes] maps the end of a path to its answer.
class AuthBackend {
  AuthBackend(this.routes) {
    adapter = FakeAdapter((options) async {
      for (final entry in routes.entries) {
        if (options.path.endsWith(entry.key)) return entry.value(options);
      }
      return FakeResponse(404, errorBody('not_found'));
    });
  }

  final Map<String, FakeResponse Function(RequestOptions)> routes;
  late final FakeAdapter adapter;
}

/// The login answer of the demo backend.
Map<String, Object?> loginBody({bool mustChange = false, List<String> roles = const ['student']}) =>
    <String, Object?>{
      'access': 'a1',
      'refresh': 'r1',
      'must_change_password': mustChange,
      'roles': roles,
    };

Map<String, Object?> profileBody({
  bool mustChange = false,
  List<String> roles = const ['student'],
}) => <String, Object?>{
  'id': 1,
  'username': 'demo_student_01',
  'full_name_ar': 'طالب',
  'full_name_en': 'Student',
  'phone': '',
  'university_id': null,
  'roles': roles,
  'active_role': null,
  'must_change_password': mustChange,
  'last_login': null,
};

/// A container whose API client talks to [backend] and whose secure storage starts with
/// [stored]. The real interceptors run.
ProviderContainer authContainer(
  AuthBackend backend, {
  Map<String, String> stored = const {},
  DateTime Function()? clock,
}) {
  FlutterSecureStorage.setMockInitialValues(Map.of(stored));
  final store = SecureSessionStore();
  final container = ProviderContainer(
    overrides: [
      secureSessionStoreProvider.overrideWithValue(store),
      tokenStoreProvider.overrideWithValue(store),
      if (clock != null) clockProvider.overrideWithValue(clock),
    ],
  );
  container.read(dioProvider).httpClientAdapter = backend.adapter;
  return container;
}

/// Saved tokens and roles of a logged-in student.
const savedSession = <String, String>{
  'auth.access': 'a0',
  'auth.refresh': 'r0',
  'auth.roles': 'student',
};
