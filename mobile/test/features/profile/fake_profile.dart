import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart';
import 'package:spu_dental/features/profile/viewmodel/profile_view_model.dart';
import 'package:spu_dental/shared/models/auth.dart';
import 'package:spu_dental/shared/models/enums.dart';

/// A logged-in user with [ar] and [en] names, for the screens that show who is logged in.
Profile profileOf({String ar = 'سارة الخطيب', String en = 'Sara Khatib', Role role = Role.student}) =>
    Profile(
      id: 1,
      username: 'sara.khatib',
      fullNameAr: ar,
      fullNameEn: en,
      phone: '',
      universityId: null,
      roles: [role],
      activeRole: null,
      mustChangePassword: false,
      lastLogin: null,
    );

/// The profile view model of [profile], or one that is still loading when it is null.
///
/// As in the app, a role is active only when the user chose one ([chosen]); a user with one
/// role never chooses.
Override profileOverride({
  Profile? profile,
  Role role = Role.student,
  Role? chosen,
  List<Role>? roles,
  Locale locale = const Locale('ar'),
}) => profileViewModelProvider.overrideWith(
  () => _FakeProfileViewModel(
    ProfileState(
      profile: profile == null ? const AsyncLoading() : AsyncData(profile),
      roles: roles ?? [role],
      activeRole: chosen,
      locale: locale,
    ),
  ),
);

class _FakeProfileViewModel extends ProfileViewModel {
  _FakeProfileViewModel(this._state);

  final ProfileState _state;

  @override
  ProfileState build() => _state;
}
