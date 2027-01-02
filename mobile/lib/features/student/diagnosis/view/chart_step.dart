import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'step_widgets.dart';

/// Part 3: the teeth. Tapping one opens its codes, several per tooth (US-11). They are
/// shown in 3D; as squares on a phone that cannot, for primary teeth, for a screen reader,
/// or when the student prefers them.
class ChartStep extends ConsumerStatefulWidget {
  const ChartStep({super.key, required this.state, required this.viewModel, required this.onNext});

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;

  @override
  ConsumerState<ChartStep> createState() => _ChartStepState();
}

class _ChartStepState extends ConsumerState<ChartStep> {
  /// The student's choice; null until they make one.
  bool? _squares;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loading = ref.watch(toothModelProvider);
    final model = loading.value;
    final findings = widget.state.form.toothFindings;
    final squares =
        _squares ??
        (MediaQuery.accessibleNavigationOf(context) ||
            findings.any((f) => Fdi.dentitionOf(f.tooth) == Dentition.primary));
    final next = NextButton(state: widget.state, onNext: widget.onNext);
    if (loading.isLoading && !squares) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.md),
          TextButton(
            key: const ValueKey('tooth-view-squares'),
            onPressed: () => setState(() => _squares = true),
            child: Text(l10n.clinicalShowSquares),
          ),
        ],
      );
    }
    if (model != null && !squares) {
      return ToothExam(
        model: model,
        codes: widget.state.lookups.toothCodes,
        findings: findings,
        onChanged: widget.viewModel.setToothFindings,
        onSquares: () => setState(() => _squares = true),
        action: next,
      );
    }
    return PartPage(
      actions: [next],
      child: StepBody(
        children: [
          StepQuestion(l10n.clinicalTapTooth),
          StepHint(l10n.clinicalTapToothHint),
          DentalChart(
            key: const ValueKey('diagnosis.chart'),
            codes: widget.state.lookups.toothCodes,
            findings: findings,
            onChanged: widget.viewModel.setToothFindings,
          ),
          if (model != null)
            TextButton(
              key: const ValueKey('tooth-view-model'),
              onPressed: () => setState(() => _squares = false),
              child: Text(l10n.clinicalShowModel),
            ),
        ],
      ),
    );
  }
}
