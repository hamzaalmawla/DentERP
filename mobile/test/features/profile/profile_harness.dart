import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:spu_dental/core/api/api_providers.dart';
import 'package:spu_dental/features/auth/session/model/auth_session.dart';
import 'package:spu_dental/features/auth/session/viewmodel/auth_session_controller.dart';
import 'package:spu_dental/features/profile/model/push_token_source.dart';
import 'package:spu_dental/features/profile/viewmodel/profile_providers.dart';
import 'package:spu_dental/shared/models/enums.dart';

import '../../core/api/fake_adapter.dart';

export '../../core/api/fake_adapter.dart';

/// A session that starts in [initial], can be moved with [set], and logs out without the
/// network.
class FakeSession extends AuthSessionController {
  FakeSession(this.initial);

  final AuthSession initial;

  @override
  AuthSession build() => initial;

  void set(AuthSession session) => state = session;

  @override
  Future<void> logout() async => state = const AuthLoggedOut();
}

/// A push service whose token the test sets and whose new tokens it sends.
class FakePushTokenSource implements PushTokenSource {
  FakePushTokenSource([this.current]);

  String? current;
  final StreamController<String> _refreshes = StreamController<String>.broadcast();

  void refresh(String token) {
    current = token;
    _refreshes.add(token);
  }

  Future<void> close() => _refreshes.close();

  @override
  DevicePlatform get platform => DevicePlatform.android;

  @override
  Future<String?> token() async => current;

  @override
  Stream<String> get tokenRefreshes => _refreshes.stream;
}

/// The `GET me/` answer for a user called Lina with [roles].
Map<String, Object?> profileBody({
  List<String> roles = const ['student'],
  String? universityId = '20231234',
}) => <String, Object?>{
  'id': 7,
  'username': 'lina.k',
  'full_name_ar': 'لينا خوري',
  'full_name_en': 'Lina Khoury',
  'phone': '',
  'university_id': universityId,
  'roles': roles,
  'active_role': null,
  'must_change_password': false,
  'last_login': null,
};

Map<String, Object?> deviceBody(String token) => <String, Object?>{
  'id': 1,
  'platform': 'android',
  'token': token,
  'last_seen_at': '2026-12-11T09:00:00Z',
};

/// A fake backend for `me/` and `me/devices/`. [profile] answers `GET me/`; [devices]
/// answers each registration.
class ProfileBackend {
  ProfileBackend({FakeResponse? profile, this.devices}) {
    this.profile = profile ?? FakeResponse(200, profileBody());
    adapter = FakeAdapter((options) async {
      if (options.path.endsWith('me/devices/')) {
        final body = options.data is String
            ? jsonDecode(options.data as String) as Map<String, dynamic>
            : options.data as Map<String, dynamic>;
        return devices?.call(options) ?? FakeResponse(201, deviceBody(body['token'] as String));
      }
      if (options.path.endsWith('me/')) return this.profile;
      return FakeResponse(404, errorBody('not_found'));
    });
  }

  late FakeResponse profile;
  FakeResponse? Function(RequestOptions options)? devices;
  late final FakeAdapter adapter;

  List<RequestOptions> get registrations => adapter.to('me/devices/');
}

/// A container whose API client talks to [backend], whose session starts in [session] and
/// whose push service is [push].
ProviderContainer profileContainer(
  ProfileBackend backend, {
  AuthSession session = const AuthLoggedIn([Role.student]),
  PushTokenSource push = const DisabledPushTokenSource(),
}) {
  final container = ProviderContainer(overrides: profileOverrides(session: session, push: push));
  container.read(dioProvider).httpClientAdapter = backend.adapter;
  return container;
}

List<Override> profileOverrides({
  required AuthSession session,
  required PushTokenSource push,
}) => [
  authSessionProvider.overrideWith(() => FakeSession(session)),
  pushTokenSourceProvider.overrideWithValue(push),
];

/// Lets queued registrations finish.
Future<void> settle() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}
