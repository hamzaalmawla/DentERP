import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import 'grading_scheme.dart';

/// The grade input of the step review, built from the step's grading [scheme]:
/// a number pad for a numeric range, code chips, or a pass / fail toggle.
///
/// [grade] is the current grade; [onChanged] receives a grade that fits the
/// scheme, or `null` while there is none (nothing chosen, or a number outside
/// the range). With no [onChanged] the grade is only shown.
class GradeInput extends StatelessWidget {
  const GradeInput({
    super.key,
    required this.scheme,
    required this.grade,
    this.onChanged,
    this.label,
    this.showQuick = true,
  });

  final GradingScheme scheme;
  final Grade? grade;
  final ValueChanged<Grade?>? onChanged;

  /// The name of the field, beside a number. Chips and the toggle go without.
  final String? label;

  /// Whether a number pad has the [QuickGrades] over it; a screen that keeps them
  /// elsewhere turns them off.
  final bool showQuick;

  @override
  Widget build(BuildContext context) => switch (scheme.type) {
    GradingType.numeric => NumericGradeInput(
      scheme: scheme,
      grade: grade,
      onChanged: onChanged,
      label: label,
      showQuick: showQuick,
    ),
    GradingType.code => CodeGradeInput(
      scheme: scheme,
      grade: grade,
      onChanged: onChanged,
    ),
    GradingType.passFail => PassFailGradeInput(
      grade: grade,
      onChanged: onChanged,
    ),
    GradingType.unknown => Text(
      AppLocalizations.of(context).gradingUnknownScheme,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  };
}

/// A number typed on a pad of big keys (NFR-09: gloves, one hand), or one of the common
/// grades in one tap, with the allowed range beside it and an error while the number is
/// outside it.
class NumericGradeInput extends StatefulWidget {
  const NumericGradeInput({
    super.key,
    required this.scheme,
    required this.grade,
    this.onChanged,
    this.label,
    this.showQuick = true,
  });

  final GradingScheme scheme;
  final Grade? grade;
  final ValueChanged<Grade?>? onChanged;
  final String? label;
  final bool showQuick;

  @override
  State<NumericGradeInput> createState() => _NumericGradeInputState();
}

class _NumericGradeInputState extends State<NumericGradeInput> {
  /// What has been typed; it may be outside the range, unlike the grade given
  /// to the caller.
  late String _text = widget.grade?.value ?? '';

  @override
  void didUpdateWidget(NumericGradeInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    final value = widget.grade?.value;
    if (oldWidget.scheme != widget.scheme) {
      _text = value ?? '';
    } else if (value != null && value != _gradeText(_text)) {
      _text = value;
    } else if (value == null && oldWidget.grade != null && _grade != null) {
      // Cleared from outside: what is typed is a good grade, and the caller has none.
      _text = '';
    }
  }

  /// [text] as sent: without a trailing point.
  static String _gradeText(String text) =>
      text.endsWith('.') ? text.substring(0, text.length - 1) : text;

  Grade? get _grade {
    final text = _gradeText(_text);
    if (text.isEmpty) return null;
    final grade = Grade.numeric(text);
    return isValidGrade(widget.scheme, grade) ? grade : null;
  }

