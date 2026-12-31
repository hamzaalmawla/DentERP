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
    this.onOpenCase,
  });

  final int patientId;

  /// The logged-in student; null while not known.
  final int? myUserId;

  /// Starts or continues the diagnosis of this patient. Its button shows only when the
  /// patient is assigned to me for diagnosis; when null there is no button.
  final VoidCallback? onOpenDiagnosis;

  /// Opens one of my cases with this patient; when null the cases do not open.
  final void Function(int caseId)? onOpenCase;

  /// The record lists the active assignments of every student, and only the one who has the
  /// patient for diagnosis may start a diagnosis.
  bool _isMyDiagnosis(PatientRecord record) =>
      myUserId != null &&
      record.assignments.any(
        (a) => a.studentId == myUserId && a.purpose == AssignmentPurpose.diagnosis,
      );

  /// "34 years · File 2026-0001".
  static String _about(AppLocalizations l10n, Patient patient) => [
    if (patient.dateOfBirth case final born?) l10n.patientsAge(_yearsSince(born)),
    l10n.patientsFileNo(patient.fileNo),
  ].join(' · ');

  static int _yearsSince(DateTime born) {
    final today = DateTime.now();
    final hadBirthday =
        today.month > born.month || (today.month == born.month && today.day >= born.day);
    return today.year - born.year - (hadBirthday ? 0 : 1);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = patientRecordViewModelProvider(patientId);
    final state = ref.watch(provider);
    return switch (state) {
      AsyncData(:final value) => PatientScreen(
        title: value.file.record.patient.fullName,
        subtitle: _about(l10n, value.file.record.patient),
        main: true,
        alerts: value.alerts,
        body: _RecordBody(
          state: value,
          names: ref.watch(treatmentNamesProvider),
          myUserId: myUserId,
          onOpenCase: onOpenCase,
        ),
        action: _isMyDiagnosis(value.file.record) && onOpenDiagnosis != null
            ? FilledButton(
                key: const ValueKey('patients.openDiagnosis'),
                onPressed: onOpenDiagnosis,
                // The newest first: a later diagnosis is a new record (BR-02).
                child: Text(switch (value.file.diagnoses.firstOrNull?.status) {
                  null || DiagnosisStatus.unknown => l10n.patientsOpenDiagnosis,
                  DiagnosisStatus.draft ||
                  DiagnosisStatus.returned => l10n.patientsContinueDiagnosis,
                  DiagnosisStatus.submitted => l10n.patientsViewDiagnosis,
                  DiagnosisStatus.approved => l10n.patientsNewDiagnosis,
                }),
              )
            : null,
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
  const _RecordBody({required this.state, required this.names, this.myUserId, this.onOpenCase});

  final PatientRecordState state;
  final TreatmentNames names;
  final int? myUserId;
  final void Function(int caseId)? onOpenCase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final file = state.file;
    final patient = file.record.patient;
    final diagnosis = file.diagnoses.firstOrNull;
    return ListView(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      children: [
        for (final assignment in file.record.assignments)
          _AssignmentRow(
            assignment,
            // The case of another student is not mine to open.
            onTap: switch (assignment.caseId) {
              final id? when onOpenCase != null && assignment.studentId == myUserId =>
                () => onOpenCase!(id),
              _ => null,
            },
          ),
        _PartRow(
          part: 'details',
          icon: Icons.person_outline,
          title: l10n.patientsSectionDetails,
          about: patient.phone.isEmpty ? null : l10n.patientsPhone(patient.phone),
          sheet: (_) => _Details(patient: patient),
        ),
        _PartRow(
          part: 'diagnoses',
          icon: Icons.assignment_outlined,
          title: l10n.patientsSectionDiagnoses,
          about: switch (diagnosis) {
            null => null,
            Diagnosis(diagnosisText: '') => l10n.diagnosisStatusName(diagnosis.status),
            _ => diagnosis.diagnosisText,
          },
          sheet: file.diagnoses.isEmpty
              ? null
              : (_) => Column(
                  children: [
                    for (final diagnosis in file.diagnoses)
                      _DiagnosisPart(diagnosis: diagnosis, names: names),
                  ],
                ),
        ),
        _PartRow(
          part: 'media',
          icon: Icons.photo_library_outlined,
          title: l10n.patientsSectionMedia,
          about: file.media.isEmpty ? null : l10n.patientsMediaCount(file.media.length),
          sheet: file.media.isEmpty
              ? null
              : (_) => Column(
                  children: [
                    for (final media in file.media) _MediaRow(media: media, alerts: state.alerts),
                  ],
                ),
        ),
        _PartRow(
          part: 'referrals',
          icon: Icons.call_split,
          title: l10n.patientsSectionReferrals,
          about: file.referrals.isEmpty ? null : l10n.patientsReferralCount(file.referrals.length),
          sheet: file.referrals.isEmpty
              ? null
              : (_) => Column(
                  children: [for (final referral in file.referrals) _ReferralRow(referral)],
                ),
        ),
      ],
    );
  }
}

/// One part of the record as a row that opens it in a sheet; a part with nothing in it
/// says so and does not open.
class _PartRow extends StatelessWidget {
  _PartRow({
    required this.part,
    required this.icon,
    required this.title,
    required this.about,
    required this.sheet,
  }) : super(key: ValueKey('patients.part.$part'));

  final String part;
  final IconData icon;
  final String title;
  final String? about;
  final WidgetBuilder? sheet;

  @override
  Widget build(BuildContext context) => ItemRow(
    leading: LeadTile(icon: icon),
    title: title,
    lines: [
      if (about ?? (sheet == null ? AppLocalizations.of(context).patientsNone : null)
          case final about?)
        Text(about, maxLines: 2, overflow: TextOverflow.ellipsis),
    ],
    onTap: sheet == null ? null : () => _open(context, sheet!),
  );

  void _open(BuildContext context, WidgetBuilder body) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    // The patient's name and alerts stay in sight above the sheet.
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            const SizedBox(height: AppSpacing.sm),
            body(context),
          ],
        ),
      ),
    ),
  ).ignore();
}

