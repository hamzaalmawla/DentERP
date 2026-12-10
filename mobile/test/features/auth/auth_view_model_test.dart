import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/features/auth/login/viewmodel/login_view_model.dart';
import 'package:spu_dental/features/auth/password/viewmodel/change_password_view_model.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_providers.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'auth_harness.dart';

void main() {
  Future<void> ready(ProviderContainer container) =>
      container.read(authSessionProvider.notifier).ready;

  group('login', () {
    test('test_us04_login_success_opens_the_session_with_the_app_roles', () async {
      final backend = AuthBackend({
        'auth/login/': (_) => FakeResponse(200, loginBody(roles: ['technician', 'future_role'])),
      });
      final container = authContainer(backend);
      addTearDown(container.dispose);
      container.listen(loginViewModelProvider, (_, _) {});
      await ready(container);
      expect(container.read(authSessionProvider), isA<AuthLoggedOut>());

      await container.read(loginViewModelProvider.notifier).submit('demo', 'pw');

      final session = container.read(authSessionProvider);
      expect(session, isA<AuthLoggedIn>());
      expect((session as AuthLoggedIn).roles, [Role.technician]);
      expect(container.read(loginViewModelProvider).errorCode, isNull);
    });

    test('test_us04_wrong_password_shows_the_error_and_stays_logged_out', () async {
      final backend = AuthBackend({
        'auth/login/': (_) => FakeResponse(400, errorBody('invalid_credentials')),
      });
      final container = authContainer(backend);
      addTearDown(container.dispose);
      container.listen(loginViewModelProvider, (_, _) {});
      await ready(container);

      await container.read(loginViewModelProvider.notifier).submit('demo', 'bad');

      expect(container.read(loginViewModelProvider).errorCode, 'invalid_credentials');
      expect(container.read(authSessionProvider), isA<AuthLoggedOut>());
    });

    test('test_us04_locked_account_shows_the_remaining_time', () async {
      final now = DateTime(2026, 12, 10, 9);
      final until = now.add(const Duration(minutes: 12));
      final backend = AuthBackend({
        'auth/login/': (_) => FakeResponse(403, {
          'code': 'account_locked',
          'message': '',
          'details': {'locked_until': until.toUtc().toIso8601String()},
        }),
      });
      final container = authContainer(backend, clock: () => now);
      addTearDown(container.dispose);
      container.listen(loginViewModelProvider, (_, _) {});

      await container.read(loginViewModelProvider.notifier).submit('demo', 'bad');

      final state = container.read(loginViewModelProvider);
      expect(state.errorCode, 'account_locked');
      expect(state.remaining(now), const Duration(minutes: 12));
      expect(state.remaining(until), isNull);
    });

    test('empty fields are not sent', () async {
      final backend = AuthBackend({});
      final container = authContainer(backend);
      addTearDown(container.dispose);
      container.listen(loginViewModelProvider, (_, _) {});

      await container.read(loginViewModelProvider.notifier).submit('  ', 'pw');

      expect(backend.adapter.requests, isEmpty);
    });
  });

  group('temporary password', () {
    test('test_us04_password_change_required_goes_to_the_change_screen', () async {
      final backend = AuthBackend({
        'auth/login/': (_) => FakeResponse(200, loginBody(mustChange: true)),
        'me/password/': (_) => const FakeResponse(200, {'access': 'a2', 'refresh': 'r2'}),
      });
      final container = authContainer(backend);
      addTearDown(container.dispose);
      container.listen(loginViewModelProvider, (_, _) {});
      container.listen(changePasswordViewModelProvider, (_, _) {});

      await container.read(loginViewModelProvider.notifier).submit('demo', 'temp');
      expect(container.read(authSessionProvider), isA<AuthPasswordChangeRequired>());

      await container
          .read(changePasswordViewModelProvider.notifier)
          .submit(currentPassword: 'temp', newPassword: 'New-pass-1', confirmation: 'New-pass-1');

      expect(container.read(authSessionProvider), isA<AuthLoggedIn>());
    });

    test('the new password must be repeated the same and nothing is sent otherwise', () async {
      final backend = AuthBackend({});
      final container = authContainer(backend, stored: savedSession);
      addTearDown(container.dispose);
      container.listen(changePasswordViewModelProvider, (_, _) {});
      final viewModel = container.read(changePasswordViewModelProvider.notifier);

      await viewModel.submit(currentPassword: 'a', newPassword: 'b', confirmation: 'c');
      expect(container.read(changePasswordViewModelProvider).errorCode, 'password_mismatch');
      await viewModel.submit(currentPassword: '', newPassword: 'b', confirmation: 'b');
      expect(container.read(changePasswordViewModelProvider).errorCode, 'value_required');
      expect(backend.adapter.to('me/password/'), isEmpty);
    });

    test('a refused new password shows the server code', () async {
      final backend = AuthBackend({
        'me/password/': (_) => FakeResponse(400, errorBody('password_invalid')),
      });
      final container = authContainer(backend, stored: savedSession);
      addTearDown(container.dispose);
      container.listen(changePasswordViewModelProvider, (_, _) {});

      await container
          .read(changePasswordViewModelProvider.notifier)
          .submit(currentPassword: 'a', newPassword: '1', confirmation: '1');

      expect(container.read(changePasswordViewModelProvider).errorCode, 'password_invalid');
    });
  });

  group('staying logged in', () {
    test('test_us04_saved_session_opens_without_login', () async {
      final backend = AuthBackend({
        'me/': (_) => FakeResponse(200, profileBody(roles: ['supervisor'])),
      });
      final container = authContainer(backend, stored: savedSession);
      addTearDown(container.dispose);

      container.read(authSessionProvider);
      await ready(container);

      expect((container.read(authSessionProvider) as AuthLoggedIn).roles, [Role.supervisor]);
    });

    test('without a network the saved roles open the app', () async {
      final backend = AuthBackend({
        'me/': (o) => throw DioException(requestOptions: o, type: DioExceptionType.connectionError),
      });
      final container = authContainer(backend, stored: savedSession);
      addTearDown(container.dispose);

      container.read(authSessionProvider);
      await ready(container);

      expect((container.read(authSessionProvider) as AuthLoggedIn).roles, [Role.student]);
    });

    test('a saved session with a temporary password opens the change screen', () async {
      final backend = AuthBackend({'me/': (_) => FakeResponse(200, profileBody(mustChange: true))});
      final container = authContainer(backend, stored: savedSession);
      addTearDown(container.dispose);

      container.read(authSessionProvider);
      await ready(container);

      expect(container.read(authSessionProvider), isA<AuthPasswordChangeRequired>());
    });

    test('nothing saved opens the login screen', () async {
      final container = authContainer(AuthBackend({}));
      addTearDown(container.dispose);

      container.read(authSessionProvider);
      await ready(container);

      expect(container.read(authSessionProvider), isA<AuthLoggedOut>());
    });

    test('a refused refresh token (30 days unused) logs the user out', () async {
      final container = authContainer(AuthBackend({}), stored: savedSession);
      addTearDown(container.dispose);
      container.read(authSessionProvider);

      container.read(authSessionEventsProvider).emitLoggedOut();
      await Future<void>.delayed(Duration.zero);

      expect(container.read(authSessionProvider), isA<AuthLoggedOut>());
    });
  });

  test('test_us04_logout_clears_the_tokens_and_the_active_role', () async {
    final backend = AuthBackend({
      'me/': (_) => FakeResponse(200, profileBody()),
      'auth/logout/': (_) => const FakeResponse(204),
    });
    final container = authContainer(backend, stored: savedSession);
    addTearDown(container.dispose);
    container.read(authSessionProvider);
    await ready(container);
    container.read(apiActiveRoleProvider.notifier).select('student');

    await container.read(authSessionProvider.notifier).logout();

    expect(container.read(authSessionProvider), isA<AuthLoggedOut>());
    expect(await container.read(secureSessionStoreProvider).read(), isNull);
    expect(container.read(apiActiveRoleProvider), isNull);
    expect(backend.adapter.to('auth/logout/'), hasLength(1));
  });
}
