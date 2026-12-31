import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../session/view/logout_dialog.dart';
import '../../session/viewmodel/auth_session_controller.dart';
import '../viewmodel/change_password_view_model.dart';

/// The first-login gate: the temporary password must be replaced before anything else.
class ChangePasswordView extends ConsumerStatefulWidget {
  const ChangePasswordView({super.key});

  @override
  ConsumerState<ChangePasswordView> createState() => _ChangePasswordViewState();
}

class _ChangePasswordViewState extends ConsumerState<ChangePasswordView> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// At once, as nothing here is worth a question, unless unsent work stays on the phone.
  Future<void> _logout() async {
    final session = ref.read(authSessionProvider.notifier);
    if (await session.hasUnsentWork()) {
      if (!mounted || !await confirmLogout(context, unsent: true)) return;
    }
    await session.logout();
  }

  String _message(AppLocalizations l10n, String code) =>
      code == ChangePasswordState.mismatch ? l10n.passwordMismatch : apiErrorMessageFor(l10n, code);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(changePasswordViewModelProvider);
    Widget field(Key key, TextEditingController controller, String label) => Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: TextField(
        key: key,
        controller: controller,
        obscureText: true,
        decoration: InputDecoration(labelText: label),
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.passwordTitle),
        actions: [TextButton(onPressed: _logout, child: Text(l10n.sessionLogout))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            Text(l10n.passwordExplanation),
            const SizedBox(height: AppSpacing.lg),
            field(const ValueKey('password.current'), _current, l10n.passwordCurrent),
            field(const ValueKey('password.new'), _new, l10n.passwordNew),
            field(const ValueKey('password.confirm'), _confirm, l10n.passwordConfirm),
            if (state.errorCode != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
                child: InfoBox(
                  key: const ValueKey('password.error'),
                  text: _message(l10n, state.errorCode!),
                  icon: Icons.error_outline,
                  tone: StatusTone.danger,
                ),
              ),
            FilledButton(
              key: const ValueKey('password.submit'),
              onPressed: state.submitting
                  ? null
                  : () => ref
                        .read(changePasswordViewModelProvider.notifier)
                        .submit(
                          currentPassword: _current.text,
                          newPassword: _new.text,
                          confirmation: _confirm.text,
                        ),
              child: Text(l10n.passwordSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
