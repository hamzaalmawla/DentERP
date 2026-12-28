import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_providers.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'chart_step.dart';
import 'complaint_step.dart';
import 'diagnosis_step.dart';
import 'draft_notices.dart';
import 'history_step.dart';
import 'indices_step.dart';
import 'review_step.dart';
import 'soft_tissue_step.dart';
import 'step_widgets.dart';
import 'wizard_labels.dart';
import 'xrays_step.dart';

/// The diagnosis wizard (ST-05, ST-06, US-11): the eight steps of form F1 for one patient,
/// under the patient's red alert banner (US-12). A returned diagnosis shows the
/// supervisor's comment. After a submission it calls [onSubmitted], or closes itself by
/// default.
class DiagnosisWizardView extends ConsumerWidget {
  const DiagnosisWizardView({
    super.key,
    required this.target,
    this.onSubmitted,
  });

  final DiagnosisTarget target;
  final void Function(BuildContext context)? onSubmitted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = diagnosisWizardViewModelProvider(target);
    final value = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final state = value.value;
    return PopScope(
      canPop: !(state?.wouldLoseAnswers ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context).ignore();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(state?.patientName ?? l10n.diagnosisTitle),
          actions: [
            if (state != null && state.canEdit)
              IconButton(
                key: const ValueKey('diagnosis.steps'),
                tooltip: l10n.diagnosisSteps,
                icon: const Icon(Icons.format_list_numbered),
                onPressed: () => _openSteps(context, state, viewModel),
              ),
          ],
        ),
        body: switch (value) {
          AsyncError(:final error) => ErrorState(
            key: const ValueKey('diagnosis.error'),
            message: error is ApiError
                ? error.localizedMessage(l10n)
                : l10n.diagnosisLoadFailed,
            onRetry: viewModel.retry,
          ),
          AsyncData(value: final state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PatientAlertBanner(alerts: state.alerts),
              if (state.replaced)
                ReplacedNotice(onRead: viewModel.dismissReplaced),
              if (state.returnComment.isNotEmpty)
                ReturnedNotice(comment: state.returnComment),
              if (state.canEdit) ...[
                _StepHeader(
                  state: state,
                  onRetry: () => viewModel.syncNow().ignore(),
                ),
                Expanded(
                  child: AbsorbPointer(
                    absorbing: state.submitting,
                    child: KeyedSubtree(
                      key: ValueKey(state.revision),
                      child: _step(state, viewModel),
                    ),
                  ),
                ),
              ] else
                Expanded(
                  child: EmptyState(
                    key: const ValueKey('diagnosis.locked'),
                    icon: Icons.lock_outline,
                    message: state.status == DiagnosisStatus.submitted
                        ? l10n.diagnosisLockedSubmitted
                        : l10n.diagnosisLocked,
                  ),
                ),
            ],
          ),
          _ => const LoadingState(),
        },
        bottomNavigationBar: state != null && state.canEdit
            ? _WizardBar(
                state: state,
                viewModel: viewModel,
                onNext: () => _next(context, ref, viewModel),
                onSubmit: () => _submit(context, viewModel),
              )
            : null,
      ),
    );
  }

  /// Each step has its own key, so it opens at its top.
  static Widget _step(
    DiagnosisWizardState state,
    DiagnosisWizardViewModel viewModel,
  ) {
    final key = ValueKey('diagnosis.step.${state.step.name}');
    return switch (state.step) {
      WizardStep.complaint => ComplaintStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
      WizardStep.history => HistoryStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
      WizardStep.chart => ChartStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
      WizardStep.softTissue => SoftTissueStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
      WizardStep.indices => IndicesStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
      WizardStep.xrays => XraysStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
      WizardStep.diagnosis => DiagnosisStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
      WizardStep.review => ReviewStep(
        key: key,
        state: state,
        viewModel: viewModel,
      ),
    };
  }

  /// The answers are kept on the phone, so leaving loses nothing. Only when the phone could
  /// not store them is the student asked first.
  Future<void> _confirmLeave(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final leave = await showConfirmDialog(
      context,
      title: l10n.diagnosisLeaveTitle,
      message: l10n.diagnosisLeaveMessage,
      confirmLabel: l10n.diagnosisLeave,
      destructive: true,
    );
    if (leave && context.mounted) Navigator.of(context).pop();
  }

  Future<void> _openSteps(
    BuildContext context,
    DiagnosisWizardState state,
    DiagnosisWizardViewModel viewModel,
  ) async {
    final step = await showModalBottomSheet<WizardStep>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _StepList(state: state),
    );
    if (step != null) viewModel.goTo(step);
  }

  /// Goes on, or says what is missing and shows it: the page may be scrolled past it.
  void _next(
    BuildContext context,
    WidgetRef ref,
    DiagnosisWizardViewModel viewModel,
  ) {
    if (viewModel.next()) return;
    final state = ref.read(diagnosisWizardViewModelProvider(target)).value;
    final problem = state
        ?.problemsOf(state.step)
        .where((p) => p.blocksNext)
        .firstOrNull;
    if (problem == null) return;
    _tell(context, AppLocalizations.of(context).diagnosisProblemText(problem));
    revealFirstProblem(context).ignore();
  }

  /// One message at a time: pressing again never queues the same one behind itself.
  static void _tell(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _submit(
    BuildContext context,
    DiagnosisWizardViewModel viewModel,
  ) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await viewModel.submit();
    if (!context.mounted) return;
    final message = switch (outcome) {
      DiagnosisSubmitted() => l10n.diagnosisSubmitted,
      DiagnosisIncomplete(:final problems) => l10n.diagnosisIncompleteText(
        problems,
      ),
      DiagnosisSubmitFailed(:final error) => error.localizedMessage(l10n),
      // The wizard shows a notice.
      DiagnosisReplaced() || DiagnosisSubmitBusy() => null,
    };
    if (message == null) return;
    _tell(context, message);
    if (outcome is DiagnosisIncomplete) {
      revealFirstProblem(context).ignore();
    }
    if (outcome is! DiagnosisSubmitted) return;
    if (onSubmitted case final onSubmitted?) {
      onSubmitted(context);
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }
}

