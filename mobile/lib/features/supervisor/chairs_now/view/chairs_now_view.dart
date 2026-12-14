import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error.dart';
import '../../../../core/api/api_error_messages.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/widgets.dart';
import '../viewmodel/chairs_now_view_model.dart';
import 'chair_board_panel.dart';

/// Chairs now (SV-15, US-26): the chairs of a clinic I supervise with their state, the
/// students seated and since when. The supervisor seats one to three students at a free
/// chair when they start work and frees the chair when they finish.
class ChairsNowView extends ConsumerWidget {
  const ChairsNowView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(chairsNowViewModelProvider);
    final viewModel = ref.read(chairsNowViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.chairsNowTitle)),
      body: switch (state) {
        AsyncError(:final error) => ErrorState(
          key: const ValueKey('chairsNow.clinics.error'),
          message: error is ApiError
              ? error.localizedMessage(l10n)
              : l10n.chairsNowClinicsLoadFailed,
          onRetry: () => viewModel.refresh().ignore(),
        ),
        AsyncData(:final value) when value.clinics.isEmpty => EmptyState(
          key: const ValueKey('chairsNow.clinics.empty'),
          message: l10n.chairsNowClinicsEmpty,
          icon: Icons.domain_disabled_outlined,
        ),
        AsyncData(:final value) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (value.clinics.length > 1)
              _ClinicChips(choice: value, onSelect: viewModel.selectClinic),
            Expanded(
              child: switch (value.clinicId) {
                null => EmptyState(
                  key: const ValueKey('chairsNow.chooseClinic'),
                  message: l10n.chairsNowChooseClinic,
                  icon: Icons.event_seat_outlined,
                ),
                final clinicId => ChairBoardPanel(
                  key: ValueKey('chairsNow.panel.$clinicId'),
                  clinicId: clinicId,
                ),
              },
            ),
          ],
        ),
        _ => const LoadingState(),
      },
    );
  }
}

class _ClinicChips extends StatelessWidget {
  const _ClinicChips({required this.choice, required this.onSelect});

  final ChairsNowChoice choice;
  final void Function(int clinicId) onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final clinic in choice.clinics)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
              child: ChoiceChip(
                key: ValueKey('chairsNow.clinic.${clinic.id}'),
                label: Text(
                  l10n.chairsNowClinicLabel(clinic.number, clinic.name),
                ),
                selected: clinic.id == choice.clinicId,
                onSelected: (_) => onSelect(clinic.id),
              ),
            ),
        ],
      ),
    );
  }
}
