import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';

/// A part of the form: its content over the buttons at the bottom of the page.
class PartPage extends StatelessWidget {
  const PartPage({super.key, required this.child, required this.actions});

  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: child),
      BottomActionBar(children: actions),
    ],
  );
}

/// A 3D [model] over what to do with it. The model takes the room that is left.
class ModelPage extends StatelessWidget {
  const ModelPage({super.key, required this.model, required this.child});

  /// Null while it loads.
  final Widget? model;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: model ?? const Center(child: CircularProgressIndicator())),
        ConstrainedBox(
          // The model stays in view, also over large text or the keyboard.
          constraints: BoxConstraints(maxHeight: constraints.maxHeight * .7),
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: child,
          ),
        ),
      ],
    ),
  );
}

/// Goes on to the next part, or back to the checklist when this was the last one to fill.
/// [skip] is for a part left empty: a quiet button.
class NextButton extends StatelessWidget {
  const NextButton({super.key, required this.state, required this.onNext, this.skip = false});

  final DiagnosisWizardState state;
  final VoidCallback onNext;
  final bool skip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const key = ValueKey('diagnosis.next');
    if (skip) {
      return OutlinedButton(key: key, onPressed: onNext, child: Text(l10n.diagnosisSkip));
    }
    return FilledButton(
      key: key,
      onPressed: onNext,
      child: Text(
        state.after(state.step).isChecklist ? l10n.diagnosisSaveBack : l10n.diagnosisNext,
      ),
    );
  }
}

/// One question on the page, large and in the middle: "3 of 19" over it, [children] under it.
class OneQuestion extends StatelessWidget {
  const OneQuestion({
    super.key,
    required this.number,
    required this.total,
    required this.title,
    this.badge,
    this.model,
    this.children = const [],
    this.onPrevious,
  });

  final int number;
  final int total;
  final String title;

  /// Marks a question that needs special care, over the [title].
  final Widget? badge;

  /// A picture of the question, over the [title]; it takes the room that is left.
  final Widget? model;
  final List<Widget> children;
  final VoidCallback? onPrevious;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: AppSpacing.minTouchTarget,
            child: Row(
              children: [
                if (onPrevious != null)
                  IconButton(
                    key: const ValueKey('diagnosis.previous'),
                    tooltip: l10n.diagnosisPrevious,
                    icon: const Icon(Icons.arrow_back),
                    onPressed: onPrevious,
                  ),
                Text(
                  l10n.diagnosisCount(number, total),
                  style: text.bodyMedium?.copyWith(color: AppColors.outline),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ExcludeSemantics(child: LinearProgressIndicator(value: number / total)),
                ),
              ],
            ),
          ),
          Expanded(
            child: model == null
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.md),
                      child: _question(text.headlineMedium),
                    ),
                  )
                : ModelPage(model: model, child: _question(text.headlineSmall)),
          ),
        ],
      ),
    );
  }

  Widget _question(TextStyle? style) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (badge case final badge?)
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
          child: Align(alignment: AlignmentDirectional.centerStart, child: badge),
        ),
      Semantics(header: true, liveRegion: true, child: Text(title, style: style)),
      ...children,
    ],
  );
}

/// One of the two large answers under a question.
class AnswerButton extends StatelessWidget {
  const AnswerButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.color = AppColors.primary,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  /// The button's colour once it is chosen.
  final Color color;

  static const double height = 72;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(height),
        backgroundColor: selected ? color : AppColors.fill,
        foregroundColor: selected ? AppColors.onPrimary : AppColors.onSurface,
        textStyle: Theme.of(context).textTheme.titleLarge,
      ),
      onPressed: onPressed,
      child: Text(label),
    ),
  );
}

/// Two buttons side by side, as wide as each other.
class ButtonPair extends StatelessWidget {
  const ButtonPair({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: first),
      const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
      Expanded(child: second),
    ],
  );
}

/// Shows a chosen answer for a moment before the page moves on, and lets no second tap
/// through meanwhile: a double tap must not answer the next question.
mixin AnswerPause<T extends StatefulWidget> on State<T> {
  static const Duration pause = Duration(milliseconds: 220);

  bool _paused = false;

  /// Whether taps are held back now.
  bool get paused => _paused;

  Future<void> thenMoveOn(VoidCallback move) async {
    setState(() => _paused = true);
    await Future<void>.delayed(pause);
    if (!mounted) return;
    setState(move);
    await Future<void>.delayed(pause);
    if (mounted) setState(() => _paused = false);
  }
}
