import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/clinical/clinical.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/lookups.dart';
import '../model/diagnosis_form.dart';
import 'step_widgets.dart';

/// Opens the sheet that fills one plan item; null when the student closed it. [item] is
/// the item to change, or null for a new one.
Future<PlanEntryRequest?> showPlanItemSheet(
  BuildContext context, {
  required List<TreatmentType> types,
  List<int> markedTeeth = const [],
  PlanEntryRequest? item,
}) => showModalBottomSheet<PlanEntryRequest>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => PlanItemSheet(types: types, markedTeeth: markedTeeth, item: item),
);

/// One treatment of the plan: its type (required), its teeth and a note.
class PlanItemSheet extends StatefulWidget {
  const PlanItemSheet({super.key, required this.types, this.markedTeeth = const [], this.item});

  final List<TreatmentType> types;

  /// The teeth with codes in the dental chart: offered first.
  final List<int> markedTeeth;
  final PlanEntryRequest? item;

  @override
  State<PlanItemSheet> createState() => _PlanItemSheetState();
}

class _PlanItemSheetState extends State<PlanItemSheet> {
  late int? _typeId = widget.item?.treatmentTypeId;
  late final Set<int> _teeth = {...?widget.item?.teeth};

  /// Every tooth is on the sheet, not only the marked ones.
  late bool _allTeeth = widget.markedTeeth.isEmpty;
  late String _note = widget.item?.note ?? '';
  late Dentition _dentition =
      _teeth.isNotEmpty && _teeth.every((t) => Fdi.dentitionOf(t) == Dentition.primary)
      ? Dentition.primary
      : Dentition.permanent;

  void _toggle(int tooth) => setState(() {
    if (!_teeth.remove(tooth)) _teeth.add(tooth);
  });

  void _save() => Navigator.of(context).pop(
    PlanEntryRequest(
      id: widget.item?.id,
      treatmentTypeId: _typeId!,
      teeth: _teeth.toList()..sort(),
      note: _note.trim(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      // Above the keyboard.
      padding: EdgeInsetsDirectional.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
              widget.item == null ? l10n.diagnosisPlanAdd : l10n.diagnosisPlanEdit,
              style: text.titleMedium,
            ),
            StepHeading(l10n.diagnosisPlanType),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final type in widget.types)
                  ChoiceChip(
                    key: ValueKey('diagnosis.plan.type.${type.id}'),
                    label: Text(type.name),
                    selected: type.id == _typeId,
                    onSelected: (_) => setState(() => _typeId = type.id),
                  ),
              ],
            ),
            StepHeading(l10n.diagnosisPlanTeeth),
            if (_allTeeth) ...[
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
              const SizedBox(height: AppSpacing.sm),
              // Clinical layout, as in the dental chart: never mirrored.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    for (final quadrant in Fdi.quadrants(_dentition))
                      Row(
                        children: [
                          for (final tooth in quadrant)
                            Expanded(
                              child: _ToothButton(
                                tooth: tooth,
                                selected: _teeth.contains(tooth),
                                onTap: () => _toggle(tooth),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ] else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final tooth in {...widget.markedTeeth, ...?widget.item?.teeth})
                    FilterChip(
                      key: ValueKey('diagnosis.plan.tooth.$tooth'),
                      label: Text('$tooth'),
                      selected: _teeth.contains(tooth),
                      onSelected: (_) => _toggle(tooth),
                    ),
                  ActionChip(
                    key: const ValueKey('diagnosis.plan.otherTooth'),
                    label: Text(l10n.diagnosisPlanOtherTooth),
                    onPressed: () => setState(() => _allTeeth = true),
                  ),
                ],
              ),
            const SizedBox(height: AppSpacing.md),
            FormTextField(
              key: const ValueKey('diagnosis.plan.note'),
              label: l10n.diagnosisPlanNote,
              text: _note,
              onChanged: (value) => _note = value,
              maxLength: noteMaxLength,
            ),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(
              key: const ValueKey('diagnosis.plan.save'),
              onPressed: _typeId == null ? null : _save,
              child: Text(l10n.diagnosisPlanSave),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToothButton extends StatelessWidget {
  const _ToothButton({required this.tooth, required this.selected, required this.onTap});

  final int tooth;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: AppLocalizations.of(context).clinicalToothLabel(tooth),
      button: true,
      selected: selected,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(1),
        child: Material(
          color: selected ? AppColors.primary : AppColors.fill,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.sm)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('diagnosis.plan.tooth.$tooth'),
            onTap: onTap,
            child: SizedBox(
              height: AppSpacing.minTouchTarget,
              child: Center(
                child: Text('$tooth', style: TextStyle(color: selected ? scheme.onPrimary : null)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
