import 'dart:async';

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
/// It also decides when the work kept on the phone ([LocalWork]) goes on and is cleaned up:
/// after every login, and after every logout, forced or not. Unsent work always stays.
class AuthSessionController extends Notifier<AuthSession> {
  Future<void>? _restoring;

  /// Completes when the saved session has been read.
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
    try {
      final info = await repository.loadProfile();
      _settle(_sessionOf(info));
    } on ApiError catch (error) {
      final saved = _known(await repository.savedRoles());
      if (error.code == 'password_change_required') {
        _settle(AuthPasswordChangeRequired(saved));
      } else if (_offline.contains(error.code) && saved.isNotEmpty) {
        // No network: open on the saved roles; the API refreshes the token later.
        _settle(AuthLoggedIn(saved));
      } else {
        _settle(const AuthLoggedOut());
      }
    }
  }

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
