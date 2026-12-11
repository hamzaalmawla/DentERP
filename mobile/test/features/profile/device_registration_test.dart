import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/profile/viewmodel/profile_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'profile_harness.dart';

Map<String, dynamic> _body(RequestOptions options) => options.data is String
    ? jsonDecode(options.data as String) as Map<String, dynamic>
    : options.data as Map<String, dynamic>;

void main() {
  late ProfileBackend backend;
  late FakePushTokenSource push;

  setUp(() {
    backend = ProfileBackend();
    push = FakePushTokenSource('fcm-1');
  });
  tearDown(() => push.close());

  test('test_sys03_device_registered_once_per_token_with_accept_language', () async {
    final container = profileContainer(backend, push: push);
    addTearDown(container.dispose);

    container.read(deviceRegistrationProvider);
    await settle();
    // The same login state again (for example after the password change) sends nothing.
    (container.read(authSessionProvider.notifier) as FakeSession).set(
      const AuthLoggedIn([Role.student]),
    );
    await settle();

    expect(backend.registrations, hasLength(1));
    final request = backend.registrations.single;
    expect(request.method, 'POST');
    expect(request.headers['Accept-Language'], 'ar');
    expect(_body(request), {'platform': 'android', 'token': 'fcm-1'});
  });

  test('a new token from the push service is registered', () async {
    final container = profileContainer(backend, push: push);
    addTearDown(container.dispose);
    container.read(deviceRegistrationProvider);
    await settle();

    push.refresh('fcm-2');
    await settle();

    expect(backend.registrations.map((r) => _body(r)['token']), ['fcm-1', 'fcm-2']);
  });

  test('changing the language registers the token again in that language', () async {
    final container = profileContainer(backend, push: push);
    addTearDown(container.dispose);
    container.read(deviceRegistrationProvider);
    await settle();

    container.read(apiLanguageProvider.notifier).select('en');
    await settle();

    expect(backend.registrations.map((r) => r.headers['Accept-Language']), ['ar', 'en']);
  });

  test('nothing is registered while logged out; the next login registers again', () async {
    final container = profileContainer(
      backend,
      session: const AuthLoggedOut(),
      push: push,
    );
    addTearDown(container.dispose);
    container.read(deviceRegistrationProvider);
    await settle();
    expect(backend.registrations, isEmpty);

    final session = container.read(authSessionProvider.notifier) as FakeSession;
    session.set(const AuthLoggedIn([Role.supervisor]));
    await settle();
    session.set(const AuthLoggedOut());
    push.refresh('fcm-1');
    await settle();
    session.set(const AuthLoggedIn([Role.technician]));
    await settle();

    // Once for each login; the refresh while logged out sent nothing.
    expect(backend.registrations, hasLength(2));
  });

  test('a password-change gate does not register', () async {
    final container = profileContainer(
      backend,
      session: const AuthPasswordChangeRequired([Role.student]),
      push: push,
    );
    addTearDown(container.dispose);
    container.read(deviceRegistrationProvider);
    await settle();
    expect(backend.registrations, isEmpty);
  });

  test('with push off (no Firebase files) nothing is sent', () async {
    final container = profileContainer(backend);
    addTearDown(container.dispose);
    container.read(deviceRegistrationProvider);
    await settle();
    expect(backend.registrations, isEmpty);
  });

  test('a failed registration is tried again at the next event', () async {
    var fail = true;
    backend.devices = (_) => fail ? FakeResponse(503, errorBody('server_error')) : null;
    final container = profileContainer(backend, push: push);
    addTearDown(container.dispose);
    container.read(deviceRegistrationProvider);
    await settle();
    expect(backend.registrations, hasLength(1));

    fail = false;
    container.read(apiLanguageProvider.notifier).select('en');
    await settle();

    expect(backend.registrations, hasLength(2));
  });
}
