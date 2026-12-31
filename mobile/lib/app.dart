import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api/api_providers.dart';
import 'core/db/database_provider.dart';
import 'core/l10n/digits.dart';
import 'core/l10n/locale_controller.dart';
import 'core/local_work/local_work.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_tokens.dart';
import 'core/uploads/uploads_providers.dart';
import 'features/auth/session/model/auth_session.dart';
import 'features/auth/session/viewmodel/auth_session_controller.dart';
import 'features/notifications/viewmodel/notifications_providers.dart';
import 'features/profile/viewmodel/profile_providers.dart';
import 'features/student/diagnosis/viewmodel/diagnosis_providers.dart';
import 'l10n/app_localizations.dart';

/// What keeps a user's work on the phone: the images waiting to be sent and the diagnosis
/// drafts. Another feature that keeps some is added here, or a logout does not warn about it.
final localWorkOverride = localWorkProvider.overrideWith(
  (ref) => [ref.watch(uploadsWorkProvider), ref.watch(diagnosisDraftsWorkProvider)],
);

/// The root widget. Arabic (right-to-left) is the default language; the choice is saved
/// by the locale controller and also sent to the API as `Accept-Language`.
class SpuDentalApp extends ConsumerWidget {
  const SpuDentalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useOneKindOfDigits();
    final locale = ref.watch(appLocaleProvider);
    // Photos and X-rays left in the queue are sent once a user is logged in.
    if (ref.watch(authSessionProvider) is AuthLoggedIn) ref.watch(uploadSenderProvider);
    // The push token is registered after login and kept up to date (off until Firebase is set up).
    ref.watch(deviceRegistrationProvider);
    // Push messages are shown, refresh the badge and open their target while the app runs.
    ref.watch(notificationPushProvider);
    ref.listen<Locale>(
      appLocaleProvider,
      (_, next) => ref.read(apiLanguageProvider.notifier).select(next.languageCode),
    );
    return MaterialApp.router(
      routerConfig: ref.watch(appRouterProvider),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      builder: (_, child) => _LocalDataNotice(child: child!),
      theme: AppTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      // Since Flutter 3.47 the Material, Cupertino and widgets texts come from material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
    );
  }
}

/// Says at the top of every screen, once, that the unsent work on this phone cannot be read.
class _LocalDataNotice extends ConsumerWidget {
  const _LocalDataNotice({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problem = ref.watch(localDataProblemProvider);
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        if (problem != null)
          Material(
            child: SafeArea(
              bottom: false,
              child: MaterialBanner(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                key: const ValueKey('app.localDataProblem'),
                leading: const Icon(Icons.warning_amber_outlined),
                content: Text(switch (problem) {
                  LocalDataProblem.lost => l10n.dbLost,
                  LocalDataProblem.unavailable => l10n.dbUnavailable,
                  LocalDataProblem.temporary => l10n.dbTemporary,
                  LocalDataProblem.empty => l10n.dbEmpty,
                  LocalDataProblem.full => l10n.uploadsNotKept,
                }),
                actions: [
                  TextButton(
                    onPressed: ref.read(localDataProblemProvider.notifier).dismiss,
                    child: Text(l10n.dbUnderstood),
                  ),
                ],
              ),
            ),
          ),
        // Always at the same place, so the screens keep their state.
        Expanded(
          key: const ValueKey('app.screens'),
          child: MediaQuery.removePadding(
            context: context,
            removeTop: problem != null,
            child: child,
          ),
        ),
      ],
    );
  }
}
