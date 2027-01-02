import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/wizard_step.dart';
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

/// The diagnosis (ST-05, ST-06, US-11): form F1 of one patient as a checklist of seven
/// parts, each on its own page, under the patient's red alert banner (US-12). A returned diagnosis shows the
/// supervisor's comment. After a submission it calls [onSubmitted], or closes itself by
/// default.
class DiagnosisWizardView extends ConsumerWidget {
  const DiagnosisWizardView({super.key, required this.target, this.onSubmitted});

  final DiagnosisTarget target;
  final void Function(BuildContext context)? onSubmitted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = diagnosisWizardViewModelProvider(target);
    final value = ref.watch(provider);
    // The 3D starts loading now, so that it is ready when the student reaches the teeth.
    ref.listen(toothModelProvider, (_, _) {});
    final viewModel = ref.read(provider.notifier);
    final state = value.value;
    // A part of the form is open over the checklist.
    final inPart = state != null && state.canEdit && !state.step.isChecklist;
    // The keyboard takes half of a small phone: only what matters stays.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope(
      canPop: !inPart && !(state?.wouldLoseAnswers ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        inPart ? viewModel.back() : _confirmLeave(context).ignore();
      },
      child: Scaffold(
        appBar: inPart
            ? AppBar(
                leading: IconButton(
                  key: const ValueKey('diagnosis.back'),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const BackButtonIcon(),
                  onPressed: state.submitting ? null : viewModel.back,
                ),
                title: AppBarTitle(
                  title: l10n.wizardStepName(state.step),
                  subtitle: state.patientName,
                ),
              )
            : mainAppBar(
                title: state == null
                    ? Text(l10n.diagnosisTitle)
                    : AppBarTitle(title: state.patientName, subtitle: l10n.diagnosisTitle),
              ),
        body: switch (value) {
          AsyncError(:final error) => ErrorState(
            key: const ValueKey('diagnosis.error'),
            message: error is ApiError ? error.localizedMessage(l10n) : l10n.diagnosisLoadFailed,
            onRetry: viewModel.retry,
          ),
          AsyncData(value: final state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PatientAlertBanner(alerts: state.alerts),
              if (state.replaced) ReplacedNotice(onRead: viewModel.dismissReplaced),
              if (state.returnComment.isNotEmpty && !typing)
                ReturnedNotice(comment: state.returnComment),
              if (state.canEdit) ...[
                if (inPart && !typing) _PartBar(step: state.step),
                Container(
                  // Room for the line, so the page does not jump when it appears.
                  constraints: BoxConstraints(minHeight: inPart ? AppSpacing.lg : 0),
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md),
                  child: DraftStatusLine(state: state, onRetry: () => viewModel.syncNow().ignore()),
                ),
                Expanded(
                  child: AbsorbPointer(
                    absorbing: state.submitting,
                    child: KeyedSubtree(
                      key: ValueKey(state.revision),
                      child: _step(
                        state,
                        viewModel,
                        onNext: () => _next(context, ref, viewModel),
                        onSubmit: () => _submit(context, viewModel).ignore(),
                      ),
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
      ),
    );
  }

  /// Each step has its own key, so it opens at its top.
  static Widget _step(
    DiagnosisWizardState state,
    DiagnosisWizardViewModel viewModel, {
    required VoidCallback onNext,
    required VoidCallback onSubmit,
  }) {
    final key = ValueKey('diagnosis.step.${state.step.name}');
    return switch (state.step) {
      WizardStep.complaint => ComplaintStep(
        key: key,
        state: state,
        viewModel: viewModel,
        onNext: onNext,
      ),
      WizardStep.history => HistoryStep(
        key: key,
        state: state,
        viewModel: viewModel,
        onNext: onNext,
      ),
      WizardStep.chart => ChartStep(key: key, state: state, viewModel: viewModel, onNext: onNext),
      WizardStep.softTissue => SoftTissueStep(
        key: key,
        state: state,
        viewModel: viewModel,
        onNext: onNext,
      ),
      WizardStep.indices => IndicesStep(
        key: key,
        state: state,
        viewModel: viewModel,
        onNext: onNext,
      ),
      WizardStep.xrays => XraysStep(key: key, state: state, viewModel: viewModel, onNext: onNext),
      WizardStep.diagnosis => DiagnosisStep(
        key: key,
        state: state,
        viewModel: viewModel,
        onNext: onNext,
      ),
      WizardStep.review => ReviewStep(
        key: key,
        state: state,
        viewModel: viewModel,
        onSubmit: onSubmit,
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

  /// Goes on, or says what is missing and shows it: the page may be scrolled past it.
  void _next(BuildContext context, WidgetRef ref, DiagnosisWizardViewModel viewModel) {
    if (viewModel.next()) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      return;
    }
    final state = ref.read(diagnosisWizardViewModelProvider(target)).value;
    final problem = state?.problemsOf(state.step).where((p) => p.blocksNext).firstOrNull;
    if (problem == null) return;
    _tell(context, AppLocalizations.of(context).diagnosisProblemText(problem));
    revealFirstProblem(context).ignore();
  }

  /// One message at a time: pressing again never queues the same one behind itself. It
  /// stands above the buttons at the bottom of the page.
  static void _tell(BuildContext context, String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.buttonHeight + AppSpacing.xl,
        ),
      ),
    );

  Future<void> _submit(BuildContext context, DiagnosisWizardViewModel viewModel) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await viewModel.submit();
    if (!context.mounted) return;
    final message = switch (outcome) {
      DiagnosisSubmitted() => l10n.diagnosisSubmitted,
      DiagnosisIncomplete(:final problems) => l10n.diagnosisIncompleteText(problems),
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

/// How far along the form this part is: "Part 2 of 7", as seven short lines.
class _PartBar extends StatelessWidget {
  const _PartBar({required this.step});

  final WizardStep step;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).diagnosisPartOf(step.number, WizardStep.parts.length),
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
      child: Row(
        spacing: AppSpacing.xs,
        children: [
          for (final part in WizardStep.parts)
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: part.index <= step.index ? AppColors.primary : AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
