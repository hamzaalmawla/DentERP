import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/workcards.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/case_file.dart';
import '../viewmodel/case_view_model.dart';
import 'case_labels.dart';
import 'step_row.dart';
import 'step_submit_view.dart';

/// The Case screen (ST-08): the patient with the alert banner, the tooth, the case type and
/// the steps with their status, grade and supervisor. A tap on a step opens it.
class CaseView extends ConsumerWidget {
  const CaseView({super.key, required this.caseId});

  final int caseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = caseViewModelProvider(caseId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    final file = state.value;
    return Scaffold(
      appBar: mainAppBar(
        title: file == null
            ? Text(l10n.casesTitle)
            : AppBarTitle(
                title: file.patient?.patient.fullName ?? l10n.casesTitle,
                subtitle: l10n.caseSubtitle(file),
              ),
      ),
      body: switch (state) {
        AsyncValue(:final value?) => Column(
          children: [
            PatientAlertBanner(alerts: value.patient?.alerts ?? const []),
            Expanded(
              child: RefreshIndicator(
                onRefresh: viewModel.refresh,
                child: _CaseBody(file: value),
              ),
            ),
          ],
        ),
        AsyncValue(:final error?) => ErrorState(
          key: const ValueKey('case.error'),
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.casesLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        _ => const LoadingState(),
      },
      bottomNavigationBar: switch (file?.nextStep) {
        final step? => _NextStepBar(
          step: step,
          onPressed: () => _openStep(context, caseId, step.id),
        ),
        null => null,
      },
    );
  }
}

void _openStep(BuildContext context, int caseId, int stepId) => Navigator.of(context)
    .push<void>(
      MaterialPageRoute<void>(
        builder: (_) => StepSubmitView(caseId: caseId, stepId: stepId),
      ),
    )
    .ignore();

class _CaseBody extends StatelessWidget {
  const _CaseBody({required this.file});

  final CaseFile file;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = file.nextStep;
    final notes = [
      if (file.waitsForConfirmation) InfoBox(text: l10n.casesReadyToComplete),
      if (file.isDone) InfoBox(text: l10n.casesDone, icon: Icons.check, tone: StatusTone.success),
      if (file.caseRecord.status == CaseStatus.cancelled)
        InfoBox(text: l10n.casesCancelled, icon: Icons.block, tone: StatusTone.neutral),
      if (file.patient == null)
        InfoBox(text: l10n.casesPatientEnded, icon: Icons.info_outline, tone: StatusTone.neutral),
    ];
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
      children: [
        for (final note in notes)
          Padding(padding: const EdgeInsetsDirectional.all(AppSpacing.sm), child: note),
        if (file.steps.isEmpty) EmptyState(message: l10n.casesNoSteps),
        for (final step in file.steps)
          StepRow(
            key: ValueKey('case.step.${step.id}'),
            step: step,
            isNext: step.id == next?.id,
            onTap: () => _openStep(context, file.caseRecord.id, step.id),
          ),
      ],
    );
  }
}

/// The step to do now as one button: to fix a returned step, or to start the next one.
class _NextStepBar extends StatelessWidget {
  const _NextStepBar({required this.step, required this.onPressed});

  final CaseStep step;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = l10n.stepName(step);
    return BottomActionBar(
      children: [
        FilledButton(
          key: const ValueKey('case.next'),
          onPressed: onPressed,
          child: Text(
            step.status == StepStatus.returned ? l10n.casesFixStep(name) : l10n.casesOpenStep(name),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
