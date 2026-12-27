import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/diagnoses.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/models/media.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/models/referrals.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/patient_record_view_model.dart';
import 'patient_labels.dart';
import 'patient_media_view.dart';
import 'patient_screen.dart';

/// The patient record (ST-04): details, the alert banner, my work with the patient,
/// diagnoses with their plan, referrals, photos and X-rays.
class PatientRecordView extends ConsumerWidget {
  const PatientRecordView({
    super.key,
    required this.patientId,
    this.myUserId,
    this.onOpenDiagnosis,
  });

  final int patientId;

  /// The logged-in student; null while not known.
  final int? myUserId;

  /// Starts or continues the diagnosis of this patient. Its button shows only when the
  /// patient is assigned to me for diagnosis; when null there is no button.
  final VoidCallback? onOpenDiagnosis;

  /// The record lists the active assignments of every student, and only the one who has the
  /// patient for diagnosis may start a diagnosis.
  bool _isMyDiagnosis(PatientRecord record) =>
      myUserId != null &&
      record.assignments.any(
        (a) => a.studentId == myUserId && a.purpose == AssignmentPurpose.diagnosis,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = patientRecordViewModelProvider(patientId);
    final state = ref.watch(provider);
    return switch (state) {
      AsyncData(:final value) => PatientScreen(
        title: value.file.record.patient.fullName,
        alerts: value.alerts,
        body: _RecordBody(
          state: value,
          names: ref.watch(treatmentNamesProvider),
          onOpenDiagnosis: _isMyDiagnosis(value.file.record) ? onOpenDiagnosis : null,
        ),
      ),
      AsyncError(:final error) => PatientScreen(
        title: l10n.navPatients,
        alerts: const [],
        body: ErrorState(
          message: error is ApiError ? error.localizedMessage(l10n) : l10n.patientsLoadFailed,
          onRetry: ref.read(provider.notifier).retry,
        ),
      ),
      _ => PatientScreen(title: l10n.navPatients, alerts: const [], body: const LoadingState()),
    };
  }
}

class _RecordBody extends StatelessWidget {
  const _RecordBody({required this.state, required this.names, required this.onOpenDiagnosis});

  final PatientRecordState state;
  final TreatmentNames names;
  final VoidCallback? onOpenDiagnosis;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final file = state.file;
    return ListView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
      children: [
        _Section(title: l10n.patientsSectionDetails),
        _Details(patient: file.record.patient),
        _Section(title: l10n.patientsSectionAssignments),
        if (file.record.assignments.isEmpty)
          _Note(l10n.patientsNone)
        else
          for (final assignment in file.record.assignments) _AssignmentTile(assignment),
        if (onOpenDiagnosis != null)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: FilledButton.icon(
              key: const ValueKey('patients.openDiagnosis'),
              onPressed: onOpenDiagnosis,
              icon: const Icon(Icons.assignment_outlined),
              // The newest first: a later diagnosis is a new record (BR-02).
              label: Text(switch (file.diagnoses.firstOrNull?.status) {
                null || DiagnosisStatus.unknown => l10n.patientsOpenDiagnosis,
                DiagnosisStatus.draft || DiagnosisStatus.returned => l10n.patientsContinueDiagnosis,
                DiagnosisStatus.submitted => l10n.patientsViewDiagnosis,
                DiagnosisStatus.approved => l10n.patientsNewDiagnosis,
              }),
            ),
          ),
        _Section(title: l10n.patientsSectionDiagnoses),
        ..._list(
          context,
          file.diagnoses,
          (diagnosis) => _DiagnosisCard(diagnosis: diagnosis, names: names),
        ),
        _Section(title: l10n.patientsSectionReferrals),
        ..._list(context, file.referrals, _ReferralTile.new),
        _Section(title: l10n.patientsSectionMedia),
        ..._list(context, file.media, (media) => _MediaTile(media: media, alerts: state.alerts)),
      ],
    );
  }

  /// A section's items, or a note when there are none.
  List<Widget> _list<T>(BuildContext context, List<T> items, Widget Function(T) build) {
    if (items.isEmpty) return [_Note(AppLocalizations.of(context).patientsNone)];
    return [for (final item in items) build(item)];
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Text(
        text,
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final lines = [
      '${l10n.patientsFileNo(patient.fileNo)} · ${l10n.sexName(patient.sex)}',
      if (patient.dateOfBirth case final born?)
        l10n.patientsDateOfBirth(dates.formatShortDate(born)),
      if (patient.nationalId case final id? when id.isNotEmpty) l10n.patientsNationalId(id),
      if (patient.phone.isNotEmpty) l10n.patientsPhone(patient.phone),
      if (patient.job.isNotEmpty) l10n.patientsJob(patient.job),
      if (patient.address.isNotEmpty) l10n.patientsAddress(patient.address),
    ];
    return Padding(
      key: const ValueKey('patients.details'),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final line in lines) Text(line)],
      ),
    );
  }
}

