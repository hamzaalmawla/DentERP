import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../../profile/view/home_actions.dart';
import '../../../profile/view/signed_in_title.dart';
import '../model/student_home.dart';
import '../viewmodel/student_home_view_model.dart';
import 'today_panel.dart';
import 'work_item_views.dart';

/// The student's first page (ST-02): today's chair in the header, then what the student has
/// to do and what waits for the supervisor. Each row opens its screen through the callbacks
/// the router passes; a row without a callback is not tappable. It loads again each time
/// the student comes back to it, so an item they have just sent is no longer theirs to do.
class StudentHomeView extends ConsumerWidget {
  const StudentHomeView({
    super.key,
    this.onOpenDiagnosis,
    this.onOpenCase,
    this.onOpenSchedule,
    this.onOpenNotifications,
    this.onOpenProfile,
  });

  /// Opens one of my diagnoses (to fix a returned one, or to read it).
  final void Function(int diagnosisId)? onOpenDiagnosis;

  /// Opens a case with its steps.
  final void Function(int caseId)? onOpenCase;

  /// Opens My schedule.
  final VoidCallback? onOpenSchedule;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(studentHomeViewModelProvider);
    final viewModel = ref.read(studentHomeViewModelProvider.notifier);
    return _OnShownAgain(
      onShownAgain: () => viewModel.refresh().ignore(),
      child: Scaffold(
        appBar: mainAppBar(
          toolbarHeight: SignedInTitle.toolbarHeight,
          title: SignedInTitle(title: l10n.studentHomeTitle),
          actions: [
            HomeActions(onOpenNotifications: onOpenNotifications, onOpenProfile: onOpenProfile),
          ],
        ),
        body: switch (state) {
          AsyncError(:final error) => ErrorState(
            key: const ValueKey('studentHome.error'),
            message: error is ApiError ? error.localizedMessage(l10n) : l10n.studentHomeLoadFailed,
            onRetry: () => viewModel.refresh().ignore(),
          ),
          AsyncValue(:final value?) => RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: ListView(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
              children: [
                TodayPanel(sessions: value.today, onOpenSchedule: onOpenSchedule),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (value.returned.isEmpty)
                        const _NothingToDo()
                      else
                        ..._section('returned', l10n.studentHomeReturned, value.returned),
                      if (value.waiting.isNotEmpty)
                        ..._section('waiting', l10n.studentHomeWaiting, value.waiting),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _ => const LoadingState(),
        },
      ),
    );
  }

  List<Widget> _section(String name, String title, List<HomeWorkItem> items) => [
    Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
      child: SectionHeader(key: ValueKey('studentHome.$name'), title: title),
    ),
    for (final item in items)
      WorkItemRow(
        key: ValueKey('studentHome.$name.${item.kind.name}.${item.id}'),
        item: item,
        returned: name == 'returned',
        onTap: _open(item),
      ),
  ];

  /// What tapping [item] opens, or null when it cannot open here.
  VoidCallback? _open(HomeWorkItem item) => switch (item.kind) {
    HomeWorkKind.diagnosis => onOpenDiagnosis == null ? null : () => onOpenDiagnosis!(item.id),
    HomeWorkKind.step =>
      onOpenCase == null || item.caseId == null ? null : () => onOpenCase!(item.caseId!),
  };
}

/// Calls [onShownAgain] each time [child] goes from hidden to shown, not on its first
/// showing. The shell keeps every tab alive and turns [TickerMode] off for the hidden ones;
/// the Navigator does the same for a page covered by another.
class _OnShownAgain extends StatefulWidget {
  const _OnShownAgain({required this.onShownAgain, required this.child});

  final VoidCallback onShownAgain;
  final Widget child;

  @override
  State<_OnShownAgain> createState() => _OnShownAgainState();
}

class _OnShownAgainState extends State<_OnShownAgain> {
  bool? _shown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shown = TickerMode.valuesOf(context).enabled;
    if (shown && _shown == false) {
      // After the frame: a provider must not change while widgets are being built.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onShownAgain();
      });
    }
    _shown = shown;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Said in place of an empty list, so a student knows the page has loaded.
class _NothingToDo extends StatelessWidget {
  const _NothingToDo();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      key: const ValueKey('studentHome.empty'),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl + AppSpacing.sm,
      ),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.successTint,
            foregroundColor: AppColors.onSuccessTint,
            child: Icon(Icons.check, size: 28),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.studentHomeEmpty, textAlign: TextAlign.center, style: text.titleLarge),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.studentHomeEmptyHint,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AppColors.outline),
          ),
        ],
      ),
    );
  }
}
