import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';

/// The localized name of [role].
String roleName(AppLocalizations l10n, Role role) => switch (role) {
  Role.student => l10n.roleStudent,
  Role.supervisor => l10n.roleSupervisor,
  Role.technician => l10n.roleTechnician,
  Role.reception => l10n.roleReception,
  Role.management => l10n.roleManagement,
  Role.superAdmin => l10n.roleSuperAdmin,
  Role.dean => l10n.roleDean,
  Role.unknown => l10n.roleUnknown,
};