class _AssignmentTile extends StatelessWidget {
  const _AssignmentTile(this.assignment);

  final Assignment assignment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final since = l10n.patientsSince(
      MaterialLocalizations.of(context).formatShortDate(assignment.startedAt.toLocal()),
    );
    return ListTile(
      dense: true,
      leading: Icon(
        assignment.purpose == AssignmentPurpose.diagnosis
            ? Icons.fact_check_outlined
            : Icons.medical_services_outlined,
      ),
      title: Text(l10n.purposeName(assignment.purpose)),
      subtitle: Text(
        [if (assignment.caseId case final id?) l10n.patientsCaseNumber(id), since].join(' · '),
      ),
    );
  }
}

class _DiagnosisCard extends StatelessWidget {
  const _DiagnosisCard({required this.diagnosis, required this.names});

  final Diagnosis diagnosis;
  final TreatmentNames names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      key: ValueKey('patients.diagnosis.${diagnosis.id}'),
      margin: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.patientsDiagnosisVersion(diagnosis.version),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                StatusChip(
                  label: l10n.diagnosisStatusName(diagnosis.status),
                  tone: diagnosisTone(diagnosis.status),
                ),
              ],
            ),
            if (diagnosis.diagnosisText.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
                child: Text(diagnosis.diagnosisText),
              ),
            for (final item in diagnosis.planItems) _PlanItemRow(item: item, names: names),
          ],
        ),
      ),
    );
  }
}

class _PlanItemRow extends StatelessWidget {
  const _PlanItemRow({required this.item, required this.names});

  final PlanItem item;
  final TreatmentNames names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      key: ValueKey('patients.plan.${item.id}'),
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(names.of(item.treatmentTypeId)),
                if (item.teeth.isNotEmpty)
                  Text(
                    l10n.patientsTeeth(item.teeth.join(', ')),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          StatusChip(label: l10n.planStatusName(item.status), tone: planTone(item.status)),
        ],
      ),
    );
  }
}

class _ReferralTile extends StatelessWidget {
  const _ReferralTile(this.referral);

  final Referral referral;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sent = MaterialLocalizations.of(context).formatShortDate(referral.sentAt.toLocal());
    return ListTile(
      key: ValueKey('patients.referral.${referral.id}'),
      leading: const Icon(Icons.call_split),
      title: Text(referral.procedure.isEmpty ? sent : referral.procedure),
      subtitle: referral.procedure.isEmpty ? null : Text(sent),
      trailing: StatusChip(
        label: l10n.referralStatusName(referral.status),
        tone: referralTone(referral.status),
      ),
    );
  }
}

/// A photo or X-ray; a tap opens it.
class _MediaTile extends StatelessWidget {
  const _MediaTile({required this.media, required this.alerts});

  final Media media;
  final List<MedicalAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final taken = media.takenAt;
    return ListTile(
      key: ValueKey('patients.media.${media.id}'),
      leading: Icon(media.kind == MediaKind.xray ? Icons.radio_outlined : Icons.photo_outlined),
      title: Text(l10n.mediaKindName(media.kind)),
      subtitle: taken == null
          ? null
          : Text(MaterialLocalizations.of(context).formatShortDate(taken.toLocal())),
      trailing: const Icon(Icons.open_in_full),
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => PatientMediaView(media: media, alerts: alerts),
        ),
      ),
    );
  }
}
