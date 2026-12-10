import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../shared/widgets/widgets.dart';
import 'placeholder_tab.dart';

/// For reception, management and the super admin: their work is in the web dashboard.
class DashboardOnlyView extends StatelessWidget {
  const DashboardOnlyView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.routerDashboardOnlyTitle)),
      body: Column(
        children: [
          Expanded(
            child: EmptyState(
              icon: Icons.desktop_windows_outlined,
              message: l10n.routerDashboardOnlyMessage,
            ),
          ),
          const SafeArea(child: LogoutTile()),
        ],
      ),
    );
  }
}
