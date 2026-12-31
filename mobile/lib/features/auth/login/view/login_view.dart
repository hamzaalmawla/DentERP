import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error_messages.dart';
import '../../../../core/l10n/language_names.dart';
import '../../../../core/l10n/locale_controller.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/book_pages_border.dart';
import '../../../../l10n/app_localizations.dart';
import '../../session/viewmodel/auth_providers.dart';
import '../model/login_state.dart';
import '../viewmodel/login_view_model.dart';

/// Username and password, the error of the last attempt, and the lockout countdown.
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _username.addListener(_refresh);
    _password.addListener(_refresh);
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() =>
      ref.read(loginViewModelProvider.notifier).submit(_username.text, _password.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(loginViewModelProvider);
    final viewModel = ref.read(loginViewModelProvider.notifier);
    final locked = state.remaining(ref.read(clockProvider)()) != null;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: _LoginHeader.height,
        titleSpacing: 0,
        title: const _LoginHeader(),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          children: [
            Text(l10n.loginTitle, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              key: const ValueKey('login.username'),
              controller: _username,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.loginUsername),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              key: const ValueKey('login.password'),
              controller: _password,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.loginPassword,
                suffixIcon: IconButton(
                  tooltip: _obscure ? l10n.loginShowPassword : l10n.loginHidePassword,
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (locked)
              _LockoutNotice(state: state)
            else if (state.errorCode != null)
              Text(
                apiErrorMessageFor(l10n, state.errorCode!),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const ValueKey('login.submit'),
              onPressed: viewModel.canSubmit(_username.text, _password.text) && !locked
                  ? _submit
                  : null,
              child: state.submitting
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.loginSubmit),
            ),
          ],
        ),
      ),
    );
  }
}

/// The seal of the faculty and its name, with the language button in the corner.
class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  static const double _seal = 112;
  static const double height = 232;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(bottom: BookPagesBorder.depth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/images/spu-seal.webp',
                    width: _seal,
                    height: _seal,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.loginFaculty,
                    style: text.headlineSmall?.copyWith(color: AppColors.onPrimary),
                  ),
                  Text(
                    l10n.loginUniversity,
                    style: text.bodyMedium?.copyWith(color: AppColors.onPrimary),
                  ),
                ],
              ),
            ),
          ),
          const PositionedDirectional(
            top: AppSpacing.xs,
            end: AppSpacing.xs,
            child: _LanguageButton(),
          ),
        ],
      ),
    );
  }
}

/// The lockout message with the minutes left, updated every few seconds; the form opens
/// again when the time is up.
class _LockoutNotice extends ConsumerStatefulWidget {
  const _LockoutNotice({required this.state});

  final LoginState state;

  @override
  ConsumerState<_LockoutNotice> createState() => _LockoutNoticeState();
}

class _LockoutNoticeState extends ConsumerState<_LockoutNotice> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      // Rebuild the parent too, so the button turns on when the lock ends.
      context.findAncestorStateOfType<_LoginViewState>()?._refresh();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remaining = widget.state.remaining(ref.read(clockProvider)());
    if (remaining == null) return const SizedBox.shrink();
    final minutes = (remaining.inSeconds / 60).ceil();
    final until = TimeOfDay.fromDateTime(widget.state.lockedUntil!).format(context);
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const ValueKey('login.locked'),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.lock_clock, color: scheme.onErrorContainer),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.loginLocked(minutes, until),
              style: TextStyle(color: scheme.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Switches between Arabic and English.
class _LanguageButton extends ConsumerWidget {
  const _LanguageButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final other = ref.watch(appLocaleProvider).languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: AppColors.onPrimary),
      onPressed: () => ref.read(localeControllerProvider.notifier).setLocale(other),
      icon: const Icon(Icons.language),
      label: Text(languageName(l10n, other)),
    );
  }
}
