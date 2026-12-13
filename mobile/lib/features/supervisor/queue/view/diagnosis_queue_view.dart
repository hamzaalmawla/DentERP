import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/diagnosis_queue.dart';
import '../viewmodel/diagnosis_queue_view_model.dart';
import 'assign_student_view.dart';

/// The diagnosis queue (SV-03, US-10): the patients waiting in my diagnosis clinics,
/// oldest first, filtered by clinic. "Assign" opens the clinic's eligible students; after
/// a confirmation the patient is given to the chosen one and the queue loads again.
class DiagnosisQueueView extends ConsumerWidget {
  const DiagnosisQueueView({super.key, this.onChooseStudent});

  /// Opens the student list of clinic `clinicId` and returns the chosen student, or null.
  /// By default [AssignStudentView] is pushed on this navigator.
  final Future<SeatableStudent?> Function(BuildContext context, int clinicId)?
  onChooseStudent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(diagnosisQueueViewModelProvider);
    final viewModel = ref.read(diagnosisQueueViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.diagnosisQueueTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('diagnosisQueue.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.diagnosisQueueLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncValue(:final value?) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: _QueueList(
            queue: value,
            onClinic: viewModel.selectClinic,
            onAssign: (entry) => _assign(context, entry, viewModel).ignore(),
          ),
        ),
        _ => const LoadingState(),
      },
    );
  }

  Future<void> _assign(
    BuildContext context,
    QueueEntry entry,
    DiagnosisQueueViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final student = await (onChooseStudent ?? _pushStudents)(
      context,
      entry.clinicId,
    );
    if (student == null || !context.mounted) return;
    final patient = entry.patient.fullName;
    final name = studentName(l10n, student);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.diagnosisQueueConfirmTitle,
      message: l10n.diagnosisQueueConfirmMessage(patient, name),
      confirmLabel: l10n.diagnosisQueueAssign,
    );
    if (!confirmed) return;
    final error = await viewModel.assign(entry.id, student.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error == null
              ? l10n.diagnosisQueueAssigned(patient, name)
              : error.localizedMessage(l10n),
        ),
      ),
    );
  }

  static Future<SeatableStudent?> _pushStudents(
    BuildContext context,
    int clinicId,
  ) => Navigator.of(context).push<SeatableStudent>(
    MaterialPageRoute(builder: (_) => AssignStudentView(clinicId: clinicId)),
  );
}

class _QueueList extends StatelessWidget {
  const _QueueList({
    required this.queue,
    required this.onClinic,
    required this.onAssign,
  });

  final DiagnosisQueue queue;
  final ValueChanged<int?> onClinic;
  final ValueChanged<QueueEntry> onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (queue.entries.isEmpty) {
      return ListView(
        children: [
          EmptyState(
            key: const ValueKey('diagnosisQueue.empty'),
            message: l10n.diagnosisQueueEmpty,
            icon: Icons.event_seat_outlined,
          ),
        ],
      );
    }
    final visible = queue.visible;
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              ChoiceChip(
                key: const ValueKey('diagnosisQueue.clinic.all'),
                label: Text(l10n.diagnosisQueueAllClinics),
                selected: queue.clinicId == null,
                onSelected: (_) => onClinic(null),
              ),
              for (final clinic in queue.clinics)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.xs,
                  ),
                  child: ChoiceChip(
                    key: ValueKey('diagnosisQueue.clinic.${clinic.id}'),
                    label: Text(
                      l10n.diagnosisQueueClinicChip(
                        clinic.label,
                        clinic.waiting,
                      ),
                    ),
                    selected: queue.clinicId == clinic.id,
                    onSelected: (_) => onClinic(clinic.id),
                  ),
                ),
            ],
          ),
        ),
        if (visible.isEmpty)
          EmptyState(
            key: const ValueKey('diagnosisQueue.filteredEmpty'),
            message: l10n.diagnosisQueueFilteredEmpty,
            icon: Icons.filter_alt_off_outlined,
          )
        else
          for (final entry in visible)
            _EntryCard(
              entry: entry,
              clinic: queue.clinicOf(entry),
              busy: queue.assigningId != null,
              assigning: queue.assigningId == entry.id,
              onAssign: () => onAssign(entry),
            ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.clinic,
    required this.busy,
    required this.assigning,
    required this.onAssign,
  });

  final QueueEntry entry;
  final WaitingClinic? clinic;

  /// An assignment runs now (this one or another): the buttons wait.
  final bool busy;

  /// This entry is the one being assigned.
  final bool assigning;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final patient = entry.patient;
    return Card(
      key: ValueKey('diagnosisQueue.entry.${entry.id}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient.fullName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(l10n.diagnosisQueueFileNo(patient.fileNo)),
                  Text(
                    clinic?.label ??
                        l10n.diagnosisQueueClinicNo(entry.clinicId),
                  ),
                  Text(
                    l10n.diagnosisQueueSentAt(
                      DateFormat.yMMMd(l10n.localeName)
                          .add_Hm()
                          .format(entry.sentAt.toLocal()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (assigning)
              const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              FilledButton.tonal(
                key: ValueKey('diagnosisQueue.assign.${entry.id}'),
                onPressed: busy ? null : onAssign,
                child: Text(l10n.diagnosisQueueAssign),
              ),
          ],
        ),
      ),
    );
  }
}
