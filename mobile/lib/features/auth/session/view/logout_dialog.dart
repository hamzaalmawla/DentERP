import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../unsent/view/unsent_view.dart';

/// Asks before a logout; `true` when the user goes on. With [unsent] work on the phone it
/// says that it is kept for them (ST-15), and a button shows it, to finish or delete it (P2.2h).
Future<bool> confirmLogout(BuildContext context, {required bool unsent}) {
  final l10n = AppLocalizations.of(context);
  return showConfirmDialog(
    context,
    title: unsent ? l10n.sessionLogoutUnsentTitle : l10n.sessionLogout,
    message: unsent ? l10n.sessionLogoutUnsentMessage : l10n.sessionLogoutConfirm,
    confirmLabel: l10n.sessionLogout,
    otherLabel: unsent ? l10n.sessionLogoutUnsentShow : null,
    onOther: () => openUnsent(context).ignore(),
  );
}
