import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/local_work/local_work.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/widgets.dart';
import '../viewmodel/unsent_view_model.dart';
import 'unsent_labels.dart';

/// Opens [UnsentView] over the screen of [context].
Future<void> openUnsent(BuildContext context) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => const UnsentView()));

/// "Not sent yet" (P2.2h, ST-15): each image and diagnosis on this phone that its user has not
/// submitted, how to finish it, and a button that deletes it. It is the only way out for the work
/// of a record nobody can open any more, which the logout would warn about for ever.
class UnsentView extends ConsumerWidget {
  const UnsentView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(unsentViewModelProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.unsentTitle)),
      body: switch (state) {
        AsyncValue(value: final works?) when works.isEmpty => EmptyState(
          key: const ValueKey('unsent.empty'),
          message: l10n.unsentEmpty,
          icon: Icons.cloud_done_outlined,
        ),
        AsyncValue(value: final works?) => _List(works: works),
        AsyncError() => ErrorState(
          key: const ValueKey('unsent.error'),
          message: l10n.unsentLoadFailed,
          onRetry: () => ref.read(unsentViewModelProvider.notifier).refresh().ignore(),
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.works});

  final List<KeptWork> works;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mine = [...works.where((work) => !work.namesNoUser)];
    final noUser = [...works.where((work) => work.namesNoUser)];
    return ListView(
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      children: [
        if (mine.isNotEmpty) ...[
          Text(l10n.unsentIntro),
          const SizedBox(height: AppSpacing.md),
          GroupedCard(children: [for (final work in mine) _Row(work: work)]),
        ],
        if (noUser.isNotEmpty) ...[
          SectionHeader(title: l10n.unsentNoUserTitle, subtitle: l10n.unsentNoUserNote),
          GroupedCard(children: [for (final work in noUser) _Row(work: work)]),
        ],
      ],
    );
  }
}

class _Row extends ConsumerWidget {
  const _Row({required this.work});

  final KeptWork work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final viewModel = ref.read(unsentViewModelProvider.notifier);
    final since = DateFormat.yMMMd(l10n.localeName).add_Hm().format(work.since.toLocal());

    Future<void> act(Future<bool> Function(KeptWork work) action) async {
      final messenger = ScaffoldMessenger.of(context);
      if (!await action(work)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.unsentActionFailed)));
      }
    }

    Future<void> delete() async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.unsentDeleteTitle,
        message: work.kind == KeptKind.answers
            ? l10n.unsentDeleteAnswersMessage
            : l10n.unsentDeleteImageMessage,
        confirmLabel: l10n.unsentDelete,
        destructive: true,
      );
      if (confirmed && context.mounted) await act(viewModel.delete);
    }

    Future<void> claim() async {
      final confirmed = await showConfirmDialog(
        context,
        title: l10n.unsentClaimTitle,
        message: l10n.unsentClaimMessage,
        confirmLabel: l10n.unsentClaim,
      );
      if (confirmed && context.mounted) await act(viewModel.claim);
    }

    return Padding(
      key: ValueKey('unsent.${work.key}'),
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Picture(work: work),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.unsentName(work), style: theme.titleMedium),
                    if (l10n.unsentPlace(work) case final place?) Text(place),
                    Text(l10n.unsentState(work)),
                    Text(
                      l10n.unsentSince(since),
                      style: theme.bodySmall?.copyWith(color: AppColors.outline),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.unsentHowToFinish(work)),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            overflowAlignment: OverflowBarAlignment.end,
            spacing: AppSpacing.sm,
            children: [
              if (work.namesNoUser && work.canFinish)
                TextButton.icon(
                  key: ValueKey('unsent.${work.key}.claim'),
                  onPressed: () => claim().ignore(),
                  icon: const Icon(Icons.person_outline),
                  label: Text(l10n.unsentClaim),
                ),
              TextButton.icon(
                key: ValueKey('unsent.${work.key}.delete'),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () => delete().ignore(),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.unsentDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The picture while the phone still has it, so the user knows which one it is; else an icon.
class _Picture extends ConsumerWidget {
  const _Picture({required this.work});

  static const _size = 72.0;

  final KeptWork work;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icon = LeadTile(
      icon: switch (work.kind) {
        KeptKind.photo => Icons.photo_outlined,
        KeptKind.xray => Icons.image_search_outlined,
        KeptKind.answers => Icons.assignment_outlined,
      },
    );
    if (work.preview == null) return icon;
    final bytes = ref.watch(unsentPreviewProvider(work.key)).value;
    if (bytes == null) return icon;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: Image.memory(
        bytes,
        width: _size,
        height: _size,
        // The whole photo is large; only this much of it is kept in memory.
        cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context)).round(),
        fit: BoxFit.cover,
        semanticLabel: AppLocalizations.of(context).unsentName(work),
        errorBuilder: (_, _, _) => icon,
      ),
    );
  }
}
