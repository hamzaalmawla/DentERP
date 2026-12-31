import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/role_shell.dart';
import '../../student_routes.dart';
import 'work_card_detail_view.dart';
import 'work_cards_list_view.dart';

/// Opens case `caseId` from the Work card screen of card `cardId`.
typedef OpenCaseOfCard = void Function(BuildContext context, int cardId, int caseId);

/// The Work cards tab's screen and sub-routes: `StudentRoutes.tabs` adds [roleTab], which
/// shows [tab] and has the Work card screen (`/student/work-cards/<id>`) under it.
abstract final class WorkCardsRoutes {
  /// The Work card screen of card [id].
  static String detail(int id) => '${StudentRoutes.workCards}/$id';

  /// The tab's screen.
  static Widget tab(BuildContext context, GoRouterState state) => const WorkCardsListView();

  /// The Work card screen under the tab, without a way to open a case.
  static final routes = <RouteBase>[_detailRoute(null)];

  static GoRoute _detailRoute(OpenCaseOfCard? onOpenCase) => GoRoute(
    path: ':cardId',
    builder: (_, state) {
      final cardId = int.tryParse(state.pathParameters['cardId'] ?? '') ?? 0;
      return WorkCardDetailView(
        cardId: cardId,
        onOpenCase: onOpenCase == null
            ? null
            : (context, caseId) => onOpenCase(context, cardId, caseId),
      );
    },
  );

  /// The Work cards tab for `StudentRoutes.tabs`. The cases are another feature, so the
  /// routes give [onOpenCase] and the case's own route in [before], which is matched before
  /// `:cardId`.
  static RoleTab roleTab({required OpenCaseOfCard onOpenCase, List<RouteBase> before = const []}) =>
      RoleTab(
        path: StudentRoutes.workCards,
        icon: Icons.assignment_outlined,
        label: (l) => l.navWorkCards,
        builder: (_, _) => WorkCardsListView(onOpenCase: onOpenCase),
        routes: [...before, _detailRoute(onOpenCase)],
      );
}
