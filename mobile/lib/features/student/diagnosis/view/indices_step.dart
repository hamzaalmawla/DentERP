import 'package:material_ui/material_ui.dart';

import '../../../../shared/clinical/clinical.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'step_widgets.dart';

/// Step 5: the calculus and plaque scores. Each site offers only its configured range
/// (US-11), and the index is computed live.
class IndicesStep extends StatelessWidget {
  const IndicesStep({super.key, required this.state, required this.viewModel});

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;

  @override
  Widget build(BuildContext context) => StepBody(
    children: [
      PeriodontalIndices(
        key: const ValueKey('diagnosis.indices'),
        definitions: state.lookups.indexDefinitions,
        scores: state.form.indexScores,
        onChanged: viewModel.setIndexScores,
      ),
    ],
  );
}
