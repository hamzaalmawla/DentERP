import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../models/diagnoses.dart';
import '../models/lookups.dart';
import 'fdi.dart';
import 'tooth3d/tooth_model.dart';
import 'tooth3d/tooth_model_view.dart';
import 'tooth_code_chips.dart';

/// The dental chart (design section 10, "Key widgets"): the teeth in FDI order,
/// permanent or primary, each showing the letters of its codes in their lookup
/// colours. Tapping a tooth opens a sheet of code chips, several per tooth.
///
/// The chart holds no findings of its own: it shows [findings] and reports each
/// change through [onChanged]. With no [onChanged] it is read-only (supervisor
/// review).
///
/// The teeth keep the paper chart's layout in both reading directions: the
/// patient's right (18→11) is on the viewer's left, also in Arabic.
class DentalChart extends StatefulWidget {
  const DentalChart({
    super.key,
    required this.codes,
    required this.findings,
    this.onChanged,
    this.initialDentition,
    this.model,
  });

  /// The tooth codes from the lookups, in their configured order.
  final List<ToothCode> codes;
  final List<ToothFinding> findings;
  final ValueChanged<List<ToothFinding>>? onChanged;

  /// The teeth shown first. By default primary teeth when every finding is on
  /// a primary tooth, otherwise permanent teeth.
  final Dentition? initialDentition;

  /// The permanent teeth in 3D. Without it, and for the primary teeth, which it does
  /// not have, the chart shows squares.
  final ToothModel? model;

  bool get readOnly => onChanged == null;

  /// The narrowest a tooth gets before each quadrant takes its own row.
  static const double minToothWidth = 44;

  @override
  State<DentalChart> createState() => _DentalChartState();
}

class _DentalChartState extends State<DentalChart> {
  late Dentition _dentition = widget.initialDentition ?? _defaultDentition();

  /// Squares although there is a model: chosen by the user, or for a screen reader,
  /// which can reach a square but not a tooth of the model.
  bool? _squares;
  int? _open;

  Dentition _defaultDentition() {
    final findings = widget.findings;
    final allPrimary =
        findings.isNotEmpty &&
        findings.every((f) => Fdi.dentitionOf(f.tooth) == Dentition.primary);
    return allPrimary ? Dentition.primary : Dentition.permanent;
  }

  Future<void> _openCodes(int tooth, {bool onModel = false}) async {
    setState(() => _open = tooth);
    await showModalBottomSheet<void>(
      context: context,
      // The tooth on the model changes as the codes are chosen, so it stays bright.
      barrierColor: onModel ? Colors.transparent : null,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ToothCodeSheet(
        tooth: tooth,
        codes: widget.codes,
        initial: codesOfTooth(widget.findings, tooth),
        // Reads widget.findings when the chip is tapped, so each change builds
        // on the findings the parent passed after the previous change.
        onToggle: (codeId) => widget.onChanged?.call(
          toggleToothCode(widget.findings, tooth, codeId),
        ),
      ),
    );
    if (mounted) setState(() => _open = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final quadrants = Fdi.quadrants(_dentition);
    final model = _dentition == Dentition.permanent ? widget.model : null;
    final squares =
        model == null ||
        (_squares ?? MediaQuery.accessibleNavigationOf(context));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: SegmentedButton<Dentition>(
            segments: [
              ButtonSegment(
                value: Dentition.permanent,
                label: Text(l10n.clinicalDentitionPermanent),
              ),
              ButtonSegment(
                value: Dentition.primary,
                label: Text(l10n.clinicalDentitionPrimary),
              ),
            ],
            selected: {_dentition},
            onSelectionChanged: (s) => setState(() => _dentition = s.first),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (squares) ...[
          Text(l10n.clinicalUpperArch, style: text.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          _arch(quadrants[0], quadrants[1]),
          const Divider(height: AppSpacing.lg),
          Text(l10n.clinicalLowerArch, style: text.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          _arch(quadrants[2], quadrants[3]),
        ] else
          ToothModelView(
            model: model,
            codes: widget.codes,
            findings: widget.findings,
            selected: _open,
            onTooth: widget.readOnly
                ? null
                : (tooth) => _openCodes(tooth, onModel: true),
          ),
        if (model != null)
          Center(
            child: TextButton(
              key: const ValueKey('tooth-view-switch'),
              onPressed: () => setState(() => _squares = !squares),
              child: Text(
                squares ? l10n.clinicalShowModel : l10n.clinicalShowSquares,
              ),
            ),
          ),
        if (widget.codes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _Legend(codes: widget.codes),
        ],
      ],
    );
  }

  /// One jaw: the patient's right quadrant then the left one, side by side
  /// when there is room, otherwise one above the other.
  Widget _arch(List<int> right, List<int> left) {
    return Directionality(
      // Clinical layout, not reading order: the chart is never mirrored.
      textDirection: TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final teeth = right.length + left.length;
          final sideBySide =
              constraints.maxWidth >= teeth * DentalChart.minToothWidth;
          if (sideBySide) {
            return Row(
              children: [
                Expanded(child: _quadrant(right)),
                const SizedBox(
                  height: AppSpacing.minTouchTarget + AppSpacing.md,
                  child: VerticalDivider(width: AppSpacing.sm, thickness: 2),
                ),
                Expanded(child: _quadrant(left)),
              ],
            );
          }
          return Column(
            children: [
              _quadrant(right),
              const SizedBox(height: AppSpacing.xs),
              _quadrant(left),
            ],
          );
        },
      ),
    );
  }