  void _set(String text) {
    if (text == _text) return;
    setState(() => _text = text);
    widget.onChanged!(_grade);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final outOfRange = _gradeText(_text).isNotEmpty && _grade == null;
    final editable = widget.onChanged != null;
    final range = _rangeText(l10n);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.label case final label?)
                    Text(label, style: theme.textTheme.titleMedium),
                  if (range != null)
                    Text(
                      range,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.outline,
                      ),
                    ),
                ],
              ),
            ),
            if (editable && _text.isNotEmpty)
              TextButton(
                key: const ValueKey('grade-key-clear'),
                onPressed: () => _set(''),
                child: Text(l10n.gradingClear),
              ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              constraints: const BoxConstraints(minWidth: 112, minHeight: 56),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.radius),
                border: Border.all(
                  width: 2,
                  color: outOfRange
                      ? AppColors.error
                      : editable
                      ? AppColors.primary
                      : AppColors.divider,
                ),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Semantics(
                  label: l10n.gradingLabel,
                  child: Text(
                    _text,
                    key: const ValueKey('grade-value'),
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: outOfRange ? AppColors.error : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (outOfRange)
          Text(
            l10n.gradingOutOfRange,
            style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.error),
          ),
        if (editable) ...[
          const SizedBox(height: AppSpacing.sm),
          if (widget.showQuick && quickGrades(widget.scheme).isNotEmpty) ...[
            QuickGrades(
              scheme: widget.scheme,
              grade: _grade,
              onChanged: (grade) => _set(grade?.value ?? ''),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: _pad(l10n),
            ),
          ),
        ],
      ],
    );
  }

  String? _rangeText(AppLocalizations l10n) {
    final min = widget.scheme.min;
    final max = widget.scheme.max;
    if (min != null && max != null) {
      return l10n.gradingRange(formatGradeBound(min), formatGradeBound(max));
    }
    if (min != null) return l10n.gradingRangeFrom(formatGradeBound(min));
    if (max != null) return l10n.gradingRangeUpTo(formatGradeBound(max));
    return null;
  }

  Widget _pad(AppLocalizations l10n) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '<'],
    ];
    return Directionality(
      // A number pad keeps phone order in every language.
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in rows)
            Padding(
              padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
              child: Row(
                children: [
                  for (final (i, key) in row.indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _key(l10n, key)),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _key(AppLocalizations l10n, String key) {
    final (name, child, onPressed) = switch (key) {
      '<' => (
        'backspace',
        Icon(Icons.backspace_outlined, semanticLabel: l10n.gradingBackspace),
        () => _set(removeLastGradeKey(_text)),
      ),
      '.' => (
        'dot',
        Semantics(label: l10n.gradingDecimalPoint, child: const Text('.')),
        () => _set(appendGradeKey(_text, key)),
      ),
      _ => (key, Text(key), () => _set(appendGradeKey(_text, key))),
    };
    return SizedBox(
      height: AppSpacing.minTouchTarget,
      child: FilledButton(
        key: ValueKey('grade-key-$name'),
        onPressed: onPressed,
        onLongPress: key == '<' ? () => _set('') : null,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.onSurface,
          padding: EdgeInsetsDirectional.zero,
          minimumSize: const Size.square(AppSpacing.minTouchTarget),
          textStyle: Theme.of(context).textTheme.headlineSmall,
        ),
        child: child,
      ),
    );
  }
}

/// The common grades of a numeric [scheme] in one row, one tap each (NFR-08); the pad types
/// any other. Tapping the chosen one clears it. Draws nothing when the scheme has none.
class QuickGrades extends StatelessWidget {
  const QuickGrades({
    super.key,
    required this.scheme,
    required this.grade,
    required this.onChanged,
  });

  final GradingScheme scheme;
  final Grade? grade;

  /// Null shows the grades without letting them change.
  final ValueChanged<Grade?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final value in quickGrades(scheme))
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: ChoiceChip(
                key: ValueKey('grade-quick-$value'),
                label: Text(value),
                labelStyle: Theme.of(context).textTheme.titleMedium,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                showCheckmark: false,
                selected: grade?.value == value,
                onSelected: onChanged == null
                    ? null
                    : (selected) =>
                          onChanged(selected ? Grade.numeric(value) : null),
              ),
            ),
        ],
      ),
    );
  }
}

/// One of the scheme's codes, as chips; tapping the chosen one clears it.
class CodeGradeInput extends StatelessWidget {
  const CodeGradeInput({
    super.key,
    required this.scheme,
    required this.grade,
    this.onChanged,
  });

  final GradingScheme scheme;
  final Grade? grade;
  final ValueChanged<Grade?>? onChanged;

  @override
  Widget build(BuildContext context) {
    if (scheme.codes.isEmpty) {
      return Text(AppLocalizations.of(context).gradingNoCodes);
    }
    final chosen = grade?.code.trim().toLowerCase();
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final code in scheme.codes)
          ChoiceChip(
            key: ValueKey('grade-code-$code'),
            label: Text(code),
            labelStyle: Theme.of(context).textTheme.titleMedium,
            materialTapTargetSize: MaterialTapTargetSize.padded,
            selected: code.toLowerCase() == chosen,
            onSelected: onChanged == null
                ? null
                : (selected) => onChanged!(selected ? Grade.code(code) : null),
          ),
      ],
    );
  }
}

/// Pass or fail, as a two-way toggle; tapping the chosen side clears it.
class PassFailGradeInput extends StatelessWidget {
  const PassFailGradeInput({super.key, required this.grade, this.onChanged});

  final Grade? grade;
  final ValueChanged<Grade?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chosen = grade?.code.trim().toLowerCase();
    return Center(
      child: SegmentedButton<String>(
        segments: [
          ButtonSegment(
            value: Grade.passCode,
            icon: const Icon(Icons.check),
            label: Text(l10n.gradingPass),
          ),
          ButtonSegment(
            value: Grade.failCode,
            icon: const Icon(Icons.close),
            label: Text(l10n.gradingFail),
          ),
        ],
        selected: {
          if (chosen == Grade.passCode || chosen == Grade.failCode) chosen!,
        },
        emptySelectionAllowed: true,
        showSelectedIcon: false,
        onSelectionChanged: onChanged == null
            ? null
            : (s) => onChanged!(s.isEmpty ? null : Grade.code(s.first)),
      ),
    );
  }
}
