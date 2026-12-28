import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/to_refer_view_model.dart';

/// The approved diagnoses with plan items still to refer (SV-05), oldest approval first. A
/// row opens the diagnosis through [onOpen], which offers "Refer plan items"; the list loads
/// again when the returned future completes.
class ToReferView extends ConsumerWidget {
  const ToReferView({super.key, this.onOpen});

  final Future<void> Function(BuildContext context, int diagnosisId)? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(toReferViewModelProvider);
    final viewModel = ref.read(toReferViewModelProvider.notifier);
    final onOpen = this.onOpen;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.toReferTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('toRefer.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.toReferLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: ListView(
            padding: const EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.sm,
            ),
            children: [
              if (value.isEmpty)
                EmptyState(
                  key: const ValueKey('toRefer.empty'),
                  message: l10n.toReferEmpty,
                  icon: Icons.task_alt,
                ),
              for (final diagnosis in value)
                _DiagnosisCard(
                  diagnosis: diagnosis,
                  onTap: onOpen == null
                      ? null
                      : () async {
                          await onOpen(context, diagnosis.id);
                          await viewModel.refresh();
                        },
                ),
            ],
          ),
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _DiagnosisCard extends StatelessWidget {
  const _DiagnosisCard({required this.diagnosis, this.onTap});

  final DiagnosisToRefer diagnosis;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = diagnosis.patientName.trim();
    final approved = diagnosis.approvedAt;
    final onTap = this.onTap;
    return Card(
      key: ValueKey('toRefer.item.${diagnosis.id}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ListTile(
        leading: const Icon(Icons.swap_horiz),
        title: Text(
          name.isEmpty
              ? l10n.approvalsPatientNo(diagnosis.patientId)
              : l10n.approvalsPatient(name, diagnosis.patientFileNo.trim()),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.toReferItems(diagnosis.itemsToRefer)),
            if (approved != null)
              Text(
                l10n.toReferApprovedAt(
                  DateFormat.yMMMd(l10n.localeName)
                      .add_Hm()
                      .format(approved.toLocal()),
                ),
              ),
          ],
        ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap == null ? null : () => onTap().ignore(),
      ),
    );
  }
}