  Widget _quadrant(List<int> teeth) {
    return Row(
      children: [
        for (final tooth in teeth)
          Expanded(
            child: _ToothCell(
              key: ValueKey('tooth-$tooth'),
              tooth: tooth,
              codes: [
                for (final code in widget.codes)
                  if (codesOfTooth(widget.findings, tooth).contains(code.id))
                    code,
              ],
              onTap: widget.readOnly ? null : () => _openCodes(tooth),
            ),
          ),
      ],
    );
  }
}

class _ToothCell extends StatelessWidget {
  const _ToothCell({
    super.key,
    required this.tooth,
    required this.codes,
    this.onTap,
  });

  final int tooth;
  final List<ToothCode> codes;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final label = codes.isEmpty
        ? l10n.clinicalToothLabel(tooth)
        : l10n.clinicalToothCodesLabel(
            tooth,
            codes.map((c) => c.letter).join(', '),
          );
    return Semantics(
      label: label,
      button: onTap != null,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(1),
        child: Material(
          color: codes.isEmpty
              ? scheme.surface
              : scheme.surfaceContainerHighest,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(AppSpacing.xs),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouchTarget + AppSpacing.md,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$tooth',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 1,
                      runSpacing: 1,
                      children: [
                        for (final code in codes)
                          ToothCodeBadge(code: code, size: 14),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The code letters and their meanings, so the chart can be read without the
/// sheet.
class _Legend extends StatelessWidget {
  const _Legend({required this.codes});

  final List<ToothCode> codes;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).clinicalCodesLegend,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            for (final code in codes)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ToothCodeBadge(code: code),
                  const SizedBox(width: AppSpacing.xs),
                  Text(code.meaning),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// The bottom sheet of one tooth: its code chips, several can be chosen.
class _ToothCodeSheet extends StatefulWidget {
  const _ToothCodeSheet({
    required this.tooth,
    required this.codes,
    required this.initial,
    required this.onToggle,
  });

  final int tooth;
  final List<ToothCode> codes;
  final Set<int> initial;
  final ValueChanged<int> onToggle;

  @override
  State<_ToothCodeSheet> createState() => _ToothCodeSheetState();
}

class _ToothCodeSheetState extends State<_ToothCodeSheet> {
  late final Set<int> _selected = {...widget.initial};

  void _toggle(int codeId) {
    setState(() {
      if (!_selected.remove(codeId)) _selected.add(codeId);
    });
    widget.onToggle(codeId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.clinicalToothLabel(widget.tooth),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.clinicalPickCodes),
            const SizedBox(height: AppSpacing.md),
            ToothCodeChips(
              codes: widget.codes,
              selected: _selected,
              onToggle: _toggle,
            ),
            const SizedBox(height: AppSpacing.md),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.clinicalDone),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
