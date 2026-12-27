import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/cases_to_complete_view_model.dart';

/// The cases to confirm (SV-08), the one waiting longest first. A row opens the case at its
/// last step through [onOpen], which offers "Confirm case complete"; the list loads again when
/// the returned future completes.
class CasesToCompleteView extends ConsumerWidget {
  const CasesToCompleteView({super.key, this.onOpen});

  final Future<void> Function(BuildContext context, int caseId, int stepId)?
  onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(casesToCompleteViewModelProvider);
    final viewModel = ref.read(casesToCompleteViewModelProvider.notifier);
    final onOpen = this.onOpen;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.casesToCompleteTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('casesToComplete.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.casesToCompleteLoadFailed,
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
                  key: const ValueKey('casesToComplete.empty'),
                  message: l10n.casesToCompleteEmpty,
                  icon: Icons.task_alt,
                ),
              for (final item in value)
                _CaseCard(
                  item: item,
                  onTap: onOpen == null
                      ? null
                      : () async {
                          await onOpen(context, item.id, item.lastStepId);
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

class _CaseCard extends StatelessWidget {
  const _CaseCard({required this.item, this.onTap});

  final CaseToComplete item;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final patient = item.patientName.trim();
    final student = _studentName(l10n.localeName);
    final approved = item.approvedAt;
    final onTap = this.onTap;
    return Card(
      key: ValueKey('casesToComplete.item.${item.id}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: ListTile(
        leading: const Icon(Icons.task_alt),
        title: Text(
          patient.isEmpty
              ? l10n.approvalsPatientNo(item.patientId)
              : l10n.approvalsPatient(patient, item.patientFileNo.trim()),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.tooth case final tooth?) Text(l10n.stepReviewTooth(tooth)),
            if (student.isNotEmpty) Text(l10n.approvalsStudent(student)),
            if (approved != null)
              Text(
                l10n.casesToCompleteApprovedAt(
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

  /// The student's name in the app's language, or the other one when it is empty.
  String _studentName(String localeName) {
    final (name, other) = localeName == 'ar'
        ? (item.studentNameAr, item.studentNameEn)
        : (item.studentNameEn, item.studentNameAr);
    return (name.trim().isEmpty ? other : name).trim();
  }
}