/// "Step 2 of 8: Medical history" over a progress bar and where the answers are.
class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.state, required this.onRetry});

  final DiagnosisWizardState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final step = state.step;
    final total = WizardStep.values.length;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              l10n.diagnosisStepOf(
                step.number,
                total,
                l10n.wizardStepName(step),
              ),
              key: const ValueKey('diagnosis.stepTitle'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          ExcludeSemantics(
            child: LinearProgressIndicator(value: step.number / total),
          ),
          DraftStatusLine(state: state, onRetry: onRetry),
        ],
      ),
    );
  }
}

/// Every step, to open one directly; the ones checked with something missing are marked.
class _StepList extends StatelessWidget {
  const _StepList({required this.state});

  final DiagnosisWizardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final step in WizardStep.values)
            ListTile(
              key: ValueKey('diagnosis.steps.${step.name}'),
              selected: step == state.step,
              leading: Text('${step.number}'),
              title: Text(l10n.wizardStepName(step)),
              trailing: state.shownProblemsOf(step).isEmpty
                  ? null
                  : Icon(Icons.error_outline, color: scheme.error),
              onTap: () => Navigator.of(context).pop(step),
            ),
        ],
      ),
    );
  }
}

/// Back and Next; Submit on the last step.
class _WizardBar extends ConsumerWidget {
  const _WizardBar({
    required this.state,
    required this.viewModel,
    required this.onNext,
    required this.onSubmit,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final step = state.step;
    // With no supervisor listed there is nobody to send it to.
    final canSubmit =
        step.isLast &&
        !state.submitting &&
        (ref
                .watch(diagnosisSupervisorsProvider(state.form.diagnosisId))
                .value
                ?.isNotEmpty ??
            false);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Row(
          children: [
            if (!step.isFirst) ...[
              OutlinedButton(
                key: const ValueKey('diagnosis.back'),
                onPressed: state.submitting ? null : viewModel.back,
                child: Text(l10n.diagnosisBack),
              ),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: step.isLast
                  ? FilledButton.icon(
                      key: const ValueKey('diagnosis.submit'),
                      onPressed: canSubmit ? onSubmit : null,
                      icon: state.submitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_outlined),
                      label: Text(l10n.diagnosisSubmit),
                    )
                  : FilledButton(
                      key: const ValueKey('diagnosis.next'),
                      onPressed: onNext,
                      child: Text(l10n.diagnosisNext),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