class _Details extends StatelessWidget {
  const _Details({required this.patient});

  final Patient patient;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    final facts = [
      l10n.patientsFileNo(patient.fileNo),
      l10n.sexName(patient.sex),
      if (patient.dateOfBirth case final born?)
        l10n.patientsDateOfBirth(dates.formatShortDate(born)),
      if (patient.nationalId case final id? when id.isNotEmpty) l10n.patientsNationalId(id),
      if (patient.phone.isNotEmpty) l10n.patientsPhone(patient.phone),
      if (patient.job.isNotEmpty) l10n.patientsJob(patient.job),
      if (patient.address.isNotEmpty) l10n.patientsAddress(patient.address),
    ];
    return GroupedCard(
      key: const ValueKey('patients.details'),
      divided: true,
      children: [
        for (final fact in facts)
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm + AppSpacing.xs),
            child: Text(fact, style: Theme.of(context).textTheme.bodyLarge),
          ),
      ],
    );
  }
}

/// Who treats or diagnoses the patient now; my own case opens.
class _AssignmentRow extends StatelessWidget {
  const _AssignmentRow(this.assignment, {this.onTap});

  final Assignment assignment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final since = l10n.patientsSince(
      MaterialLocalizations.of(context).formatShortDate(assignment.startedAt.toLocal()),
    );
    return ItemRow(
      key: ValueKey('patients.assignment.${assignment.id}'),
      leading: LeadTile(
        icon: assignment.purpose == AssignmentPurpose.diagnosis
            ? Icons.fact_check_outlined
            : Icons.medical_services_outlined,
      ),
      title: l10n.purposeName(assignment.purpose),
      lines: [
        Text(
          [if (assignment.caseId case final id?) l10n.patientsCaseNumber(id), since].join(' · '),
        ),
      ],
      onTap: onTap,
    );
  }
}

class _DiagnosisPart extends StatelessWidget {
  const _DiagnosisPart({required this.diagnosis, required this.names});

  final Diagnosis diagnosis;
  final TreatmentNames names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      key: ValueKey('patients.diagnosis.${diagnosis.id}'),
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm, bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.patientsDiagnosisVersion(diagnosis.version),
                  style: text.bodyMedium?.copyWith(color: AppColors.outline),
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
              child: Text(diagnosis.diagnosisText, style: text.titleMedium),
            ),
          for (final item in diagnosis.planItems) _PlanItemRow(item: item, names: names),
        ],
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
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: AppColors.outline),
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

class _ReferralRow extends StatelessWidget {
  _ReferralRow(this.referral) : super(key: ValueKey('patients.referral.${referral.id}'));

  final Referral referral;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sent = MaterialLocalizations.of(context).formatShortDate(referral.sentAt.toLocal());
    return ItemRow(
      title: referral.procedure.isEmpty ? sent : referral.procedure,
      lines: [if (referral.procedure.isNotEmpty) Text(sent)],
      value: StatusChip(
        label: l10n.referralStatusName(referral.status),
        tone: referralTone(referral.status),
      ),
    );
  }
}

/// A photo or X-ray; a tap opens it.
class _MediaRow extends StatelessWidget {
  _MediaRow({required this.media, required this.alerts})
    : super(key: ValueKey('patients.media.${media.id}'));

  final Media media;
  final List<MedicalAlert> alerts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ItemRow(
      leading: LeadTile(
        icon: media.kind == MediaKind.xray ? Icons.radio_outlined : Icons.photo_outlined,
      ),
      title: l10n.mediaKindName(media.kind),
      lines: [
        if (media.takenAt case final taken?)
          Text(MaterialLocalizations.of(context).formatShortDate(taken.toLocal())),
      ],
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => PatientMediaView(media: media, alerts: alerts),
        ),
      ),
    );
  }
}
