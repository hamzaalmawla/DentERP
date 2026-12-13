import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/transfer_patients_view_model.dart';
import 'patient_transfer_view.dart';

/// Finds the patient to transfer (SV-09, US-17): the patients of my diagnosis clinics and
/// my students, newest first, with a search on the server. Tapping one opens its transfer.
class TransferPatientsView extends ConsumerStatefulWidget {
  const TransferPatientsView({super.key, this.onOpenPatient});

  /// Opens the transfer of patient `patientId`. By default [PatientTransferView] is pushed
  /// on this navigator.
  final void Function(BuildContext context, int patientId)? onOpenPatient;

  @override
  ConsumerState<TransferPatientsView> createState() =>
      _TransferPatientsViewState();
}

class _TransferPatientsViewState extends ConsumerState<TransferPatientsView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(transferPatientsViewModelProvider);
    final viewModel = ref.read(transferPatientsViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transferTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: TextField(
              key: const ValueKey('transfer.patients.search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: l10n.transferChoosePatient,
                hintText: l10n.transferPatientSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (text) => viewModel.search(text).ignore(),
            ),
          ),
          Expanded(
            child: switch (state) {
              AsyncError(:final error) => ErrorState(
                key: const ValueKey('transfer.patients.error'),
                message: error is ApiError
                    ? error.localizedMessage(l10n)
                    : l10n.transferPatientsLoadFailed,
                onRetry: () => viewModel.refresh().ignore(),
              ),
              AsyncData(:final value) when value.patients.isEmpty => EmptyState(
                key: const ValueKey('transfer.patients.empty'),
                message: l10n.transferPatientsEmpty,
                icon: Icons.person_search_outlined,
              ),
              AsyncData(:final value) => RefreshIndicator(
                onRefresh: viewModel.refresh,
                child: ListView(
                  children: [
                    for (final patient in value.patients)
                      _PatientTile(
                        patient: patient,
                        onTap: () => (widget.onOpenPatient ?? _push)(
                          context,
                          patient.id,
                        ),
                      ),
                  ],
                ),
              ),
              _ => const LoadingState(),
            },
          ),
        ],
      ),
    );
  }

  static void _push(BuildContext context, int patientId) {
    Navigator.of(context)
        .push<void>(
          MaterialPageRoute(
            builder: (_) => PatientTransferView(patientId: patientId),
          ),
        )
        .ignore();
  }
}

class _PatientTile extends StatelessWidget {
  const _PatientTile({required this.patient, required this.onTap});

  final PatientRow patient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      key: ValueKey('transfer.patient.${patient.id}'),
      leading: patient.alerts.isEmpty
          ? const Icon(Icons.person_outline)
          : Icon(Icons.warning_amber_rounded, color: scheme.error),
      title: Text(patient.fullName),
      subtitle: Text(l10n.transferFileNo(patient.fileNo)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
