import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/role_shell.dart';
import '../../student_routes.dart';
import 'work_card_detail_view.dart';
import 'work_cards_list_view.dart';

/// The Work cards tab's screen and sub-routes, for `StudentRoutes.tabs`: the tab's builder
/// is [tab] and its routes are [routes] (`/student/work-cards/<id>`).
abstract final class WorkCardsRoutes {
  /// The Work card screen of card [id].
  static String detail(int id) => '${StudentRoutes.workCards}/$id';

  /// The tab's screen.
  static Widget tab(BuildContext context, GoRouterState state) => const WorkCardsListView();

  /// The Work card screen under the tab.
  static final routes = <RouteBase>[
    GoRoute(
      path: ':cardId',
      builder: (context, state) =>
          WorkCardDetailView(cardId: int.tryParse(state.pathParameters['cardId'] ?? '') ?? 0),
    ),
  ];

  /// The Work cards tab, ready to replace its placeholder in `StudentRoutes.tabs`.
  static final roleTab = RoleTab(
    path: StudentRoutes.workCards,
    icon: Icons.assignment_outlined,
    label: (l) => l.navWorkCards,
    builder: tab,
    routes: routes,
  );
}
