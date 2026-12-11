import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/models/patients.dart';
import '../../../../shared/widgets/widgets.dart';
import '../patients_routes.dart';
import '../viewmodel/my_patients_view_model.dart';

/// The Patients tab of the student (ST-03): my patients, medical alerts first.
class MyPatientsView extends ConsumerStatefulWidget {
  const MyPatientsView({super.key, this.onOpen});

  /// Opens a patient's record; by default goes to [PatientsRoutes.record].
  final void Function(int patientId)? onOpen;

  @override
  ConsumerState<MyPatientsView> createState() => _MyPatientsViewState();
}

class _MyPatientsViewState extends ConsumerState<MyPatientsView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(int id) {
    final onOpen = widget.onOpen;
    if (onOpen != null) {
      onOpen(id);
    } else {
      context.push(PatientsRoutes.record(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(myPatientsViewModelProvider);
    final viewModel = ref.read(myPatientsViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPatients)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: TextField(
              key: const ValueKey('patients.search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.patientsSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              onSubmitted: (text) => viewModel.search(text).ignore(),
            ),
          ),
          Expanded(
            child: switch (state) {
              AsyncData(:final value) when value.rows.isEmpty => EmptyState(
                message: l10n.patientsEmpty,
                icon: Icons.people_outline,
              ),
              AsyncData(:final value) => RefreshIndicator(
                onRefresh: viewModel.refresh,
                child: ListView.builder(
                  itemCount: value.rows.length + (value.hasMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == value.rows.length) {
                      return Padding(
                        padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                        child: value.loadingMore
                            ? const LoadingState()
                            : OutlinedButton(
                                onPressed: () => viewModel.loadMore().ignore(),
                                child: Text(l10n.patientsLoadMore),
                              ),
                      );
                    }
                    final row = value.rows[index];
                    return _PatientTile(row: row, onTap: () => _open(row.id));
                  },
                ),
              ),
              AsyncError(:final error) => ErrorState(
                message: error is ApiError ? error.localizedMessage(l10n) : l10n.patientsLoadFailed,
                onRetry: () => viewModel.refresh().ignore(),
              ),
              _ => const LoadingState(),
            },
          ),
        ],
      ),
    );
  }
}

class _PatientTile extends StatelessWidget {
  const _PatientTile({required this.row, required this.onTap});

  final PatientRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hasAlerts = row.alerts.isNotEmpty;
    return ListTile(
      key: ValueKey('patients.row.${row.id}'),
      leading: hasAlerts
          ? Icon(
              Icons.warning_amber_rounded,
              key: ValueKey('patients.alert.${row.id}'),
              color: scheme.error,
            )
          : const Icon(Icons.person_outline),
      title: Text(row.fullName),
      subtitle: Text(l10n.patientsFileNo(row.fileNo)),
      trailing: hasAlerts
          ? StatusChip(label: l10n.patientsAlertCount(row.alerts.length), tone: StatusTone.danger)
          : null,
      onTap: onTap,
    );
  }
}
