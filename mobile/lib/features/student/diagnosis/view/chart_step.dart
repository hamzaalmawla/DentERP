import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'step_widgets.dart';

/// Step 3: the dental chart. Tapping a tooth opens its codes, several per tooth (US-11).
class ChartStep extends ConsumerWidget {
  const ChartStep({super.key, required this.state, required this.viewModel});

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context, WidgetRef ref) => StepBody(
    children: [
      StepHint(AppLocalizations.of(context).diagnosisChartHint),
      if (ref.watch(toothModelProvider).isLoading)
        const SizedBox(
          height: ToothModelView.height,
          child: Center(child: CircularProgressIndicator()),
        )
      else
        DentalChart(
          model: ref.watch(toothModelProvider).value,
          key: const ValueKey('diagnosis.chart'),
          codes: state.lookups.toothCodes,
          findings: state.form.toothFindings,
          onChanged: viewModel.setToothFindings,
        ),
    ],
  );
}
