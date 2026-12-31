import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../models/diagnoses.dart';
import '../../models/lookups.dart';
import '../fdi.dart';
import '../tooth_code_chips.dart';
import '../tooth_name.dart';
import 'tooth_model.dart';
import 'tooth_model_view.dart';

/// The teeth in 3D over what to do with them: tap a tooth, then choose its codes. The tooth
/// changes as they are chosen. It holds no findings of its own: each change goes through
/// [onChanged], and without it the teeth are only shown (supervisor review).
class ToothExam extends StatefulWidget {
  const ToothExam({
    super.key,
    required this.model,
    required this.codes,
    required this.findings,
    this.onChanged,
    required this.onSquares,
    this.action,
  });

  final ToothModel model;
  final List<ToothCode> codes;
  final List<ToothFinding> findings;
  final ValueChanged<List<ToothFinding>>? onChanged;

  /// Shows squares in place of the model; the primary teeth are only there.
  final VoidCallback onSquares;

  /// The page's main button, while no tooth is open.
  final Widget? action;

  @override
  State<ToothExam> createState() => _ToothExamState();
}

class _ToothExamState extends State<ToothExam> {
  int? _open;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ToothModelView(
            model: widget.model,
            codes: widget.codes,
            findings: widget.findings,
            selected: _open,
            onTooth: (tooth) => setState(() => _open = tooth),
          ),
        ),
        ConstrainedBox(
          // The teeth stay in view, also over large text.
          constraints: BoxConstraints(maxHeight: constraints.maxHeight * .62),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + AppSpacing.xs,
              ),
              child: switch (_open) {
                final tooth? => _codes(context, tooth),
                null => _overview(context),
              },
            ),
          ),
        ),
      ],
    ),
  );

  Widget _overview(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final marked = {for (final f in widget.findings) f.tooth}.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(l10n.clinicalTapTooth, style: text.titleLarge)),
        const SizedBox(height: AppSpacing.xs),
        if (marked.isEmpty && widget.onChanged != null)
          Text(
            l10n.clinicalTapToothHint,
            style: text.bodyMedium?.copyWith(color: AppColors.outline),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final tooth in marked)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                    child: ActionChip(
                      key: ValueKey('tooth-marked-$tooth'),
                      label: Text('$tooth ${_words(l10n, tooth)}'),
                      onPressed: () => setState(() => _open = tooth),
                    ),
                  ),
              ],
            ),
          ),
        TextButton(
          key: const ValueKey('tooth-view-squares'),
          onPressed: widget.onSquares,
          child: Text(l10n.clinicalShowSquares),
        ),
        ?widget.action,
      ],
    );
  }

  String _words(AppLocalizations l10n, int tooth) {
    final chosen = codesOfTooth(widget.findings, tooth);
    return [
      for (final code in widget.codes)
        if (chosen.contains(code.id)) code.meaning,
    ].join(l10n.localeName == 'ar' ? '، ' : ', ');
  }

  Widget _codes(BuildContext context, int tooth) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ToothTitle(tooth: tooth),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        if (widget.onChanged case final onChanged?)
          ToothCodeGrid(
            codes: widget.codes,
            selected: codesOfTooth(widget.findings, tooth),
            onToggle: (codeId) => onChanged(toggleToothCode(widget.findings, tooth, codeId)),
          )
        else
          Text(switch (_words(l10n, tooth)) {
            '' => l10n.clinicalNothingRecorded,
            final words => words,
          }, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        FilledButton(
          key: const ValueKey('tooth-done'),
          onPressed: () => setState(() => _open = null),
          child: Text(l10n.clinicalDone),
        ),
      ],
    );
  }
}
