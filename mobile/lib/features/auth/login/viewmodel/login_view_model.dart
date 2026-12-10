import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../session/viewmodel/auth_providers.dart';
import '../../session/viewmodel/auth_session_controller.dart';
import '../model/login_state.dart';

/// Sends the login form. On success the app session moves on (to the change-password
/// screen when the password is temporary); on failure the state holds the error code or
/// the lockout end.
class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginState();

  /// True when the button may send: both fields filled and not sending.
  bool canSubmit(String username, String password) =>
      !state.submitting && username.trim().isNotEmpty && password.isNotEmpty;

  Future<void> submit(String username, String password) async {
    if (!canSubmit(username, password)) return;
    state = LoginState(submitting: true, lockedUntil: state.lockedUntil);
    try {
      final info = await ref.read(authRepositoryProvider).login(username, password);
      state = const LoginState();
      ref.read(authSessionProvider.notifier).loggedIn(info);
    } on ApiError catch (error) {
      if (error.code == 'account_locked') {
        state = LoginState(errorCode: error.code, lockedUntil: _lockedUntil(error));
      } else {
        state = LoginState(errorCode: error.code);
      }
    }
  }

  /// `details.locked_until` of an `account_locked` error, in local time.
  DateTime? _lockedUntil(ApiError error) {
    final value = error.details['locked_until'];
    return value is String ? DateTime.tryParse(value)?.toLocal() : null;
  }
}

final loginViewModelProvider = NotifierProvider.autoDispose<LoginViewModel, LoginState>(
  LoginViewModel.new,
);
