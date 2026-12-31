import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/lookups.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/diagnosis_checks.dart';
import '../model/diagnosis_form.dart';
import '../model/wizard_step.dart';
import '../viewmodel/diagnosis_wizard_view_model.dart';
import 'exam_widgets.dart';
import 'step_widgets.dart';

/// Part 2: the medical history questions of the lookups, one on each page, then all the
/// answers. The alert questions are marked in red (US-12); a yes / no question needs an
/// answer.
class HistoryStep extends StatefulWidget {
  const HistoryStep({
    super.key,
    required this.state,
    required this.viewModel,
    required this.onNext,
  });

  final DiagnosisWizardState state;
  final DiagnosisWizardViewModel viewModel;
  final VoidCallback onNext;

  @override
  State<HistoryStep> createState() => _HistoryStepState();
}

class _HistoryStepState extends State<HistoryStep> with AnswerPause {
  /// The question on the page; null shows all the answers.
  late int? _at = _form.medicalHistory.isEmpty && _items.isNotEmpty ? 0 : _firstUnanswered();

  /// The question was opened from the answers, and goes back to them.
  bool _changing = false;

  DiagnosisForm get _form => widget.state.form;
  List<MedicalHistoryItem> get _items => widget.state.lookups.medicalHistoryItems;

  int? _firstUnanswered() {
    final open = unansweredQuestions(_form, widget.state.lookups);
    final at = _items.indexWhere((item) => open.contains(item.id));
    return at < 0 ? null : at;
  }

  /// The next question without an answer, then one that was passed over, then the answers.
  void _move() {
    final at = _at;
    final ahead = at == null || _changing
        ? -1
        : _items.indexWhere((item) => _form.answerOf(item.id) == null, at + 1);
    _changing = false;
    _at = ahead < 0 ? _firstUnanswered() : ahead;
  }

  void _answer(MedicalHistoryItem item, String answer) {
    if (paused) return;
    widget.viewModel.setAnswer(item.id, answer);
    // A yes that needs details stays, so they can be written.
    if (answer == answerYes && item.answerType == AnswerType.yesNoDetails) return;
    thenMoveOn(_move).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final at = _at;
    return at == null ? _answers(context) : _question(context, at);
  }

  Widget _question(BuildContext context, int at) {
    final l10n = AppLocalizations.of(context);
    final item = _items[at];
    final answer = _form.answerOf(item.id);
    final details = item.answerType == AnswerType.yesNoDetails && answer?.answer == answerYes;
    final next = FilledButton(
      key: const ValueKey('diagnosis.question.next'),
      onPressed: () => setState(_move),
      child: Text(l10n.diagnosisNext),
    );
    return AbsorbPointer(
      absorbing: paused,
      child: PartPage(
        key: ValueKey('diagnosis.question.${item.id}'),
        actions: [
          if (!isYesNo(item))
            next
          else if (details)
            ButtonPair(
              first: next,
              second: OutlinedButton(
                key: const ValueKey('diagnosis.no'),
                onPressed: () => _answer(item, answerNo),
                child: Text(l10n.diagnosisNo),
              ),
            )
          else
            ButtonPair(
              first: AnswerButton(
                key: const ValueKey('diagnosis.yes'),
                label: l10n.diagnosisYes,
                selected: answer?.answer == answerYes,
                color: item.isAlert ? AppColors.error : AppColors.primary,
                onPressed: () => _answer(item, answerYes),
              ),
              second: AnswerButton(
                key: const ValueKey('diagnosis.no'),
                label: l10n.diagnosisNo,
                selected: answer?.answer == answerNo,
                onPressed: () => _answer(item, answerNo),
              ),
            ),
        ],
        child: OneQuestion(
          number: at + 1,
          total: _items.length,
          title: item.question,
          badge: item.isAlert
              ? StatusChip(
                  key: ValueKey('diagnosis.question.${item.id}.alert'),
                  label: l10n.diagnosisAlertQuestion,
                  tone: StatusTone.danger,
                )
              : null,
          onPrevious: at == 0 ? null : () => setState(() => _at = at - 1),
          children: [
            if (!isYesNo(item)) ...[
              const SizedBox(height: AppSpacing.md),
              FormTextField(
                key: ValueKey('diagnosis.question.${item.id}.text'),
                hint: l10n.diagnosisAnswerLabel,
                text: answer?.answer ?? '',
                onChanged: (text) => widget.viewModel.setAnswer(item.id, text),
                maxLength: noteMaxLength,
                minLines: 2,
              ),
            ],
            if (details) ...[
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusChip(
                  label: l10n.diagnosisYes,
                  tone: item.isAlert ? StatusTone.danger : StatusTone.info,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FormTextField(
                key: ValueKey('diagnosis.question.${item.id}.details'),
                hint: l10n.diagnosisDetailsLabel,
                text: answer?.details ?? '',
                onChanged: (text) => widget.viewModel.setAnswerDetails(item.id, text),
                maxLength: noteMaxLength,
                minLines: 2,
                autofocus: answer!.details.isEmpty,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _answers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final items = _items.indexed.toList();
    final asked = {
      for (final item in _items)
        if (_form.answerOf(item.id)?.answer == answerYes) item.id,
    };
    return PartPage(
      actions: [NextButton(state: widget.state, onNext: widget.onNext)],
      child: StepBody(
        children: [
          StepQuestion(l10n.diagnosisAnswersTitle),
          StepHint(l10n.diagnosisAnswersHint),
          for (final problem in widget.state.shownProblemsOf(WizardStep.history))
            ProblemText(problem),
          GroupedCard(
            divided: true,
            children: [
              // What the patient has comes first.
              for (final (at, item) in [
                ...items.where((entry) => asked.contains(entry.$2.id)),
                ...items.where((entry) => !asked.contains(entry.$2.id)),
              ])
                ItemRow(
                  key: ValueKey('diagnosis.answer.${item.id}'),
                  title: item.question,
                  lines: [
                    if (_form.answerOf(item.id)?.details.trim() case final details?
                        when details.isNotEmpty)
                      Text(details),
                    if (!isYesNo(item))
                      if (_form.answerOf(item.id)?.answer.trim() case final answer?
                          when answer.isNotEmpty)
                        Text(answer),
                  ],
                  value: isYesNo(item)
                      ? Text(
                          asked.contains(item.id) ? l10n.diagnosisYes : l10n.diagnosisNo,
                          style: text.labelLarge?.copyWith(
                            color: isMedicalAlert(_form, item)
                                ? AppColors.error
                                : AppColors.outline,
                          ),
                        )
                      : null,
                  onTap: () => setState(() {
                    _at = at;
                    _changing = true;
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
