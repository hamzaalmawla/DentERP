import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/scheduling.dart';
import '../../../../shared/widgets/widgets.dart';
import '../model/patient_transfer.dart';
import '../viewmodel/patient_transfer_view_model.dart';
import '../viewmodel/transfer_students_view_model.dart';
import 'transfer_student_picker_view.dart';

/// The name of a student who has the patient now (P1.17), in the app's language; the
/// other language when that one is empty, and the student number when both are.
String currentStudentName(AppLocalizations l10n, CurrentStudent student) {
  final (first, second) = l10n.localeName == 'en'
      ? (student.nameEn, student.nameAr)
      : (student.nameAr, student.nameEn);
  if (first.isNotEmpty) return first;
  if (second.isNotEmpty) return second;
  return l10n.transferStudentNo(student.studentId);
}

/// Moves patient [patientId] to another student with a reason (SV-09, US-17): who has the
/// patient now (and, when several students do, which one gives them up), the clinic whose
/// students are offered, the new student and the reason. After a confirmation one request
/// is sent; the screen then shows what moved and the date the server recorded.
class PatientTransferView extends ConsumerStatefulWidget {
  const PatientTransferView({
    super.key,
    required this.patientId,
    this.onChooseStudent,
    this.onFinished,
  });

  final int patientId;

  /// Opens the students of clinic `clinicId` and returns the chosen one, or null. By
  /// default [TransferStudentPickerView] is pushed on this navigator.
  final Future<SeatableStudent?> Function(
    BuildContext context,
    int clinicId,
    int? fromStudentId,
  )?
  onChooseStudent;

  /// Called by "Done" after the transfer. By default the screen is popped.
  final void Function(BuildContext context, Transfer transfer)? onFinished;

  @override
  ConsumerState<PatientTransferView> createState() =>
      _PatientTransferViewState();
}

