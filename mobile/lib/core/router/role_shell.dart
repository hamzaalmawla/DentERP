import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_tokens.dart';

/// One bottom-navigation tab of a role's interface. The feature that builds the screen
/// replaces [builder] in its area's routes file and adds sub-routes under [path].
class RoleTab {
  const RoleTab({
    required this.path,
    required this.icon,
    required this.label,
    required this.builder,
    this.routes = const <RouteBase>[],
  });

  final String path;
  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final Widget Function(BuildContext context, GoRouterState state) builder;
  final List<RouteBase> routes;
}

/// The shell route of one role: one branch per tab, each keeping its own navigation stack.
StatefulShellRoute roleShellRoute(List<RoleTab> tabs) => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) => RoleShell(shell: shell, tabs: tabs),
  branches: [
    for (final tab in tabs)
      StatefulShellBranch(
        routes: [GoRoute(path: tab.path, builder: tab.builder, routes: tab.routes)],
      ),
  ],
);

/// The bottom navigation bar around the current tab. It shows on the tabs' own pages only: a
/// page opened from one has its own button at the bottom and the back button at the top.
class RoleShell extends StatelessWidget {
  const RoleShell({super.key, required this.shell, required this.tabs});

  final StatefulNavigationShell shell;
  final List<RoleTab> tabs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final shown = GoRouter.of(context).routerDelegate.currentConfiguration.last.matchedLocation;
    return Scaffold(
      body: shell,
      bottomNavigationBar: !tabs.any((tab) => tab.path == shown)
          ? null
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.divider)),
              ),
              child: NavigationBar(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: (index) =>
                    shell.goBranch(index, initialLocation: index == shell.currentIndex),
                destinations: [
                  for (final tab in tabs)
                    NavigationDestination(icon: Icon(tab.icon), label: tab.label(l10n)),
                ],
              ),
            ),
    );
  }
}

/// Short access to the strings in route builders.
extension RouterL10n on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
