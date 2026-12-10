import 'package:flutter_test/flutter_test.dart';
import 'package:spu_dental/core/api/api_error.dart';
import 'package:spu_dental/core/api/token_store.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';

import 'auth_harness.dart';

void main() {
  test('login posts the credentials without a token and saves tokens and roles', () async {
    final backend = AuthBackend({
      'auth/login/': (_) => FakeResponse(200, loginBody(roles: ['student', 'supervisor'])),
    });
    final container = authContainer(backend);
    addTearDown(container.dispose);

    final info = await container.read(authRepositoryProvider).login(' demo ', 'pw');

    final request = backend.adapter.to('auth/login/').single;
    expect(request.data, {'username': 'demo', 'password': 'pw'});
    expect(request.headers['Authorization'], isNull);
    expect(info.roles, [Role.student, Role.supervisor]);
    final store = container.read(secureSessionStoreProvider);
    expect(await store.read(), const AuthTokens(access: 'a1', refresh: 'r1'));
    expect(await store.readRoles(), [Role.student, Role.supervisor]);
  });

  test('a failed login throws the API error and saves nothing', () async {
    final backend = AuthBackend({
      'auth/login/': (_) => FakeResponse(400, errorBody('invalid_credentials')),
    });
    final container = authContainer(backend);
    addTearDown(container.dispose);

    await expectLater(
      container.read(authRepositoryProvider).login('demo', 'bad'),
      throwsA(isA<ApiError>().having((e) => e.code, 'code', 'invalid_credentials')),
    );
    expect(await container.read(authRepositoryProvider).hasSession(), isFalse);
  });

  test('changing the password saves the new token pair', () async {
    final backend = AuthBackend({
      'me/password/': (_) => const FakeResponse(200, {'access': 'a2', 'refresh': 'r2'}),
    });
    final container = authContainer(backend, stored: savedSession);
    addTearDown(container.dispose);

    await container.read(authRepositoryProvider).changePassword('old', 'new-pass-1');

    expect(backend.adapter.to('me/password/').single.data, {
      'current_password': 'old',
      'new_password': 'new-pass-1',
    });
    expect(
      await container.read(secureSessionStoreProvider).read(),
      const AuthTokens(access: 'a2', refresh: 'r2'),
    );
  });

  test('logout revokes the refresh token and clears the store', () async {
    final backend = AuthBackend({'auth/logout/': (_) => const FakeResponse(204)});
    final container = authContainer(backend, stored: savedSession);
    addTearDown(container.dispose);

    await container.read(authRepositoryProvider).logout();

    expect(backend.adapter.to('auth/logout/').single.data, {'refresh': 'r0'});
    final store = container.read(secureSessionStoreProvider);
    expect(await store.read(), isNull);
    expect(await store.readRoles(), isEmpty);
  });

  test('logout clears the store even when the server cannot be reached', () async {
    final backend = AuthBackend({'auth/logout/': (_) => FakeResponse(500, errorBody('x'))});
    final container = authContainer(backend, stored: savedSession);
    addTearDown(container.dispose);

    await container.read(authRepositoryProvider).logout();

    expect(await container.read(secureSessionStoreProvider).read(), isNull);
  });
}