class _PatientTransferViewState extends ConsumerState<PatientTransferView> {
  final _reason = TextEditingController();
  String? _reasonError;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final provider = patientTransferViewModelProvider(widget.patientId);
    final state = ref.watch(provider);
    final viewModel = ref.read(provider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transferTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('transfer.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.transferLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncValue(:final value?) => _form(context, value, viewModel),
        _ => const LoadingState(),
      },
    );
  }

  Widget _form(
    BuildContext context,
    PatientTransferForm form,
    PatientTransferViewModel viewModel,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final patient = form.record.patient;
    final clinicId = form.clinicId;
    final known = <int, SeatableStudent>{
      if (clinicId != null)
        for (final s
            in ref
                    .watch(transferStudentsViewModelProvider(clinicId))
                    .value
                    ?.students ??
                const <SeatableStudent>[])
          s.id: s,
      ?form.toStudent?.id: ?form.toStudent,
    };
    final current = {for (final s in form.current) s.studentId: s};
    String nameOf(int id) => known[id] != null
        ? transferStudentName(l10n, known[id]!)
        : current[id] != null
        ? currentStudentName(l10n, current[id]!)
        : l10n.transferStudentNo(id);
    final done = form.done;
    final locked = form.submitting || done != null;
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
      children: [
        PatientAlertBanner(alerts: form.record.alerts),
        Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(patient.fullName, style: text.titleLarge),
              Text(l10n.transferFileNo(patient.fileNo)),
            ],
          ),
        ),
        _Section(title: l10n.transferCurrentStudents),
        if (form.current.isEmpty)
          Padding(
            key: const ValueKey('transfer.noStudent'),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
            ),
            child: Text(l10n.transferNoStudent),
          )
        else ...[
          if (form.needsFromStudent)
            Padding(
              key: const ValueKey('transfer.chooseFrom'),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
              ),
              child: Text(l10n.transferChooseFrom),
            ),
          for (final student in form.current)
            _CurrentStudentTile(
              student: student,
              name: nameOf(student.studentId),
              choosable: form.needsFromStudent,
              selected: form.effectiveFromStudentId == student.studentId,
              onTap: locked
                  ? null
                  : () => viewModel.selectFromStudent(student.studentId),
            ),
        ],
        Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: Text(
            l10n.transferWhatMoves,
            key: const ValueKey('transfer.whatMoves'),
            style: text.bodySmall,
          ),
        ),
        _Section(title: l10n.transferClinic),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
          ),
          child: Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final clinic in form.clinics)
                ChoiceChip(
                  key: ValueKey('transfer.clinic.${clinic.id}'),
                  label: Text('${clinic.number} ${clinic.name}'.trim()),
                  selected: clinic.id == clinicId,
                  onSelected: locked
                      ? null
                      : (_) => viewModel.selectClinic(clinic.id),
                ),
            ],
          ),
        ),
        _Section(title: l10n.transferNewStudent),
        ListTile(
          key: const ValueKey('transfer.toStudent'),
          leading: const Icon(Icons.person_add_alt_outlined),
          title: Text(
            form.toStudent == null
                ? l10n.transferChooseStudent
                : transferStudentName(l10n, form.toStudent!),
          ),
          subtitle: clinicId == null
              ? Text(l10n.transferChooseClinicFirst)
              : null,
          trailing: const Icon(Icons.chevron_right),
          enabled: clinicId != null && !locked,
          onTap: clinicId == null || locked
              ? null
              : () => _chooseStudent(context, form, clinicId, viewModel),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.md),
          child: TextField(
            key: const ValueKey('transfer.reason'),
            controller: _reason,
            enabled: !locked,
            maxLength: transferReasonMaxLength,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: l10n.transferReason,
              hintText: l10n.transferReasonHint,
              errorText: _reasonError,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (_reasonError != null) setState(() => _reasonError = null);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.md,
          ),
          child: done == null
              ? FilledButton.icon(
                  key: const ValueKey('transfer.submit'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      AppSpacing.minTouchTarget,
                    ),
                  ),
                  onPressed: form.canSubmit
                      ? () => _submit(context, form, viewModel, nameOf)
                      : null,
                  icon: form.submitting
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.swap_horiz),
                  label: Text(l10n.transferSubmit),
                )
              : _DonePanel(
                  transfer: done,
                  studentName: nameOf(done.toStudentId),
                  onFinish: () => (widget.onFinished ?? _pop)(context, done),
                ),
        ),
      ],
    );
  }

  Future<void> _chooseStudent(
    BuildContext context,
    PatientTransferForm form,
    int clinicId,
    PatientTransferViewModel viewModel,
  ) async {
    final student = await (widget.onChooseStudent ?? _pushStudents)(
      context,
      clinicId,
      form.effectiveFromStudentId,
    );
    if (student != null) viewModel.selectStudent(student);
  }

  Future<void> _submit(
    BuildContext context,
    PatientTransferForm form,
    PatientTransferViewModel viewModel,
    String Function(int id) nameOf,
  ) async {
    final l10n = AppLocalizations.of(context);
    final problem = viewModel.check(_reason.text);
    if (problem != null) {
      _show(context, problem);
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.transferConfirmTitle,
      message: l10n.transferConfirmMessage(
        form.record.patient.fullName,
        nameOf(form.effectiveFromStudentId!),
        transferStudentName(l10n, form.toStudent!),
      ),
      confirmLabel: l10n.transferSubmit,
    );
    if (!confirmed || !context.mounted) return;
    final error = await viewModel.submit(_reason.text);
    if (error != null && context.mounted) _show(context, error);
  }

  /// A reason problem shows under the field; anything else in a snack bar.
  void _show(BuildContext context, ApiError error) {
    final l10n = AppLocalizations.of(context);
    if (error.code == reasonRequired || error.code == reasonTooLong) {
      setState(() => _reasonError = error.localizedMessage(l10n));
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(error.localizedMessage(l10n))));
  }

  static Future<SeatableStudent?> _pushStudents(
    BuildContext context,
    int clinicId,
    int? fromStudentId,
  ) => Navigator.of(context).push<SeatableStudent>(
    MaterialPageRoute(
      builder: (_) => TransferStudentPickerView(
        clinicId: clinicId,
        fromStudentId: fromStudentId,
      ),
    ),
  );

  static void _pop(BuildContext context, Transfer transfer) =>
      Navigator.of(context).maybePop(transfer).ignore();
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.md,
      AppSpacing.xs,
    ),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _CurrentStudentTile extends StatelessWidget {
  const _CurrentStudentTile({
    required this.student,
    required this.name,
    required this.choosable,
    required this.selected,
    required this.onTap,
  });

  final CurrentStudent student;
  final String name;

  /// Several students have the patient: this one can be chosen to give them up.
  final bool choosable;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: ValueKey('transfer.from.${student.studentId}'),
      leading: choosable
          ? Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            )
          : const Icon(Icons.person_outline),
      title: Text(name),
      subtitle: Text(
        l10n.transferHolds(
          student.diagnosis ? 'yes' : 'no',
          student.caseIds.length,
        ),
      ),
      selected: choosable && selected,
      onTap: choosable ? onTap : null,
    );
  }
}

class _DonePanel extends StatelessWidget {
  const _DonePanel({
    required this.transfer,
    required this.studentName,
    required this.onFinish,
  });

  final Transfer transfer;
  final String studentName;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final date = DateFormat.yMMMd(l10n.localeName)
        .add_Hm()
        .format(transfer.at.toLocal());
    return Card(
      key: const ValueKey('transfer.done'),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.transferDone(studentName, transfer.movedCaseIds.length),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l10n.transferDoneAt(date, transfer.reason)),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              key: const ValueKey('transfer.finish'),
              onPressed: onFinish,
              child: Text(l10n.transferFinish),
            ),
          ],
        ),
      ),
    );
  }
}
