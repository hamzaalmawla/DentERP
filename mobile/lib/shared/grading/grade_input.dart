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
  });

  final GradingScheme scheme;
  final Grade? grade;
  final ValueChanged<Grade?>? onChanged;

  @override
  Widget build(BuildContext context) => switch (scheme.type) {
    GradingType.numeric => NumericGradeInput(
      scheme: scheme,
      grade: grade,
      onChanged: onChanged,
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
/// grades in one tap, with the
/// allowed range under it and an error while the number is outside it.
class NumericGradeInput extends StatefulWidget {
  const NumericGradeInput({
    super.key,
    required this.scheme,
    required this.grade,
    this.onChanged,
  });

  final GradingScheme scheme;
  final Grade? grade;
  final ValueChanged<Grade?>? onChanged;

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
              child: Semantics(
                label: l10n.gradingLabel,
                child: Text(
                  _text,
                  key: const ValueKey('grade-value'),
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: outOfRange ? theme.colorScheme.error : null,
                  ),
                ),
              ),
            ),
            if (editable)
              TextButton(
                key: const ValueKey('grade-key-clear'),
                onPressed: _text.isEmpty ? null : () => _set(''),
                child: Text(l10n.gradingClear),
              ),
          ],
        ),
        if (range != null)
          Text(
            range,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        if (outOfRange)
          Text(
            l10n.gradingOutOfRange,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        if (editable) ...[
          const SizedBox(height: AppSpacing.sm),
          if (quickGrades(widget.scheme) case final grades
              when grades.isNotEmpty) ...[
            _quick(grades),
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

  /// The common grades in one row, one tap each (NFR-08); the pad types any other.
  Widget _quick(List<String> grades) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final grade in grades)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: ChoiceChip(
              key: ValueKey('grade-quick-$grade'),
              label: Text(grade),
              labelStyle: Theme.of(context).textTheme.titleMedium,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              showCheckmark: false,
              selected: _gradeText(_text) == grade,
              onSelected: (selected) => _set(selected ? grade : ''),
            ),
          ),
      ],
    ),
  );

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
      height: 56,
      child: FilledButton.tonal(
        key: ValueKey('grade-key-$name'),
        onPressed: onPressed,
        onLongPress: key == '<' ? () => _set('') : null,
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppSpacing.minTouchTarget,
            AppSpacing.minTouchTarget,
          ),
          textStyle: Theme.of(context).textTheme.headlineSmall,
        ),
        child: child,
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
