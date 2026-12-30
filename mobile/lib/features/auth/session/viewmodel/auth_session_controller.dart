import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_providers.dart';
import '../../../../core/db/database_provider.dart';
import '../../../../core/local_work/local_work.dart';
import '../../../../shared/models/enums.dart';
import '../model/auth_repository.dart';
import '../model/auth_session.dart';
import 'auth_providers.dart';

/// The login state of the whole app. It starts by reading the saved session: a user stays
/// logged in until they log out or the refresh token (30 days, rotated on each use) is
/// refused, which the API client reports through `authSessionEventsProvider`.
///
/// The app opens on what the server said last time, without waiting for it, and the answer of
/// `me/` corrects the session when it arrives. Nothing is protected by the saved roles: they
/// only pick the screens, and the server checks every request.
///
/// It also decides when the work kept on the phone ([LocalWork]) goes on and is cleaned up:
/// after every login, and after every logout, forced or not. Unsent work always stays.
class AuthSessionController extends Notifier<AuthSession> {
  Future<void>? _restoring;

  /// Completes when the saved session has been read and checked with the server.
  Future<void> get ready => _restoring ?? Future<void>.value();

  @override
  AuthSession build() {
    final subscription = ref
        .watch(authSessionEventsProvider)
        .loggedOut
        .listen((_) => _signOutLocally());
    ref.onDispose(subscription.cancel);
    listenSelf((previous, next) {
      if (next is AuthLoggedIn && previous is! AuthLoggedIn) {
        _eachWork((work) => work.resume());
      } else if (next is AuthLoggedOut && previous is! AuthLoggedOut) {
        _eachWork((work) => work.deleteFinished());
      }
    });
    _restoring = Future<void>(_restore);
    return const AuthRestoring();
  }

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<void> _restore() async {
    final repository = _repository;
    if (!await repository.hasSession()) {
      _settle(const AuthLoggedOut());
      return;
    }
    final saved = await repository.savedSession();
    final canOpen = _known(saved.roles).isNotEmpty;
    if (canOpen) _settle(_sessionOf(saved));
    if (!ref.mounted) return;
    final shown = state;
    if (shown is AuthLoggedOut) return; // A refused token ended the session meanwhile.

    SessionInfo? info;
    try {
      info = await repository.loadProfile();
    } on ApiError catch (error) {
      if (error.code == 'password_change_required') {
        info = SessionInfo(roles: saved.roles, mustChangePassword: true);
      } else if (_offline.contains(error.code) && canOpen) {
        return; // No network: the app stays open; the API refreshes the token later.
      }
    }
    // The answer is about the session that was shown. When the user logged out or changed the
    // password meanwhile, or another one logged in, it is neither shown nor saved.
    if (!ref.mounted || !identical(state, shown)) return;
    final checked = info == null ? const AuthLoggedOut() : _sessionOf(info);
    if (!_same(shown, checked)) state = checked;
    if (info != null) await repository.saveSession(info);
  }

  /// Whether the two show the same screens, so that the open one is left alone.
  static bool _same(AuthSession a, AuthSession b) => switch ((a, b)) {
    (AuthLoggedIn(roles: final x), AuthLoggedIn(roles: final y)) => listEquals(x, y),
    (AuthPasswordChangeRequired(roles: final x), AuthPasswordChangeRequired(roles: final y)) =>
      listEquals(x, y),
    _ => false,
  };

  /// Sets the restored state, unless the provider is gone or the user acted meanwhile.
  void _settle(AuthSession session) {
    if (ref.mounted && state is AuthRestoring) state = session;
  }

  static const _offline = {ApiError.networkError, ApiError.timeout, ApiError.serverError};

  /// Called by the login screen after a successful login.
  void loggedIn(SessionInfo info) {
    _apply(info);
    ref.read(localDataProblemProvider.notifier).checkAfterLogin().ignore();
  }

  /// Called by the change-password screen after the server accepted the new password.
  void passwordChanged() {
    final current = state;
    if (current is AuthPasswordChangeRequired) state = AuthLoggedIn(current.roles);
  }

  /// Whether the user has work on this phone that is not submitted yet. A logout keeps it
  /// for them, and the screen says so before.
  Future<bool> hasUnsentWork() async {
    final works = ref.read(localWorkProvider);
    if (works.isEmpty) return false;
    final userId = await ref.read(loggedInUserProvider)();
    if (userId == null) return false;
    for (final work in works) {
      try {
        if (await work.hasUnsent(userId)) return true;
      } on Object {
        // The phone cannot read it. It is not deleted either, so logging out is safe.
      }
    }
    return false;
  }

  /// Nothing waits for it, and a failure stops neither the login nor the logout: the next
  /// one tries again.
  void _eachWork(Future<void> Function(LocalWork work) run) {
    for (final work in ref.read(localWorkProvider)) {
      run(work).ignore();
    }
  }

  /// Logs out on the server (when it can) and on the phone.
  Future<void> logout() async {
    await _repository.logout();
    _signOutLocally();
  }

  void _signOutLocally() {
    if (!ref.mounted) return;
    ref.read(apiActiveRoleProvider.notifier).select(null);
    state = const AuthLoggedOut();
  }

  void _apply(SessionInfo info) => state = _sessionOf(info);

  static AuthSession _sessionOf(SessionInfo info) {
    final roles = _known(info.roles);
    return info.mustChangePassword ? AuthPasswordChangeRequired(roles) : AuthLoggedIn(roles);
  }

  static List<Role> _known(List<Role> roles) =>
      List.unmodifiable(roles.where((role) => role != Role.unknown));
}

final authSessionProvider = NotifierProvider<AuthSessionController, AuthSession>(
  AuthSessionController.new,
);
