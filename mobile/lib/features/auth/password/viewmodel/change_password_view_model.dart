import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/api/api_error.dart';
import '../../session/viewmodel/auth_providers.dart';
import '../../session/viewmodel/auth_session_controller.dart';

/// The change-password form: sending, and the error code of the last attempt. Two codes are
/// the app's own and never come from the API: [valueRequired] and [mismatch].
class ChangePasswordState {
  const ChangePasswordState({this.submitting = false, this.errorCode, this.done = false});

  final bool submitting;
  final String? errorCode;
  final bool done;

  static const valueRequired = 'value_required';
  static const mismatch = 'password_mismatch';
}

class ChangePasswordViewModel extends Notifier<ChangePasswordState> {
  @override
  ChangePasswordState build() => const ChangePasswordState();

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmation,
  }) async {
    if (state.submitting) return;
    if (currentPassword.isEmpty || newPassword.isEmpty) {
      state = const ChangePasswordState(errorCode: ChangePasswordState.valueRequired);
      return;
    }
    if (newPassword != confirmation) {
      state = const ChangePasswordState(errorCode: ChangePasswordState.mismatch);
      return;
    }
    state = const ChangePasswordState(submitting: true);
    try {
      await ref.read(authRepositoryProvider).changePassword(currentPassword, newPassword);
      state = const ChangePasswordState(done: true);
      ref.read(authSessionProvider.notifier).passwordChanged();
    } on ApiError catch (error) {
      state = ChangePasswordState(errorCode: error.code);
    }
  }
}

final changePasswordViewModelProvider =
    NotifierProvider.autoDispose<ChangePasswordViewModel, ChangePasswordState>(
      ChangePasswordViewModel.new,
    );
