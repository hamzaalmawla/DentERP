import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../model/diagnosis_checks.dart';
import 'wizard_labels.dart';

/// The scrolling body of one step. Every field is built, so [revealFirstProblem] can reach
/// one that is out of view.
class StepBody extends StatelessWidget {
  const StepBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.all(AppSpacing.md),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
  );
}

/// Marks [child] as the place of a problem while [active].
class ProblemAnchor extends StatelessWidget {
  const ProblemAnchor({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Scrolls the step under [context] to its first active [ProblemAnchor], once the frame that
/// marks the problems is drawn.
Future<void> revealFirstProblem(BuildContext context) async {
  await WidgetsBinding.instance.endOfFrame;
  if (!context.mounted) return;
  Element? found;
  void visit(Element element) {
    if (found != null) return;
    if (element.widget case ProblemAnchor(active: true)) {
      found = element;
    } else {
      element.visitChildren(visit);
    }
  }

  context.visitChildElements(visit);
  if (found case final anchor?) {
    await Scrollable.ensureVisible(
      anchor,
      alignment: 0.1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }
}

/// A short instruction above a step's fields.
class StepHint extends StatelessWidget {
  const StepHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.outline),
    ),
  );
}

/// The one thing a page asks.
class StepQuestion extends StatelessWidget {
  const StepQuestion(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.headlineMedium),
    ),
  );
}

class StepHeading extends StatelessWidget {
  const StepHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// What is missing in a step, in the error colour.
class ProblemText extends StatelessWidget {
  ProblemText(this.problem) : super(key: ValueKey('diagnosis.problem.${problem.name}'));

  final DiagnosisProblem problem;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
      child: Text(
        AppLocalizations.of(context).diagnosisProblemText(problem),
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );
}

/// A text field of the form: starts with the saved text and reports each change.
class FormTextField extends StatefulWidget {
  const FormTextField({
    super.key,
    this.label,
    this.hint,
    required this.text,
    required this.onChanged,
    required this.maxLength,
    this.errorText,
    this.minLines = 1,
    this.maxLines = 4,
    this.autofocus = false,
  });

  /// A title over the field; without one, [hint] names it.
  final String? label;
  final String? hint;
  final bool autofocus;

  /// The text shown first; later the field is the one that changes it.
  final String text;
  final ValueChanged<String> onChanged;
  final int maxLength;
  final String? errorText;
  final int minLines;
  final int maxLines;

  @override
  State<FormTextField> createState() => _FormTextFieldState();
}

class _FormTextFieldState extends State<FormTextField> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: widget.onChanged,
    autofocus: widget.autofocus,
    minLines: widget.minLines,
    maxLines: widget.maxLines,
    maxLength: widget.maxLength,
    decoration: InputDecoration(
      labelText: widget.label,
      hintText: widget.hint,
      // The limit shows once it is near.
      counterText: _controller.text.length > widget.maxLength * .8 ? null : '',
      errorText: widget.errorText,
      alignLabelWithHint: true,
    ),
  );
}
