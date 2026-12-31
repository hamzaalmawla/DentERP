import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/widgets/widgets.dart';

/// The teeth of a diagnosis as the student marked them, to look at only: in 3D, or as
/// squares where the phone cannot show the model or a primary tooth is marked.
class ReviewTeethView extends ConsumerStatefulWidget {
  const ReviewTeethView({super.key, required this.codes, required this.findings});

  final List<ToothCode> codes;
  final List<ToothFinding> findings;

  @override
  ConsumerState<ReviewTeethView> createState() => _ReviewTeethViewState();
}

class _ReviewTeethViewState extends ConsumerState<ReviewTeethView> {
  /// The supervisor's choice; null until they make one.
  bool? _squares;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loading = ref.watch(toothModelProvider);
    final model = loading.value;
    final squares =
        _squares ??
        (MediaQuery.accessibleNavigationOf(context) ||
            widget.findings.any((f) => Fdi.dentitionOf(f.tooth) == Dentition.primary));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.approvalsSectionChart)),
      body: loading.isLoading
          ? const LoadingState()
          : model != null && !squares
          ? ToothExam(
              model: model,
              codes: widget.codes,
              findings: widget.findings,
              onSquares: () => setState(() => _squares = true),
            )
          : ListView(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              children: [
                DentalChart(
                  key: const ValueKey('review.chart'),
                  codes: widget.codes,
                  findings: widget.findings,
                ),
                if (model != null)
                  TextButton(
                    onPressed: () => setState(() => _squares = false),
                    child: Text(l10n.clinicalShowModel),
                  ),
              ],
            ),
    );
  }
}
