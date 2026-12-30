import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/core/router/active_role.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_providers.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'auth_harness.dart';

/// The app opens on the saved role at once; the server's answer about the account comes
/// later and corrects the session when something changed (T-73F1HZE8765CJ).
void main() {
  /// The answer to `me/`, given when the test completes it.
  late Completer<FakeResponse> profile;
  late Map<String, FakeResponse> others;
  late FakeAdapter server;
  late List<AuthSession> seen;

  setUp(() {
    profile = Completer<FakeResponse>();
    others = {};
    seen = [];
    server = FakeAdapter((options) async {
      if (options.path.endsWith('me/')) return profile.future;
      for (final MapEntry(:key, :value) in others.entries) {
        if (options.path.endsWith(key)) return value;
      }
      return FakeResponse(404, errorBody('not_found'));
    });
  });

  ProviderContainer open({Map<String, String> stored = savedSession}) {
    final container = authContainer(AuthBackend({}), stored: stored);
    container.read(dioProvider).httpClientAdapter = server;
    addTearDown(container.dispose);
    container.listen(authSessionProvider, (_, next) => seen.add(next));
    container.listen(activeAppRoleProvider, (_, _) {});
    return container;
  }

  AuthSession session(ProviderContainer container) => container.read(authSessionProvider);

  Future<void> answer(ProviderContainer container, FakeResponse response) async {
    profile.complete(response);
    await container.read(authSessionProvider.notifier).ready;
    await pumpEventQueue();
  }

  test('test_us04_the_app_opens_on_the_saved_role_before_the_server_answers', () async {
    final container = open();
    await pumpEventQueue();

    expect(server.requests.where((r) => r.path.endsWith('me/')), hasLength(1));
    expect(profile.isCompleted, isFalse);
    expect((session(container) as AuthLoggedIn).roles, [Role.student]);
  });

  test('the same roles from the server change nothing on the screen', () async {
    final container = open();
    await pumpEventQueue();

    await answer(container, FakeResponse(200, profileBody()));

    expect(seen, hasLength(1), reason: 'the session was set once');
  });

  test('test_us04_roles_changed_on_the_server_replace_the_saved_ones', () async {
    final container = open();
    await pumpEventQueue();

    await answer(container, FakeResponse(200, profileBody(roles: ['supervisor'])));

    expect((session(container) as AuthLoggedIn).roles, [Role.supervisor]);
    expect(await container.read(secureSessionStoreProvider).readRoles(), [Role.supervisor]);
  });

  test('a session without saved roles waits for the server', () async {
    final container = open(stored: const {'auth.access': 'a0', 'auth.refresh': 'r0'});
    await pumpEventQueue();
    expect(session(container), isA<AuthRestoring>());

    await answer(container, FakeResponse(200, profileBody()));

    expect((session(container) as AuthLoggedIn).roles, [Role.student]);
  });

  test('test_us04_a_refused_session_goes_to_login_and_forgets_the_tokens', () async {
    others['auth/refresh/'] = FakeResponse(401, errorBody('token_invalid'));
    final container = open();
    await pumpEventQueue();
    expect(session(container), isA<AuthLoggedIn>());

    await answer(container, FakeResponse(401, errorBody('token_not_valid')));

    expect(session(container), isA<AuthLoggedOut>());
    expect(await container.read(secureSessionStoreProvider).read(), isNull);
  });

  test('an account the server refuses goes to login', () async {
    final container = open();
    await pumpEventQueue();

    await answer(container, FakeResponse(403, errorBody('permission_denied')));

    expect(session(container), isA<AuthLoggedOut>());
  });

  test('a server that fails or cannot be reached leaves the app open', () async {
    final failing = open();
    await pumpEventQueue();
    await answer(failing, FakeResponse(500, errorBody('server_error')));
    expect(session(failing), isA<AuthLoggedIn>());

    profile = Completer<FakeResponse>();
    final offline = open();
    await pumpEventQueue();
    profile.completeError(
      DioException(requestOptions: RequestOptions(), type: DioExceptionType.connectionError),
    );
    await offline.read(authSessionProvider.notifier).ready;
    expect(session(offline), isA<AuthLoggedIn>());
  });

  group('a temporary password', () {
    test('test_us04_opens_the_change_screen_at_once_never_the_home', () async {
      others['auth/login/'] = FakeResponse(200, loginBody(mustChange: true));
      final first = open(stored: const {});
      await first.read(authSessionProvider.notifier).ready;
      await first.read(authRepositoryProvider).login('demo', 'temp');

      // The app is closed and opened again with what the login saved.
      seen.clear();
      final store = first.read(secureSessionStoreProvider);
      final again = ProviderContainer(
        overrides: [
          secureSessionStoreProvider.overrideWithValue(store),
          tokenStoreProvider.overrideWithValue(store),
        ],
      );
      addTearDown(again.dispose);
      again.read(dioProvider).httpClientAdapter = server;
      again.listen(authSessionProvider, (_, next) => seen.add(next));
      await pumpEventQueue();

      expect(session(again), isA<AuthPasswordChangeRequired>());
      expect(seen.whereType<AuthLoggedIn>(), isEmpty);
    });

    test('set by the administrator meanwhile, it moves the user to the change screen', () async {
      final container = open();
      await pumpEventQueue();

      await answer(container, FakeResponse(200, profileBody(mustChange: true)));

      expect(session(container), isA<AuthPasswordChangeRequired>());
      expect(
        await container.read(secureSessionStoreProvider).readMustChangePassword(),
        isTrue,
      );
    });

    test('once changed, the next start opens the home', () async {
      others['me/password/'] = const FakeResponse(200, {'access': 'a2', 'refresh': 'r2'});
      final container = open(stored: const {...savedSession, 'auth.mustChangePassword': 'true'});
      await pumpEventQueue();
      expect(session(container), isA<AuthPasswordChangeRequired>());

      await container.read(authRepositoryProvider).changePassword('temp', 'New-pass-1');
      container.read(authSessionProvider.notifier).passwordChanged();
      // The answer to the question asked before the change is of no use any more.
      await answer(container, FakeResponse(200, profileBody(mustChange: true)));

      expect(session(container), isA<AuthLoggedIn>());
      expect(
        await container.read(secureSessionStoreProvider).readMustChangePassword(),
        isFalse,
      );
    });
  });

  group('the user acts before the server answers', () {
    test('test_us04_a_late_answer_does_not_log_a_user_in_again', () async {
      others['auth/logout/'] = const FakeResponse(204);
      final container = open();
      await pumpEventQueue();

      await container.read(authSessionProvider.notifier).logout();
      await answer(container, FakeResponse(200, profileBody()));

      expect(session(container), isA<AuthLoggedOut>());
      expect(await container.read(secureSessionStoreProvider).readRoles(), isEmpty);
    });

    test('test_us04_a_late_answer_does_not_give_its_roles_to_the_next_user', () async {
      others['auth/logout/'] = const FakeResponse(204);
      others['auth/login/'] = FakeResponse(200, loginBody(roles: ['technician']));
      final container = open();
      await pumpEventQueue();

      final controller = container.read(authSessionProvider.notifier);
      await controller.logout();
      controller.loggedIn(await container.read(authRepositoryProvider).login('other', 'pw'));
      await answer(container, FakeResponse(200, profileBody(roles: ['supervisor'])));

      expect((session(container) as AuthLoggedIn).roles, [Role.technician]);
      expect(await container.read(secureSessionStoreProvider).readRoles(), [Role.technician]);
    });
  });

  group('the role in use', () {
    const two = {
      'auth.access': 'a0',
      'auth.refresh': 'r0',
      'auth.roles': 'student,supervisor',
    };

    test('test_us04_a_role_taken_away_is_no_longer_sent_to_the_server', () async {
      final container = open(stored: two);
      await pumpEventQueue();
      container.read(activeAppRoleProvider.notifier).select(Role.supervisor);
      expect(container.read(apiActiveRoleProvider), 'supervisor');

      await answer(container, FakeResponse(200, profileBody()));

      expect(container.read(activeAppRoleProvider), isNull);
      expect(container.read(apiActiveRoleProvider), isNull);
    });

    test('a role the user still has stays chosen', () async {
      final container = open(stored: two);
      await pumpEventQueue();
      container.read(activeAppRoleProvider.notifier).select(Role.supervisor);

      await answer(
        container,
        FakeResponse(200, profileBody(roles: ['student', 'supervisor', 'technician'])),
      );

      expect(container.read(activeAppRoleProvider), Role.supervisor);
      expect(container.read(apiActiveRoleProvider), 'supervisor');
    });
  });
}
