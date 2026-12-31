import 'dart:async';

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
  /// How long the student stops typing before the search starts by itself.
  static const _pause = Duration(milliseconds: 500);

  final _search = TextEditingController();
  Timer? _typing;
  String _searched = '';

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _searchNow() {
    _typing?.cancel();
    final text = _search.text.trim();
    if (text == _searched) return;
    _searched = text;
    ref.read(myPatientsViewModelProvider.notifier).search(text).ignore();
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
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: TextField(
              key: const ValueKey('patients.search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.patientsSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (_) {
                _typing?.cancel();
                _typing = Timer(_pause, _searchNow);
              },
              onSubmitted: (_) => _searchNow(),
            ),
          ),
          Expanded(
            child: switch (state) {
              AsyncData(:final value) when value.rows.isEmpty => EmptyState(
                message: value.search.isEmpty ? l10n.patientsEmpty : l10n.patientsNotFound,
                icon: Icons.people_outline,
              ),
              AsyncData(:final value) => RefreshIndicator(
                onRefresh: viewModel.refresh,
                child: ListView.builder(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.sm),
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
                    return _PatientRow(row: row, onTap: () => _open(row.id));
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

class _PatientRow extends StatelessWidget {
  _PatientRow({required this.row, required this.onTap})
    : super(key: ValueKey('patients.row.${row.id}'));

  final PatientRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ItemRow(
      title: row.fullName,
      lines: [Text(l10n.patientsFileNo(row.fileNo))],
      value: row.alerts.isEmpty
          ? null
          : Icon(
              Icons.warning_amber_rounded,
              key: ValueKey('patients.alert.${row.id}'),
              color: AppColors.error,
              semanticLabel: l10n.patientsAlertCount(row.alerts.length),
            ),
      onTap: onTap,
    );
  }
}
