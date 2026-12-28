import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/locale_controller.dart';
import '../../../core/router/active_role.dart';
import '../../../shared/models/auth.dart';
import '../../../shared/models/enums.dart';
import '../../auth/session/model/auth_session.dart';
import '../../auth/session/viewmodel/auth_session_controller.dart';
import 'profile_providers.dart';

/// What the profile screen shows.
class ProfileState {
  const ProfileState({
    required this.profile,
    required this.roles,
    required this.activeRole,
    required this.locale,
  });

  /// The account from `GET me/`: loading, loaded or failed.
  final AsyncValue<Profile> profile;

  /// Every role of the user (also the dashboard-only ones), from the session.
  final List<Role> roles;

  /// The interface the user chose; null for a user with one app role, who never chooses.
  final Role? activeRole;

  final Locale locale;

  /// A user with several app roles can switch interface.
  bool get canSwitchRole => appRolesOf(roles).length > 1;

  /// The role the user works in: the chosen one, or their only app role.
  Role? get currentRole {
    final appRoles = appRolesOf(roles);
    if (appRoles.contains(activeRole)) return activeRole;
    return appRoles.length == 1 ? appRoles.single : null;
  }

  /// The user's name in the app's language, or the username when that name is empty.
  String? get displayName {
    final value = profile.value;
    if (value == null) return null;
    final name = (locale.languageCode == 'en' ? value.fullNameEn : value.fullNameAr).trim();
    final other = (locale.languageCode == 'en' ? value.fullNameAr : value.fullNameEn).trim();
    if (name.isNotEmpty) return name;
    return other.isNotEmpty ? other : value.username;
  }
}

/// The profile screen of every app role (ST-15): name and roles, switch role, language,
/// log out.
class ProfileViewModel extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    final session = ref.watch(authSessionProvider);
    return ProfileState(
      profile: ref.watch(myProfileProvider),
      roles: session is AuthLoggedIn ? session.roles : const <Role>[],
      activeRole: ref.watch(activeAppRoleProvider),
      locale: ref.watch(appLocaleProvider),
    );
  }

  /// Loads the profile again after a failure.
  void retry() => ref.invalidate(myProfileProvider);

  /// Switches the app language at once; the API language follows.
  Future<void> setLanguage(Locale locale) =>
      ref.read(localeControllerProvider.notifier).setLocale(locale);

  /// Whether a logout leaves unsent work on this phone.
  Future<bool> hasUnsentWork() => ref.read(authSessionProvider.notifier).hasUnsentWork();

  Future<void> logout() => ref.read(authSessionProvider.notifier).logout();
}

/// Dropped with the screen: kept longer, it would hold the profile of a user who logged out
/// and show it to the next user of the phone.
final profileViewModelProvider = NotifierProvider.autoDispose<ProfileViewModel, ProfileState>(
  ProfileViewModel.new,
);
